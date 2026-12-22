import { createHash } from "node:crypto";
import { parseAmount } from "./amount-parser";
import { announcementId } from "./announcement";

type LegacyData = Record<string, unknown>;

/** Grenzen aus docs/architecture/03-data-model.md. */
export const limits = {
  displayName: 60, title: 200, description: 2000, ingredients: 200, steps: 200, attachments: 8,
  sourceUrl: 2000,
};
export const untitled = "Ohne Titel";

/** Eine Auffälligkeit. `detail` enthält nie Inhalte, nur Zahlen oder Formate. */
export interface Issue {
  code: string;
  source: string;
  detail?: string;
}

export interface RecipeFields {
  title: string;
  description: string;
  servings: null;
  totalMinutes: null;
  ingredients: { name: string; quantity: number | null; unit: string | null; rawAmount: string }[];
  steps: string[];
  diets: string[];
  isFavorite: boolean;
  sourceUrl: string | null;
  createdAt: Date;
  updatedAt: Date;
  schemaVersion: 1;
}

export interface PlannedRecipe {
  kind: "own" | "copy";
  uid: string;
  recipeId: string;
  /** Pfad in der Realtime Database. */
  source: string;
  fields: RecipeFields;
  /** Pfade im alten Bildspeicher. */
  cover: string | null;
  attachments: string[];
}

export interface PlannedProfile {
  kind: "profile";
  uid: string;
  source: string;
  displayName: string;
  photo: string | null;
}

export type AccountStatus = "migrate" | "deleted" | "noAuthUser" | "invalid";

export interface PlannedAccount {
  uid: string;
  status: AccountStatus;
  profile: PlannedProfile | null;
  recipes: PlannedRecipe[];
  favorites: { source: number; mapped: number };
  /** Kaputte Rezepte, die nicht umziehen können. */
  skipped: number;
  issues: Issue[];
}

function record(value: unknown): LegacyData | undefined {
  if (typeof value !== "object" || value === null || Array.isArray(value)) return;
  return value as LegacyData;
}

/** Kinder eines Knotens. Die RTDB liefert lückenhafte Listen als Map und Zahlenschlüssel als Liste. */
function children(value: unknown): [string, unknown][] {
  if (typeof value !== "object" || value === null) return [];
  const entries: [string, unknown][] = Object.entries(value);
  return entries.filter(([, child]) => child !== null && child !== undefined)
    .sort(([a], [b]) => {
      const numeric = /^\d+$/.test(a) && /^\d+$/.test(b);
      return numeric ? Number(a) - Number(b) : a < b ? -1 : a > b ? 1 : 0;
    });
}

/** Die alte App las fehlende Texte als "null" und schrieb sie beim Bearbeiten so zurück. */
function text(value: unknown): string {
  if (typeof value === "number" || typeof value === "boolean") return String(value);
  if (typeof value !== "string" || value.trim() === "null") return "";
  return value;
}

/** Kürzt auf UTF-16-Einheiten, ohne ein Zeichenpaar zu zerschneiden. */
function cut(value: string, limit: number): string {
  if (value.length <= limit) return value;
  const end = /[\uD800-\uDBFF]/.test(value.charAt(limit - 1)) ? limit - 1 : limit;
  return value.slice(0, end).trimEnd();
}

export function isDocId(key: string): boolean {
  return key !== "" && key !== "." && key !== ".." && !key.includes("/")
    && !/^__.*__$/.test(key) && Buffer.byteLength(key) <= 1500;
}

const pushAlphabet = "-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz";

/** Zeitpunkt aus einer Push-ID. Liegt er außerhalb der Firebase-Jahre, ist es keine. */
export function pushDate(key: string): Date | undefined {
  if (!/^[-\w]{20}$/.test(key)) return;
  let millis = 0;
  for (const char of key.slice(0, 8)) millis = millis * 64 + pushAlphabet.indexOf(char);
  return millis >= Date.UTC(2012, 0) && millis < Date.UTC(2040, 0) ? new Date(millis) : undefined;
}

export type ImageSource =
  | { type: "none" | "placeholder" | "foreign" }
  | { type: "object"; path: string };

/**
 * Löst ein altes Bildfeld auf: Download-URL, gs://-Adresse oder bloßer Pfad.
 * Nur die alten Ordner sind erlaubt, damit eine Adresse nie auf private
 * Bilder der neuen Struktur zeigen kann.
 */
