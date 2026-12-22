import { createHash } from "node:crypto";
import { FieldValue, type DocumentData, type Firestore } from "firebase-admin/firestore";
import { checksum, targetState } from "./checksum";
import { copyImage, imageId, type Bucket } from "./image-copy";
import type { AccountStatus, Issue, PlannedAccount, PlannedProfile, PlannedRecipe } from "./legacy-mapping";

export const migrationCollection = "_rtdbMigration";

type Plan = PlannedRecipe | PlannedProfile;
type Outcome = "created" | "updated" | "unchanged" | "keptChanged" | "keptDeleted" | "conflict" | "failed";
type Tally = Record<Outcome, number>;

export interface AccountReport {
  uid: string;
  status: AccountStatus;
  own: Tally & { source: number };
  copies: Tally & { source: number };
  profile: Outcome | "none";
  skipped: number;
  favorites: { source: number; mapped: number };
  images: { copied: number; present: number; missing: number; unreadable: number };
  /** Soll: geplante Dokumente. Ist: vorhandene samt bewusst Behaltenem. */
  check: { expected: number; actual: number };
  issues: Issue[];
}

function tally(source: number): Tally & { source: number } {
  return { source, created: 0, updated: 0, unchanged: 0, keptChanged: 0, keptDeleted: 0, conflict: 0, failed: 0 };
}

export function targetPath(plan: Plan): string {
  return plan.kind === "profile" ? `users/${plan.uid}` : `users/${plan.uid}/recipes/${plan.recipeId}`;
}

export function markerPath(target: string): string {
  return `${migrationCollection}/${createHash("sha256").update(target).digest("hex")}`;
}

async function pool<T>(items: T[], size: number, work: (item: T) => Promise<void>) {
  const queue = [...items];
  await Promise.all(Array.from({ length: size }, async () => {
    for (let item = queue.shift(); item !== undefined; item = queue.shift()) await work(item);
  }));
}

/** Zieht Konten nacheinander um. Ohne `write` wird nur gelesen. */
export class MigrationRun {
  constructor(
    private readonly firestore: Firestore,
    private readonly bucket: Bucket,
    private readonly write: boolean,
  ) {}

  async migrate(account: PlannedAccount): Promise<AccountReport> {
    const report: AccountReport = {
      uid: account.uid, status: account.status,
      own: tally(account.recipes.filter(recipe => recipe.kind === "own").length),
      copies: tally(account.recipes.filter(recipe => recipe.kind === "copy").length),
      profile: "none", skipped: account.skipped, favorites: account.favorites,
      images: { copied: 0, present: 0, missing: 0, unreadable: 0 },
      check: { expected: 0, actual: 0 }, issues: [...account.issues],
    };
    if (account.status !== "migrate") return report;

    const plans: Plan[] = [...(account.profile ? [account.profile] : []), ...account.recipes];
    await pool(plans, 4, async plan => {
      let outcome: Outcome;
      try {
        outcome = await this.transfer(plan, report);
      } catch (error) {
        outcome = "failed";
        report.issues.push({ code: "failed", source: plan.source, detail: errorCode(error) });
      }
      if (outcome === "conflict") report.issues.push({ code: "targetExists", source: plan.source });
      if (plan.kind === "profile") report.profile = outcome;
      else report[plan.kind === "own" ? "own" : "copies"][outcome]++;
    });
    if (this.write) await this.verify(plans, report);
    return report;
  }

  private async transfer(plan: Plan, report: AccountReport): Promise<Outcome> {
    const target = this.firestore.doc(targetPath(plan));
    const marker = this.firestore.doc(markerPath(target.path));
    const [current, known] = await this.firestore.getAll(target, marker);
    // Vor den Bildern prüfen: Für Gelöschtes werden keine Dateien neu angelegt.
    const state = targetState(current?.data(), known?.get("checksum") as string | undefined);
    if (state !== "open") return state;

    const desired = plan.kind === "profile"
      ? await this.profileDocument(plan, report) : await this.recipeDocument(plan, report);
    const wanted = checksum(desired);
    const outcome = (exists: boolean, previous: unknown): Outcome =>
      !exists ? "created" : previous === wanted ? "unchanged" : "updated";
    if (!this.write) return outcome(current?.exists ?? false, known?.get("checksum"));

    return this.firestore.runTransaction(async transaction => {
      const [fresh, freshMarker] = await transaction.getAll(target, marker);
      const previous = freshMarker?.get("checksum") as string | undefined;
      const now = targetState(fresh?.data(), previous);
      if (now !== "open") return now;
      const result = outcome(fresh?.exists ?? false, previous);
      if (result !== "unchanged") {
        transaction.set(target, desired);
        transaction.set(marker, {
          uid: plan.uid, kind: plan.kind, source: plan.source, target: target.path,
          checksum: wanted, migratedAt: FieldValue.serverTimestamp(),
        });
      }
      return result;
    });
  }

