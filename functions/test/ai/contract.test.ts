import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { describe, expect, it } from "vitest";

import "../../src/lib/options";
import { recipeImport } from "../../src/ai/recipeImport";
import { parseModelResponse } from "../../src/ai/schema";

// Dieselbe Datei liest der Dart-Test des Repositories. Ändert sich das
// Antwort-Schema, schlägt einer der beiden Tests fehl.
const fixturePath = resolve(__dirname, "../../../test/fixtures/recipe_import_response.json");

describe("Vertrag zwischen Function und App", () => {
  it("die Fixture der App ist eine gültige, unveränderte Function-Antwort", () => {
    const fixture = JSON.parse(readFileSync(fixturePath, "utf8")) as Record<string, unknown>;
    const parsed = parseModelResponse({ isRecipe: true, ...fixture });
    if (parsed.kind !== "recipe") throw new Error(parsed.kind);
    expect({ ...parsed.recipe, sourceUrl: null }).toEqual(fixture);
    expect(parsed.recipe.ingredients.some(({ uncertain }) => uncertain)).toBe(true);
    expect(parsed.recipe.steps.some(({ uncertain }) => uncertain)).toBe(true);
  });

  it("die Callable läuft in europe-west3 und hat Luft über dem Zeitlimit", () => {
    const { __endpoint: endpoint } = recipeImport as unknown as {
      __endpoint: { region?: string[]; timeoutSeconds?: number };
    };
    expect(endpoint.region).toEqual(["europe-west3"]);
    expect(endpoint.timeoutSeconds).toBeGreaterThan(60);
  });
});
