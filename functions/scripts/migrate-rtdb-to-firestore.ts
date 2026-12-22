import { mkdir, writeFile } from "node:fs/promises";
import { dirname, join, resolve } from "node:path";
import { isDeepStrictEqual } from "node:util";
import { deleteApp, initializeApp, type App } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getDatabase } from "firebase-admin/database";
import { getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { announcement, announcementId } from "./announcement";
import { legacyUsers, mapLegacy, type PlannedAccount } from "./legacy-mapping";
import { isDeviation, MigrationRun, type AccountReport } from "./migration-run";
import { readOptions, usage, type Options } from "./options";

/** Sicherung und Bericht enthalten Nutzerdaten: nur für den Eigentümer lesbar, nie überschreiben. */
async function saveJson(file: string, content: unknown) {
  await mkdir(dirname(file), { recursive: true, mode: 0o700 });
  await writeFile(file, JSON.stringify(content, null, 2), { mode: 0o600, flag: "wx", flush: true });
}

async function missingAuthUsers(app: App, uids: string[]): Promise<Set<string>> {
  const missing = new Set<string>();
  for (let start = 0; start < uids.length; start += 100) {
    const { notFound } = await getAuth(app).getUsers(uids.slice(start, start + 100).map(uid => ({ uid })));
    for (const user of notFound) if ("uid" in user) missing.add(user.uid);
  }
  return missing;
}

/** Legt das Hinweis-Rezept an, wo es fehlt oder anders aussieht. */
async function announce(app: App, root: unknown, accounts: PlannedAccount[], write: boolean): Promise<number> {
  const users = new Map(legacyUsers(root));
  let changed = 0;
  for (const { uid } of accounts.filter(account => account.status === "migrate")) {
    const wanted = announcement(uid);
    const user = users.get(uid) as { rezepte?: Record<string, unknown> } | undefined;
    if (isDeepStrictEqual(user?.rezepte?.[announcementId], wanted)) continue;
    changed++;
    if (write) await getDatabase(app).ref(`users/${uid}/rezepte/${announcementId}`).set(wanted);
  }
  return changed;
}

function sum(reports: AccountReport[], pick: (report: AccountReport) => number): number {
  return reports.reduce((total, report) => total + pick(report), 0);
}

function countIssues(issues: { code: string }[]): Record<string, number> {
  const counts: Record<string, number> = {};
  for (const { code } of issues) counts[code] = (counts[code] ?? 0) + 1;
  return counts;
}

function summarize(reports: AccountReport[]) {
  const recipes = (kind: "own" | "copies") => Object.fromEntries(
    (["source", "created", "updated", "unchanged", "keptChanged", "keptDeleted", "conflict", "failed"] as const)
      .map(key => [key, sum(reports, report => report[kind][key])]));
  return {
    accounts: reports.length,
    migrated: reports.filter(report => report.status === "migrate").length,
    own: recipes("own"), copies: recipes("copies"),
    skipped: sum(reports, report => report.skipped),
    favorites: { source: sum(reports, r => r.favorites.source), mapped: sum(reports, r => r.favorites.mapped) },
    images: {
      copied: sum(reports, r => r.images.copied), present: sum(reports, r => r.images.present),
      missing: sum(reports, r => r.images.missing), unreadable: sum(reports, r => r.images.unreadable),
    },
    check: { expected: sum(reports, r => r.check.expected), actual: sum(reports, r => r.check.actual) },
  };
}

async function migrate(app: App, options: Options): Promise<boolean> {
  const stamp = new Date().toISOString().replace(/[:.]/g, "-");
  const root: unknown = (await getDatabase(app).ref().get()).val();
  if (options.write && options.backupDir) {
    await saveJson(join(options.backupDir, `rtdb-${options.projectId}-${stamp}.json`), root);
  }

  const uids = legacyUsers(root).map(([uid]) => uid).filter(uid => uid.length <= 128);
  const accounts = mapLegacy(root, {
    buckets: options.legacyBuckets,
    ...(options.uid === undefined ? {} : { uid: options.uid }),
    ...(options.checkAuth ? { missingAuth: await missingAuthUsers(app, uids) } : {}),
  });

  const run = new MigrationRun(getFirestore(app), getStorage(app).bucket(options.bucket), options.write);
  const reports: AccountReport[] = [];
  for (const account of accounts) reports.push(await run.migrate(account));
  const withoutSource = await run.withoutSource(accounts);

  const ok = !reports.some(isDeviation);
  // Erst hinweisen, wenn wirklich alles in der neuen App liegt.
  const announced = options.announce && ok ? await announce(app, root, accounts, options.write) : null;

  const totals = summarize(reports);
  const issues = countIssues([...reports.flatMap(report => report.issues), ...withoutSource]);
  const file = options.report
    ?? join(options.backupDir ?? resolve(process.env.INIT_CWD ?? process.cwd(), "local-backups"),
      `migration-${options.projectId}-${stamp}.json`);
  await saveJson(file, {
    project: options.projectId, startedAt: stamp, write: options.write, ok,
    authChecked: options.checkAuth, totals, announced, issues, withoutSource, accounts: reports,
  });

  const line = (counts: Record<string, number>) =>
    Object.entries(counts).filter(([, count]) => count > 0).map(([key, count]) => `${key} ${count}`).join(", ") || "keine";
  console.log([
    `${options.write ? "Umzug" : "Trockenlauf"} ${options.projectId}`,
    `Konten: ${totals.accounts}, davon umgezogen ${totals.migrated}`,
    `Eigene Rezepte: ${line(totals.own)}`,
    `Kopien aus Gruppen: ${line(totals.copies)}`,
    `Nicht übernommen: ${totals.skipped}`,
    `Favoriten: ${totals.favorites.mapped} von ${totals.favorites.source}`,
    `Bilder: ${line(totals.images)}`,
    `Auffälligkeiten: ${line(issues)}`,
    ...(options.write ? [`Abgleich: Soll ${totals.check.expected}, Ist ${totals.check.actual}`] : []),
    ...(options.announce ? [`Hinweis-Rezept: ${announced === null ? "ausgelassen wegen Abweichung" : announced}`] : []),
    `Bericht: ${file}`,
    ok ? "Ergebnis: in Ordnung" : "Ergebnis: ABWEICHUNG, bitte Bericht prüfen",
  ].join("\n"));
  return ok;
}

async function main(args: string[]) {
  let options: Options;
  try {
    options = readOptions(args, process.env);
  } catch (error) {
    console.error(`${error instanceof Error ? error.message : "Ungültiger Aufruf"}\n\n${usage}`);
    process.exitCode = 2;
    return;
  }
  const app = initializeApp({
    projectId: options.projectId, databaseURL: options.databaseURL, storageBucket: options.bucket,
  });
  try {
    if (!await migrate(app, options)) process.exitCode = 1;
  } finally {
    await deleteApp(app);
  }
}

void main(process.argv.slice(2)).catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : "Umzug fehlgeschlagen");
  process.exitCode = 1;
});
