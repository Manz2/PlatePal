import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { parseAmount } from "../../scripts/amount-parser";

const cases = JSON.parse(
  readFileSync(new URL("../../../test/fixtures/amounts.json", import.meta.url), "utf8"),
) as { raw: string; quantity: number | null; unit: string | null }[];

describe("Mengen erkennen (gemeinsame Fixture mit der App)", () => {
  it.each(cases)("$raw", ({ raw, quantity, unit }) => {
    expect(parseAmount(raw)).toEqual({ quantity, unit });
  });
});
