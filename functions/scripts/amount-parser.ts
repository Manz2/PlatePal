export interface ParsedAmount {
  quantity: number | null;
  unit: string | null;
}

const fractions: Record<string, number> = {
  "¼": 1 / 4, "½": 1 / 2, "¾": 3 / 4, "⅓": 1 / 3, "⅔": 2 / 3,
  "⅕": 1 / 5, "⅖": 2 / 5, "⅗": 3 / 5, "⅘": 4 / 5, "⅙": 1 / 6, "⅚": 5 / 6,
  "⅛": 1 / 8, "⅜": 3 / 8, "⅝": 5 / 8, "⅞": 7 / 8,
};
const fractionChars = Object.keys(fractions).join("");

/** „1 1/2“, „1½“, „1/2“, „½“, „1,5“ oder „200“, danach der Rest. */
const amount = new RegExp(
  "^(?:"
  + "(?:(?<whole>\\d{1,3})\\s+)?(?<numerator>\\d{1,3})\\s?[/⁄]\\s?(?<denominator>\\d{1,3})"
  + `|(?<mixed>\\d{1,3})?\\s*(?<unicode>[${fractionChars}])`
  + "|(?<number>\\d{1,6})(?:[.,](?<decimals>\\d{1,3}))?"
  + ")(?<rest>.*)$", "su",
);
/** Zeichen, nach denen die Zahl kein fertiger Wert ist („2-3“, „1 000“). */
const unfinished = new RegExp(`^[\\d.,/⁄\\-–—~+${fractionChars}]`, "u");
/** Eine zweite Menge außerhalb von Klammern („2 bis 3“, „1 EL + 1 TL“). */
const secondAmount = new RegExp(
  `(?:[\\-–—+&/]|(?<!\\p{L})(?:bis|oder|und|plus|to|or|and))\\s*[\\d${fractionChars}]`, "iu",
);

function quantityOf(groups: Record<string, string | undefined>): number | null {
  if (groups.unicode) return Number(groups.mixed ?? 0) + (fractions[groups.unicode] ?? 0);
  if (groups.denominator) {
    const denominator = Number(groups.denominator);
    if (denominator === 0) return null;
    return Number(groups.whole ?? 0) + Number(groups.numerator) / denominator;
  }
  if (!groups.decimals) return Number(groups.number);
  // „1.000“ kann eins oder tausend heißen, „0,125“ dagegen nur ein Achtel.
  if (groups.decimals.length === 3 && Number(groups.number) !== 0) return null;
  return Number(`${groups.number ?? "0"}.${groups.decimals}`);
}

/**
 * Liest Zahl und Einheit aus dem Originaltext einer Menge. Beides ist `null`,
 * wenn sich damit nicht sicher rechnen lässt. Gegenstück in Dart:
 * `lib/features/recipes/domain/amount_parser.dart`; beide testen gegen
 * `test/fixtures/amounts.json`.
 */
export function parseAmount(raw: string): ParsedAmount {
  const unknown = { quantity: null, unit: null };
  const groups = amount.exec(raw.trim())?.groups;
  if (!groups) return unknown;
  const rest = (groups.rest ?? "").trim();
  if (unfinished.test(rest) || secondAmount.test(rest.replace(/\([^)]*\)/g, ""))) return unknown;
  const quantity = quantityOf(groups);
  if (quantity === null || quantity <= 0) return unknown;
  return { quantity, unit: rest || null };
}