export function imageSource(value: unknown, folders: string[], buckets: string[]): ImageSource {
  const raw = text(value).trim();
  if (!raw) return { type: "none" };
  let path: string;
  const download = /^https?:\/\/[^/]+\/v0\/b\/([^/]+)\/o\/([^?#]+)/.exec(raw);
  const direct = /^(?:gs:\/\/|https:\/\/storage\.googleapis\.com\/)([^/]+)\/([^?#]+)/.exec(raw);
  const match = download ?? direct;
  if (match) {
    try {
      path = decodeURIComponent(match[2] ?? "");
    } catch {
      return { type: "foreign" };
    }
    if (/(^|\/)placeholder\.\w+$/.test(path)) return { type: "placeholder" };
    if (!buckets.includes(match[1] ?? "")) return { type: "foreign" };
  } else if (/^[a-z][a-z0-9+.-]*:/i.test(raw)) {
    return { type: "foreign" };
  } else {
    // Beim Profilbild steht nur der Dateiname in der Datenbank.
    path = raw.includes("/") ? raw.replace(/^\//, "") : `${folders[0] ?? ""}/${raw}`;
  }
  if (/(^|\/)placeholder\.\w+$/.test(path)) return { type: "placeholder" };
  const [folder = "", name = "", ...more] = path.split("/");
  if (!folders.includes(folder) || !name || name === "." || name === ".." || more.length > 0) {
    return { type: "foreign" };
  }
  return { type: "object", path };
}

type MappedRecipe = Pick<PlannedRecipe, "source" | "fields" | "cover" | "attachments"> & { issues: Issue[] };

function sourceUrl(value: unknown): string | null | undefined {
  const raw = text(value).trim();
  if (!raw) return null;
  const candidate = /^[\w-]+(\.[\w-]+)+([/?#]|$)/.test(raw) ? `https://${raw}` : raw;
  // Zu lang würde die Regel jede spätere Änderung am Rezept ablehnen.
  const valid = /^https?:\/\//i.test(candidate) && URL.canParse(candidate) && candidate.length <= limits.sourceUrl;
  return valid ? candidate : undefined;
}

/** Übersetzt ein altes Rezept oder liefert nur Auffälligkeiten, wenn nichts zu retten ist. */
export function mapRecipe(owner: string, id: string, value: unknown, buckets: string[]): MappedRecipe | { issues: Issue[] } {
  const source = `users/${owner}/rezepte/${id}`;
  const issues: Issue[] = [];
  const report = (code: string, detail?: string) => {
    issues.push({ code, source, ...(detail === undefined ? {} : { detail }) });
  };
  const row = record(value);
  if (!row || !isDocId(id)) {
    report("recipeBroken", row ? "id" : typeof value);
    return { issues };
  }

  const list = (field: string): [string, unknown][] => {
    const content = row[field];
    if (content === null || content === undefined || content === "") return [];
    if (typeof content === "object") return children(content);
    report("listInvalid", field);
    return [["0", content]];
  };

  const steps: string[] = [];
  for (const [, step] of list("guideText")) {
    const line = text(step).trim();
    if (line) steps.push(line);
    else if (typeof step !== "string") report("stepInvalid");
  }

  const ingredients: RecipeFields["ingredients"] = [];
  for (const [, entry] of list("ingredients")) {
    const ingredient = record(entry);
    const name = text(ingredient ? ingredient.name : entry).trim();
    const rawAmount = text(ingredient?.amount);
    if (!name && !rawAmount.trim()) {
      report("ingredientEmpty");
      continue;
    }
    if (!name) report("ingredientNameMissing");
    ingredients.push({ name, ...parseAmount(rawAmount), rawAmount });
  }

  const title = text(row.title).trim();
  const description = text(row.description).trim();
  if (!title && !description && steps.length === 0 && ingredients.length === 0) {
    report("recipeBroken", "empty");
    return { issues };
  }
  if (row.deleted === true) {
    report("recipeDeleted");
    return { issues };
  }

  const shorten = (field: keyof typeof limits, content: string) => {
    if (content.length > limits[field]) report("textShortened", `${field} ${content.length}`);
    return cut(content, limits[field]);
  };
  const cap = <T>(field: keyof typeof limits, items: T[]) => {
    if (items.length > limits[field]) report("listShortened", `${field} ${items.length}`);
    return items.slice(0, limits[field]);
  };

  if (!title) report("titleMissing");
  const url = sourceUrl(row.webURL);
  if (url === undefined) report("sourceUrlInvalid");
  const createdAt = pushDate(id);
  if (!createdAt) report("createdAtUnknown");
  for (const field of ["vegan", "vegetarisch", "glutenfrei"]) {
    if (typeof row[field] !== "boolean") report("dietInvalid", field);
  }
  const flag = (field: string) => row[field] === true || row[field] === "true";

  const image = (content: unknown, role: string): string | null => {
    const result = imageSource(content, ["images", "attachments"], buckets);
    if (result.type === "object") return result.path;
    if (result.type === "foreign") report("imageForeign", role);
    if (result.type === "placeholder") report("imagePlaceholder", role);
    return null;
  };
  const cover = image(row.image, "cover");
  const attachments = [...new Set(list("attachments").flatMap(([, entry]) => image(entry, "attachment") ?? []))];

  return {
    source, issues, cover, attachments: cap("attachments", attachments),
    fields: {
      title: title ? shorten("title", title) : untitled,
      description: shorten("description", description),
      servings: null, totalMinutes: null,
      ingredients: cap("ingredients", ingredients), steps: cap("steps", steps),
      diets: [
        ...(flag("vegan") ? ["vegan"] : []),
        ...(flag("vegetarisch") ? ["vegetarian"] : []),
        ...(flag("glutenfrei") ? ["glutenFree"] : []),
      ],
      isFavorite: false, sourceUrl: url ?? null,
      createdAt: createdAt ?? new Date(0), updatedAt: createdAt ?? new Date(0), schemaVersion: 1,
    },
  };
}

/** Feste ID einer Kopie: ein zweiter Lauf trifft dasselbe Dokument. */
export function copyId(owner: string, recipeId: string): string {
  return createHash("sha256").update(`${owner}/${recipeId}`).digest("hex").slice(0, 32);
}

export interface MappingOptions {
  /** Buckets, deren Adressen auf den alten Bildspeicher zeigen. */
  buckets: string[];
  uid?: string;
  /** Konten, die es in Firebase Auth nicht mehr gibt. */
  missingAuth?: ReadonlySet<string>;
}

export function legacyUsers(root: unknown): [string, unknown][] {
  if (root === null || root === undefined) return [];
  const data = record(root);
  if (!data) throw new Error("Ungültige Wurzel der Realtime Database");
  if (data.users === undefined) return [];
  if (!record(data.users)) throw new Error("Ungültiger Knoten users");
  return children(data.users);
}

/** Übersetzt den gesamten alten Bestand. Reine Funktion ohne Firebase. */
export function mapLegacy(root: unknown, options: MappingOptions): PlannedAccount[] {
  const users = new Map(legacyUsers(root));
  const cache = new Map<string, Map<string, ReturnType<typeof mapRecipe>>>();
  const recipesOf = (owner: string) => {
    let recipes = cache.get(owner);
    if (!recipes) {
      recipes = new Map(children(record(users.get(owner))?.rezepte)
        // Das Hinweis-Rezept gehört nur in die alte App.
        .filter(([id]) => id !== announcementId)
        .map(([id, value]) => [id, mapRecipe(owner, id, value, options.buckets)]));
      cache.set(owner, recipes);
    }
    return recipes;
  };
  const isDeleted = (uid: string) => record(users.get(uid))?.deleted === true;

  function mapAccount(uid: string, value: unknown): PlannedAccount {
    const account: PlannedAccount = {
      uid, status: "migrate", profile: null, recipes: [],
      favorites: { source: 0, mapped: 0 }, skipped: 0, issues: [],
    };
    const source = `users/${uid}`;
    const report = (code: string, at: string) => account.issues.push({ code, source: at });
    const user = record(value);
    if (!user || !isDocId(uid)) {
      report("accountInvalid", source);
      return { ...account, status: "invalid" };
    }
    if (isDeleted(uid)) {
      if (options.missingAuth && !options.missingAuth.has(uid)) report("deletedButAuthExists", source);
      return { ...account, status: "deleted" };
    }
    if (options.missingAuth?.has(uid)) {
      report("noAuthUser", source);
      return { ...account, status: "noAuthUser" };
    }

    const name = text(user.name).trim();
    const photo = imageSource(user.image, ["userImages"], options.buckets);
    if (photo.type === "foreign") report("imageForeign", `${source}/image`);
    if (name) {
      if (name.length > limits.displayName) report("textShortened", `${source}/name`);
      account.profile = {
        kind: "profile", uid, source, displayName: cut(name, limits.displayName),
        photo: photo.type === "object" ? photo.path : null,
      };
    } else {
      report("nameMissing", source);
    }

    const planned = new Map<string, PlannedRecipe>();
    const add = (owner: string) => {
      for (const [id, mapped] of recipesOf(owner)) {
        account.issues.push(...mapped.issues);
        if (!("fields" in mapped)) {
          account.skipped++;
          continue;
        }
        const own = owner === uid;
        planned.set(`${owner}/${id}`, {
          kind: own ? "own" : "copy", uid, recipeId: own ? id : copyId(owner, id),
          source: mapped.source, fields: { ...mapped.fields }, cover: mapped.cover, attachments: mapped.attachments,
        });
      }
    };
    add(uid);
    for (const [member] of children(user.gruppe)) {
      const at = `${source}/gruppe/${member}`;
      if (member === uid) report("groupSelf", at);
      else if (!record(users.get(member))) report("groupMemberMissing", at);
      else if (isDeleted(member)) report("groupMemberDeleted", at);
      else add(member);
    }

    for (const [id, creator] of children(user.favoriten)) {
      if (id === announcementId) continue;
      account.favorites.source++;
      const owner = text(creator).trim();
      const target = planned.get(`${owner}/${id}`) ?? planned.get(`${uid}/${id}`);
      if (target) {
        target.fields.isFavorite = true;
        account.favorites.mapped++;
        continue;
      }
      const visible = record(users.get(owner)) && !isDeleted(owner) && recipesOf(owner).has(id);
      report(visible ? "favoriteOutsideGroup" : "favoriteDangling", `${source}/favoriten/${id}`);
    }
    account.recipes = [...planned.values()];
    return account;
  }

  if (options.uid !== undefined && !users.has(options.uid)) throw new Error("Konto nicht gefunden");
  return [...users].filter(([uid]) => options.uid === undefined || uid === options.uid)
    .map(([uid, value]) => mapAccount(uid, value));
}