  private async recipeDocument(plan: PlannedRecipe, report: AccountReport): Promise<DocumentData> {
    const folder = `users/${plan.uid}/recipes/${plan.recipeId}`;
    const copy = (role: string, source: string) =>
      this.image(report, plan.source, { source, target: `${folder}/${imageId(role, source)}`, edge: 1600, thumb: true });
    const cover = plan.cover ? await copy("cover", plan.cover) : null;
    const attachments = [];
    for (const source of plan.attachments) {
      const image = await copy("attachment", source);
      if (image) attachments.push(image);
    }
    return { ...plan.fields, cover, attachments };
  }

  private async profileDocument(plan: PlannedProfile, report: AccountReport): Promise<DocumentData> {
    const photo = plan.photo && await this.image(report, plan.source, {
      source: plan.photo, target: `users/${plan.uid}/profile/${imageId("profile", plan.photo)}`, edge: 400, thumb: false,
    });
    // Fester Zeitpunkt, sonst sähe jeder Lauf nach einer Änderung aus.
    return { displayName: plan.displayName, photoPath: photo ? photo.path : null, updatedAt: new Date(0) };
  }

  private async image(
    report: AccountReport, at: string, request: { source: string; target: string; edge: number; thumb: boolean },
  ) {
    const result = await copyImage(this.bucket, { ...request, write: this.write });
    report.images[result.status]++;
    if ("image" in result) return result.image;
    report.issues.push({
      code: result.status === "missing" ? "imageMissing" : "imageUnreadable",
      source: at, detail: result.detail ?? request.source.split("/")[0] ?? "",
    });
    return null;
  }

  /** Liest nach dem Schreiben alles neu und vergleicht mit dem Plan, samt Bilddateien. */
  private async verify(plans: Plan[], report: AccountReport) {
    const [files] = await this.bucket.getFiles({ prefix: `users/${report.uid}/` });
    const paths = new Set(files.map(file => file.name));
    report.check.expected = plans.length;
    await pool(plans, 4, async plan => {
      const problem = await this.problem(plan, paths);
      if (problem) report.issues.push({ code: "checkFailed", source: plan.source, detail: problem });
      else report.check.actual++;
    });
  }

  private async problem(plan: Plan, files: ReadonlySet<string>): Promise<string | undefined> {
    const path = targetPath(plan);
    const [target, marker] = await this.firestore.getAll(this.firestore.doc(path), this.firestore.doc(markerPath(path)));
    const state = targetState(target?.data(), marker?.get("checksum") as string | undefined);
    // Ein vor dem Umzug angelegtes Profil gilt, es ist die neuere Angabe.
    if (state === "conflict") return plan.kind === "profile" ? undefined : "targetExists";
    if (state === "keptChanged" || state === "keptDeleted") return;
    if (!target?.exists) return "missing";

    const data = target.data() ?? {};
    if (plan.kind === "profile") {
      if (data.displayName !== plan.displayName) return "different";
      return typeof data.photoPath === "string" && !files.has(data.photoPath) ? "imageFile" : undefined;
    }
    const { cover, attachments, ...fields } = data as {
      cover: Record<string, string> | null; attachments: Record<string, string>[];
    };
    if (checksum(fields) !== checksum(plan.fields)) return "different";
    const images = [...(cover ? [cover] : []), ...attachments].flatMap(image => Object.values(image));
    return images.every(image => files.has(image)) ? undefined : "imageFile";
  }

  /** Umgezogene Rezepte, deren Quelle es nicht mehr gibt. Sie bleiben und stehen nur im Bericht. */
  async withoutSource(accounts: PlannedAccount[]): Promise<Issue[]> {
    const planned = new Set(accounts.flatMap(account => account.recipes.map(targetPath)));
    const uids = new Set(accounts.map(account => account.uid));
    const markers = await this.firestore.collection(migrationCollection).get();
    return markers.docs
      .filter(marker => marker.get("kind") !== "profile" && uids.has(marker.get("uid") as string)
        && !planned.has(marker.get("target") as string))
      .map(marker => ({ code: "sourceGone", source: marker.get("source") as string }));
  }
}

/** Nur Fehlercode oder -name, weil Meldungen Inhalte enthalten können. */
function errorCode(error: unknown): string {
  const { code, name } = error as { code?: unknown; name?: unknown };
  return String(typeof code === "string" || typeof code === "number" ? code : name);
}

export function isDeviation(report: AccountReport): boolean {
  return report.check.expected !== report.check.actual || report.profile === "failed"
    || [report.own, report.copies].some(counts => counts.failed > 0 || counts.conflict > 0);
}
