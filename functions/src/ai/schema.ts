// Obergrenzen aus docs/architecture/03-data-model.md und 11-ai-import.md.
export const LIMITS = {
  title: 200,
  description: 2_000,
  ingredients: 200,
  steps: 200,
  name: 200,
  unit: 40,
  rawAmount: 100,
  step: 2_000,
  servings: 99,
  totalMinutes: 100_000,
  quantity: 1_000_000,
} as const;

export const DIETS = ["vegan", "vegetarian", "glutenFree"] as const;
export type Diet = (typeof DIETS)[number];

export interface ImportedIngredient {
  name: string;
  quantity: number | null;
  unit: string | null;
  rawAmount: string;
  uncertain: boolean;
}

export interface ImportedStep {
  text: string;
  uncertain: boolean;
}

export interface RecipeImportResponse {
  title: string;
  description: string;
  servings: number | null;
  totalMinutes: number | null;
  ingredients: ImportedIngredient[];
  steps: ImportedStep[];
  diets: Diet[];
  sourceUrl: string | null;
}

/** `invalid`: Antwort hält sich nicht an das Schema. `none`: kein Rezept in der Quelle. */
export type ParsedModelResponse =
  | { kind: "recipe"; recipe: Omit<RecipeImportResponse, "sourceUrl"> }
  | { kind: "none" }
  | { kind: "invalid" };

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

interface CleanText {
  text: string;
  truncated: boolean;
}

/** Entfernt Steuerzeichen, fasst Leerraum zusammen und kürzt, ohne ein Zeichen zu zerteilen. */
function cleanText(value: unknown, maxLength: number, keepLines = false): CleanText {
  if (typeof value !== "string") return { text: "", truncated: false };
  const printable = value
    .replace(/\r\n?/g, "\n")
    .replace(/[\p{Cc}\p{Cs}\u200b-\u200f\u202a-\u202e\u2060-\u2069\ufeff]/gu, (char) =>
      char === "\n" || char === "\t" ? char : "",
    );
  const text = keepLines
    ? printable
        .split("\n")
        .map((line) => line.replace(/\s+/g, " ").trim())
        .join("\n")
        .replace(/\n{3,}/g, "\n\n")
        .trim()
    : printable.replace(/\s+/g, " ").trim();
  if (text.length <= maxLength) return { text, truncated: false };
  let cut = text.slice(0, maxLength - 1);
  if (/[\ud800-\udbff]$/.test(cut)) cut = cut.slice(0, -1);
  return { text: `${cut.trimEnd()}…`, truncated: true };
}

function integerIn(value: unknown, max: number): number | null {
  if (typeof value !== "number" || !Number.isFinite(value)) return null;
  const rounded = Math.round(value);
  return rounded >= 1 && rounded <= max ? rounded : null;
}

function parseQuantity(value: unknown): number | null {
  if (typeof value !== "number" || !Number.isFinite(value)) return null;
  const rounded = Math.round(value * 1_000) / 1_000;
  return rounded > 0 && rounded <= LIMITS.quantity ? rounded : null;
}

function parseIngredient(raw: unknown): ImportedIngredient | null {
  if (!isRecord(raw)) return null;
  const name = cleanText(raw.name, LIMITS.name);
  if (name.text === "") return null;
  const quantity = parseQuantity(raw.quantity);
  const unit = cleanText(raw.unit, LIMITS.unit);
  const amount = cleanText(raw.rawAmount, LIMITS.rawAmount);
  const rawAmount =
    amount.text !== "" || quantity === null ? amount.text : `${quantity} ${unit.text}`.trim();
  return {
    name: name.text,
    quantity,
    unit: unit.text === "" ? null : unit.text,
    rawAmount,
    uncertain: raw.uncertain === true || name.truncated || unit.truncated || amount.truncated,
  };
}

function parseStep(raw: unknown): ImportedStep | null {
  if (!isRecord(raw)) return null;
  const { text, truncated } = cleanText(raw.text, LIMITS.step, true);
  return text === "" ? null : { text, uncertain: raw.uncertain === true || truncated };
}

function parseList<T>(raw: unknown[], parse: (entry: unknown) => T | null, max: number): T[] {
  const result: T[] = [];
  for (const entry of raw) {
    const parsed = parse(entry);
    if (parsed !== null) result.push(parsed);
    if (result.length === max) break;
  }
  return result;
}

/**
 * Prüft die Modellantwort noch einmal selbst: unbekannte Felder fallen weg,
 * ungültige Einträge werden verworfen, Texte und Listen gekürzt. Gekürztes gilt
 * als unsicher, damit es im Editor auffällt.
 */
export function parseModelResponse(raw: unknown): ParsedModelResponse {
  if (!isRecord(raw) || typeof raw.isRecipe !== "boolean") return { kind: "invalid" };
  if (!raw.isRecipe) return { kind: "none" };
  if (!Array.isArray(raw.ingredients) || !Array.isArray(raw.steps)) return { kind: "invalid" };

  const ingredients = parseList(raw.ingredients, parseIngredient, LIMITS.ingredients);
  const steps = parseList(raw.steps, parseStep, LIMITS.steps);
  if (ingredients.length === 0 && steps.length === 0) return { kind: "none" };

  const diets: unknown[] = Array.isArray(raw.diets) ? raw.diets : [];
  return {
    kind: "recipe",
    recipe: {
      title: cleanText(raw.title, LIMITS.title).text,
      description: cleanText(raw.description, LIMITS.description, true).text,
      servings: integerIn(raw.servings, LIMITS.servings),
      totalMinutes: integerIn(raw.totalMinutes, LIMITS.totalMinutes),
      ingredients,
      steps,
      diets: DIETS.filter((diet) => diets.includes(diet)),
    },
  };
}
