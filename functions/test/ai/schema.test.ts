import { describe, expect, it } from "vitest";

import { LIMITS, parseModelResponse } from "../../src/ai/schema";

const flour = { name: "Mehl", quantity: 250, unit: "g", rawAmount: "250 g", uncertain: false };
const step = { text: "Alles verrühren.", uncertain: false };
const valid = {
  isRecipe: true,
  title: "Pfannkuchen",
  description: "",
  servings: 4,
  totalMinutes: 30,
  ingredients: [flour],
  steps: [step],
  diets: ["vegetarian"],
};

function recipe(overrides: Record<string, unknown>) {
  const parsed = parseModelResponse({ ...valid, ...overrides });
  if (parsed.kind !== "recipe") throw new Error(parsed.kind);
  return parsed.recipe;
}

const ingredient = (overrides: Record<string, unknown>) =>
  recipe({ ingredients: [{ ...flour, ...overrides }] }).ingredients[0];

describe("parseModelResponse", () => {
  it("übernimmt eine gültige Antwort ohne das Hilfsfeld isRecipe", () => {
    const { isRecipe, ...expected } = valid;
    expect(isRecipe).toBe(true);
    expect(recipe({})).toEqual(expected);
  });

  it.each([null, "text", [], 3, {}, { ...valid, isRecipe: "ja" }, { ...valid, steps: "x" }, { ...valid, ingredients: null }])(
    "weist eine Antwort außerhalb des Schemas ab: %j",
    (raw) => {
      expect(parseModelResponse(raw)).toEqual({ kind: "invalid" });
    },
  );

  it("erkennt „kein Rezept“, auch wenn nur Leeres kommt", () => {
    expect(parseModelResponse({ isRecipe: false })).toEqual({ kind: "none" });
    expect(parseModelResponse({ ...valid, ingredients: [{ name: " " }], steps: [{ text: "" }] })).toEqual({ kind: "none" });
  });

  it("lässt unbekannte Felder und ungültige Einträge weg", () => {
    const result = recipe({
      admin: true,
      ingredients: [null, "Mehl", { ...flour, name: 5 }, { ...flour, link: "x" }],
      steps: [null, "Text", { text: 7 }, { ...step, html: "x" }],
      diets: ["vegan", "keto", 7, "vegan"],
    });
    expect(result.ingredients).toEqual([flour]);
    expect(result.steps).toEqual([step]);
    expect(result.diets).toEqual(["vegan"]);
    expect(result).not.toHaveProperty("admin");
  });

  it.each([0, -1, 100, NaN, Infinity, "4", null])("macht aus servings %j null", (servings) => {
    expect(recipe({ servings }).servings).toBeNull();
  });

  it.each([0, -5, LIMITS.totalMinutes + 1, "30"])("macht aus totalMinutes %j null", (totalMinutes) => {
    expect(recipe({ totalMinutes }).totalMinutes).toBeNull();
  });

  it.each([[1 / 3, 0.333], [1.5, 1.5], [0, null], [-1, null], [NaN, null], [1e9, null], ["2", null]])(
    "liest quantity %j als %j",
    (quantity, expected) => {
      expect(ingredient({ quantity })?.quantity).toBe(expected);
    },
  );

  it("verliert die Menge nie, auch wenn rawAmount fehlt", () => {
    expect(ingredient({ rawAmount: undefined })?.rawAmount).toBe("250 g");
    expect(ingredient({ rawAmount: "", unit: null })?.rawAmount).toBe("250");
    expect(ingredient({ rawAmount: "etwas", quantity: null, unit: "" })).toMatchObject({ rawAmount: "etwas", unit: null });
  });

  it("kürzt auf die Grenzen des Datenmodells und markiert Gekürztes als unsicher", () => {
    const long = "x".repeat(5_000);
    const result = recipe({
      title: long,
      description: long,
      ingredients: [{ ...flour, name: long }],
      steps: [{ text: long, uncertain: false }],
    });
    expect(result.title).toHaveLength(LIMITS.title);
    expect(result.description).toHaveLength(LIMITS.description);
    expect(result.ingredients[0]?.name).toHaveLength(LIMITS.name);
    expect(result.ingredients[0]?.uncertain).toBe(true);
    expect(result.steps[0]?.text).toHaveLength(LIMITS.step);
    expect(result.steps[0]?.uncertain).toBe(true);
  });

  it("begrenzt die Listen", () => {
    const result = recipe({ ingredients: Array(300).fill(flour), steps: Array(300).fill(step) });
    expect(result.ingredients).toHaveLength(LIMITS.ingredients);
    expect(result.steps).toHaveLength(LIMITS.steps);
  });

  it("zerteilt beim Kürzen kein Emoji", () => {
    const { title } = recipe({ title: `${"x".repeat(LIMITS.title - 2)}🍕🍕` });
    expect(title).toBe(`${"x".repeat(LIMITS.title - 2)}…`);
  });

  it("entfernt Steuer- und Richtungszeichen, behält Absätze in Beschreibung und Schritten", () => {
    const result = recipe({ title: "Pfann\u0000kuchen\u202e\n süß", description: "a\r\n\r\n\r\n\r\nb  c" });
    expect(result.title).toBe("Pfannkuchen süß");
    expect(result.description).toBe("a\n\nb c");
  });
});
