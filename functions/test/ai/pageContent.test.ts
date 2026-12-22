import { describe, expect, it } from "vitest";

import { extractJsonLdRecipe, htmlToText, pageContent } from "../../src/ai/pageContent";

const ld = (data: unknown) =>
  `<html><head><script type="application/ld+json">${JSON.stringify(data)}</script></head><body>Text der Seite</body></html>`;
const recipe = {
  "@type": "Recipe",
  name: "Pfannkuchen",
  recipeYield: "4 Portionen",
  recipeIngredient: ["250 g Mehl", "&frac12; l Milch"],
  recipeInstructions: [{ "@type": "HowToStep", text: "<p>Verrühren.</p>", url: "https://example.com/#1" }],
  author: { name: "Erika Mustermann" },
  review: [{ reviewBody: "Lecker" }],
};

describe("extractJsonLdRecipe", () => {
  it.each([
    ["direkt", recipe],
    ["in @graph", { "@graph": [{ "@type": "WebPage" }, recipe] }],
    ["als Liste mit mehreren Typen", [{ "@type": "Organization" }, { ...recipe, "@type": ["Recipe", "NewsArticle"] }]],
    ["mit voller Typ-URL", { mainEntity: { ...recipe, "@type": "https://schema.org/Recipe" } }],
  ])("findet das Rezept %s", (_label, data) => {
    expect(JSON.parse(extractJsonLdRecipe(ld(data)) ?? "")).toEqual({
      name: "Pfannkuchen",
      recipeYield: "4 Portionen",
      recipeIngredient: ["250 g Mehl", "½ l Milch"],
      recipeInstructions: [{ text: "Verrühren." }],
    });
  });

  it("gibt weder Autor noch Bewertungen weiter", () => {
    const content = pageContent(ld(recipe));
    expect(content).not.toContain("Mustermann");
    expect(content).not.toContain("Lecker");
  });

  it.each([
    ["anderem Typ", ld({ "@type": "Article", name: "x" })],
    ["leerem Rezept", ld({ "@type": "Recipe", name: "x", recipeIngredient: [] })],
    ["kaputtem JSON", '<script type="application/ld+json">{kaputt</script>Text der Seite'],
    ["offenem Script", '<script type="application/ld+json">{"@type":"Recipe"'],
  ])("liefert null bei %s", (_label, html) => {
    expect(extractJsonLdRecipe(html)).toBeNull();
  });

  it("nimmt das Rezept auch nach einem kaputten Block", () => {
    expect(extractJsonLdRecipe(`<script type='application/ld+json'>{</script>${ld(recipe)}`)).toContain("Pfannkuchen");
  });
});

describe("htmlToText", () => {
  it("behält sichtbaren Text zeilenweise und lässt Technik weg", () => {
    const html = `<!doctype html><head><title>T</title><style>p{}</style></head><body><nav>Menü</nav><!-- weg -->
      <h1>Käse&shy;kuchen</h1><p>200&nbsp;g <b>Quark</b> &amp; 2 &lt; 3 &#8211; &#x1F355;</p>
      <script>boese("<p>x</p>")</script><ul><li>Eins</li><li>Zwei</li></ul><td>1</td><td>EL</td></body>`;
    expect(htmlToText(html)).toBe("Käsekuchen\n200 g Quark & 2 < 3 – 🍕\nEins\nZwei\n1 EL");
  });

  it("bleibt bei kaputtem HTML, Umlauten in Großschrift und einzelnen Klammern richtig", () => {
    expect(htmlToText("İİİ <SCRIPT>x</SCRIPT>5 < 6 <p>Ende")).toBe("İİİ\n5 < 6\nEnde");
    expect(htmlToText("Anfang <a href='x")).toBe("Anfang");
    expect(htmlToText("<svg/>Rest")).toBe("Rest");
  });

  // Quadratische Laufzeit bräuchte hier viele Minuten.
  it("läuft auch bei 2 MB offener Tags linear", { timeout: 30_000 }, () => {
    const started = Date.now();
    for (const part of ["<select>", "<script>", "<!--", "<", "&#", '<script type="application/ld+json">']) {
      pageContent(part.repeat(Math.floor(2_000_000 / part.length)));
    }
    expect(Date.now() - started).toBeLessThan(25_000);
  });
});

describe("pageContent", () => {
  it("fällt auf den Text zurück und begrenzt die Länge", () => {
    expect(pageContent("<p>Nur Text</p>")).toBe("Nur Text");
    expect(pageContent("x".repeat(100_000))).toHaveLength(60_000);
  });
});
