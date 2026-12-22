const MAX_CONTENT_LENGTH = 60_000;
const MAX_DEPTH = 8;

/** Felder aus schema.org/Recipe, die der Import braucht. Bewertungen, Autoren und Bilder nicht. */
const RECIPE_FIELDS = [
  "name",
  "description",
  "inLanguage",
  "recipeYield",
  "totalTime",
  "prepTime",
  "cookTime",
  "recipeIngredient",
  "ingredients",
  "recipeInstructions",
  "suitableForDiet",
];

const ENTITIES: Record<string, string> = {
  amp: "&", lt: "<", gt: ">", quot: '"', apos: "'", nbsp: " ", shy: "",
  auml: "ä", ouml: "ö", uuml: "ü", Auml: "Ä", Ouml: "Ö", Uuml: "Ü", szlig: "ß",
  eacute: "é", egrave: "è", ecirc: "ê", agrave: "à", aacute: "á", acirc: "â", ccedil: "ç",
  iacute: "í", oacute: "ó", ocirc: "ô", uacute: "ú", ntilde: "ñ",
  deg: "°", frac12: "½", frac14: "¼", frac34: "¾", times: "×",
  ndash: "–", mdash: "—", hellip: "…", bull: "•", middot: "·",
  rsquo: "’", lsquo: "‘", rdquo: "”", ldquo: "“", bdquo: "„", sbquo: "‚", laquo: "«", raquo: "»",
};

/** Kleinschreibung mit gleicher Länge, damit Positionen im Original gelten. */
function asciiLower(text: string): string {
  return text.replace(/[A-Z]+/g, (part) => part.toLowerCase());
}

function decodeEntities(text: string): string {
  return text.replace(/&(#x[0-9a-f]{1,6}|#\d{1,7}|[a-z]{2,8}\d{0,2});/gi, (match, entity: string) => {
    if (!entity.startsWith("#")) return ENTITIES[entity] ?? match;
    const code = /^#x/i.test(entity) ? parseInt(entity.slice(2), 16) : Number(entity.slice(1));
    return code > 0 && code <= 0x10ffff ? String.fromCodePoint(code) : "";
  });
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function isRecipe(node: Record<string, unknown>): boolean {
  const types: unknown[] = Array.isArray(node["@type"]) ? node["@type"] : [node["@type"]];
  return types.some(
    (type) => typeof type === "string" && /^(https?:\/\/schema\.org\/|schema:)?Recipe$/i.test(type),
  );
}

function hasContent(node: Record<string, unknown>): boolean {
  return ["recipeIngredient", "ingredients", "recipeInstructions"].some((field) => {
    const value = node[field];
    return Array.isArray(value) ? value.length > 0 : Boolean(value);
  });
}

function findRecipe(value: unknown, depth = 0): Record<string, unknown> | null {
  if (depth > MAX_DEPTH) return null;
  if (isRecord(value) && isRecipe(value) && hasContent(value)) return value;
  const children: unknown[] = Array.isArray(value) ? value : isRecord(value) ? Object.values(value) : [];
  for (const child of children) {
    const found = findRecipe(child, depth + 1);
    if (found !== null) return found;
  }
  return null;
}

/** Behält Text, entfernt darin enthaltenes HTML und Verwaltungsfelder. */
function simplify(value: unknown, depth = 0): unknown {
  if (typeof value === "string") return htmlToText(decodeEntities(value));
  if (typeof value === "number") return value;
  if (depth > MAX_DEPTH) return undefined;
  if (Array.isArray(value)) return value.map((entry) => simplify(entry, depth + 1));
  if (!isRecord(value)) return undefined;
  return Object.fromEntries(
    ["name", "text", "itemListElement"]
      .filter((key) => value[key] !== undefined)
      .map((key) => [key, simplify(value[key], depth + 1)]),
  );
}

/** Inhalte aller `<script type="application/ld+json">`, ohne rückverfolgende Muster. */
function jsonLdBlocks(html: string): string[] {
  const blocks: string[] = [];
  const lower = asciiLower(html);
  let position = 0;
  for (;;) {
    const start = lower.indexOf("<script", position);
    if (start === -1) return blocks;
    const open = lower.indexOf(">", start);
    if (open === -1) return blocks;
    const end = lower.indexOf("</script", open);
    if (end === -1) return blocks;
    if (lower.slice(start, open).includes("application/ld+json")) blocks.push(html.slice(open + 1, end));
    position = end + 8;
  }
}

function parseJson(text: string): unknown {
  try {
    return JSON.parse(text);
  } catch {
    // Kaputtes JSON-LD ist häufig. Dann zählt der sichtbare Text.
    return null;
  }
}

/** `schema.org/Recipe` der Seite als knappes JSON, oder `null`. */
export function extractJsonLdRecipe(html: string): string | null {
  for (const block of jsonLdBlocks(html)) {
    const recipe = findRecipe(parseJson(block));
    if (recipe === null) continue;
    return JSON.stringify(
      Object.fromEntries(
        RECIPE_FIELDS.filter((field) => recipe[field] !== undefined).map((field) => [
          field,
          simplify(recipe[field]),
        ]),
      ),
    );
  }
  return null;
}

const SKIPPED = new Set(["script", "style", "noscript", "template", "svg", "head", "nav", "iframe", "select"]);
const INLINE = new Set(["a", "abbr", "b", "em", "i", "mark", "small", "span", "strong", "sub", "sup", "u", "wbr"]);

/** Sichtbarer Text einer Seite, eine Zeile je Block. Läuft einmal linear durch. */
export function htmlToText(html: string): string {
  const lower = asciiLower(html);
  let text = "";
  const unclosed = new Set<string>();
  let position = 0;
  while (position < html.length) {
    const open = html.indexOf("<", position);
    if (open === -1) {
      text += html.slice(position);
      break;
    }
    text += html.slice(position, open);
    if (lower.startsWith("<!--", open)) {
      const end = html.indexOf("-->", open + 4);
      if (end === -1) break;
      position = end + 3;
      continue;
    }
    if (!/[a-z!?/]/.test(lower.charAt(open + 1))) {
      text += "<";
      position = open + 1;
      continue;
    }
    const tag = /^<\/?([a-z][a-z0-9-]{0,30})/.exec(lower.slice(open, open + 34))?.[1];
    const close = html.indexOf(">", open);
    if (close === -1) break;
    position = close + 1;
    if (tag === undefined) continue;
    if (SKIPPED.has(tag) && !unclosed.has(tag) && lower[open + 1] !== "/" && html[close - 1] !== "/") {
      const end = lower.indexOf(`</${tag}`, position);
      // Merken, sonst sucht jedes weitere offene Tag die ganze Seite ab.
      if (end === -1) unclosed.add(tag);
      const endClose = end === -1 ? position - 1 : html.indexOf(">", end);
      position = endClose === -1 ? html.length : endClose + 1;
    }
    if (!INLINE.has(tag)) text += tag === "td" || tag === "th" ? " " : "\n";
  }
  return decodeEntities(text)
    .split("\n")
    .map((line) => line.replace(/\s+/g, " ").trim())
    .filter((line) => line !== "")
    .join("\n");
}

/** Was das Modell von einer Seite sieht: strukturierte Rezeptdaten, sonst der Text. */
export function pageContent(html: string): string {
  return (extractJsonLdRecipe(html) ?? htmlToText(html)).slice(0, MAX_CONTENT_LENGTH);
}
