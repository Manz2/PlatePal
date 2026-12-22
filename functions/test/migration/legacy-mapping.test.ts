import { describe, expect, it } from "vitest";
import { announcement, announcementId } from "../../scripts/announcement";
import {
  copyId, imageSource, mapLegacy, mapRecipe, type PlannedAccount,
} from "../../scripts/legacy-mapping";

const bucket = "demo.appspot.com";
const url = (path: string, from = bucket) =>
  `https://firebasestorage.googleapis.com/v0/b/${from}/o/${encodeURIComponent(path)}?alt=media&token=t`;
const pushId = "-NjEtLV-------------";

/** So schreibt die alte App ein Rezept (Recipe.toJson, leere Felder fehlen in der RTDB). */
const legacy = (changes: Record<string, unknown> = {}) => ({
  id: pushId, creator: "a", isSubscription: false, privateRecipe: false, image: url("images/x.jpg"),
  title: "Suppe", description: "Warm", guideText: ["Schneiden", "Kochen"],
  ingredients: [{ name: "Mehl", amount: "200 g" }, { name: "Salz", amount: "etwas" }],
  vegetarisch: true, vegan: false, glutenfrei: true, webURL: "https://example.com/r", ...changes,
});

function recipe(value: unknown, id = pushId) {
  const mapped = mapRecipe("a", id, value, [bucket]);
  if (!("fields" in mapped)) throw new Error("nicht übernommen");
  return { ...mapped, codes: mapped.issues.map(issue => issue.code) };
}
const accounts = (users: unknown, options = {}) => mapLegacy({ users }, { buckets: [bucket], ...options });
function account(list: PlannedAccount[], uid: string) {
  const found = list.find(entry => entry.uid === uid);
  if (!found) throw new Error("Konto fehlt");
  return found;
}
const codes = (entry: PlannedAccount) => entry.issues.map(issue => issue.code);

describe("Rezept", () => {
  it("übersetzt alle Felder", () => {
    const mapped = recipe(legacy({ attachments: [url("attachments/1.png"), url("attachments/2.png")] }));
    expect(mapped.codes).toEqual([]);
    expect(mapped.cover).toBe("images/x.jpg");
    expect(mapped.attachments).toEqual(["attachments/1.png", "attachments/2.png"]);
    const createdAt = new Date("2023-11-14T22:13:20.000Z");
    expect(mapped.fields).toEqual({
      title: "Suppe", description: "Warm", servings: null, totalMinutes: null,
      ingredients: [
        { name: "Mehl", quantity: 200, unit: "g", rawAmount: "200 g" },
        { name: "Salz", quantity: null, unit: null, rawAmount: "etwas" },
      ],
      steps: ["Schneiden", "Kochen"], diets: ["vegetarian", "glutenFree"], isFavorite: false,
      sourceUrl: "https://example.com/r", createdAt, updatedAt: createdAt, schemaVersion: 1,
    });
  });

  it("liest Listen, die als Map oder mit Lücken gespeichert sind, in Zahlenfolge", () => {
    const mapped = recipe(legacy({
      guideText: { 10: "drei", 2: "zwei", 0: "eins" },
      ingredients: [null, { name: "Ei", amount: 3 }, "Pfeffer", {}],
    }));
    expect(mapped.fields.steps).toEqual(["eins", "zwei", "drei"]);
    expect(mapped.fields.ingredients).toEqual([
      { name: "Ei", quantity: 3, unit: null, rawAmount: "3" },
      { name: "Pfeffer", quantity: null, unit: null, rawAmount: "" },
    ]);
    expect(mapped.codes).toEqual(["ingredientEmpty"]);
  });

  it("rettet, was da ist, und meldet den Rest", () => {
    const mapped = recipe({ guideText: "Nur ein Text", title: "null", image: "null", webURL: "javascript:alert(1)" }, "eigene-id");
    expect(mapped.fields).toMatchObject({
      title: "Ohne Titel", description: "", steps: ["Nur ein Text"], ingredients: [], diets: [], sourceUrl: null,
      createdAt: new Date(0),
    });
    expect(mapped.cover).toBeNull();
    expect(mapped.codes).toEqual([
      "listInvalid", "titleMissing", "sourceUrlInvalid", "createdAtUnknown", "dietInvalid", "dietInvalid", "dietInvalid",
    ]);
  });

  it("kürzt auf die Grenzen, ohne Zeichenpaare zu zerschneiden", () => {
    const mapped = recipe(legacy({
      title: `${"x".repeat(199)}🍲`, description: "d".repeat(2001),
      guideText: Array.from({ length: 201 }, (_, i) => `Schritt ${i}`),
      attachments: Array.from({ length: 9 }, (_, i) => url(`attachments/${i}.jpg`)),
    }));
    expect(mapped.fields.title).toBe("x".repeat(199));
    expect(mapped.fields.description).toHaveLength(2000);
    expect(mapped.fields.steps).toHaveLength(200);
    expect(mapped.attachments).toHaveLength(8);
    expect(mapped.issues.map(({ code, detail }) => [code, detail])).toEqual([
      ["listShortened", "attachments 9"], ["textShortened", "title 201"], ["textShortened", "description 2001"],
      ["listShortened", "steps 201"],
    ]);
  });

  it.each([true, "text", ["liste"], {}, { id: pushId }])("übernimmt %j nicht und wirft nicht", value => {
    expect(mapRecipe("a", pushId, value, [bucket]).issues[0]?.code).toBe("recipeBroken");
  });

  it("lässt Links weg, an denen die Regeln jede Änderung scheitern ließen", () => {
    const link = (length: number) => `https://example.com/${"a".repeat(length - 20)}`;
    expect(recipe(legacy({ webURL: link(2000) })).fields.sourceUrl).toBe(link(2000));
    const tooLong = recipe(legacy({ webURL: link(2001) }));
    expect(tooLong.fields.sourceUrl).toBeNull();
    expect(tooLong.codes).toContain("sourceUrlInvalid");
  });

  it("ergänzt https bei nackten Adressen", () => {
    expect(recipe(legacy({ webURL: "www.example.com/a" })).fields.sourceUrl).toBe("https://www.example.com/a");
  });
});

describe("Bildadressen", () => {
  const resolve = (value: unknown) => imageSource(value, ["images", "attachments"], [bucket, "alt.appspot.com"]);
  it("löst Download-URL, gs-Adresse und Pfad auf", () => {
    const object = { type: "object", path: "images/a b.jpg" };
    expect(resolve(url("images/a b.jpg"))).toEqual(object);
    expect(resolve(url("images/a b.jpg", "alt.appspot.com"))).toEqual(object);
    expect(resolve(`gs://${bucket}/images/a b.jpg`)).toEqual(object);
    expect(resolve("images/a b.jpg")).toEqual(object);
    expect(imageSource("uid.png", ["userImages"], [bucket])).toEqual({ type: "object", path: "userImages/uid.png" });
  });
  it("erkennt fehlende Bilder und den Platzhalter", () => {
    for (const value of [undefined, "", " ", "null"]) expect(resolve(value)).toEqual({ type: "none" });
    expect(resolve(url("images/placeholder.png", "fremd"))).toEqual({ type: "placeholder" });
    expect(resolve("assets/images/placeholder.png")).toEqual({ type: "placeholder" });
  });
  it.each([
    "https://example.com/a.jpg", url("images/a.jpg", "fremd"), url("users/b/recipes/r/geheim.jpg"),
    url("userImages/b.jpg"), "images/../users/b.jpg", "images/", "data:image/png;base64,AA", `https://x/v0/b/${bucket}/o/%E0`,
  ])("liest %s nicht", value => {
    expect(resolve(value)).toEqual({ type: "foreign" });
  });
});

describe("Konten", () => {
  it("kopiert Gruppenrezepte nur in der Richtung, in der sie heute sichtbar sind", () => {
    const users = {
      a: { name: "A", gruppe: { b: true, a: true, weg: true, x: true }, rezepte: { [pushId]: legacy() },
        favoriten: { [pushId]: "b", alt: "b", fremd: "c" } },
      b: { name: "B", gruppe: { c: true }, rezepte: { [pushId]: legacy({ title: "Von B" }) } },
      c: { name: "C", rezepte: { fremd: legacy({ title: "Von C" }) } },
      x: { name: "X", deleted: true, rezepte: { [pushId]: legacy() } },
    };
    const result = accounts(users);
    const a = account(result, "a");
    expect(a.recipes.map(({ kind, recipeId, fields }) => [kind, recipeId, fields.title, fields.isFavorite])).toEqual([
      ["own", pushId, "Suppe", false], ["copy", copyId("b", pushId), "Von B", true],
    ]);
    expect(a.favorites).toEqual({ source: 3, mapped: 1 });
    expect(codes(a)).toEqual(expect.arrayContaining([
      "groupSelf", "groupMemberMissing", "groupMemberDeleted", "favoriteDangling", "favoriteOutsideGroup",
    ]));
    expect(account(result, "b").recipes.map(entry => entry.fields.isFavorite)).toEqual([false, false]);
    expect(account(result, "c").recipes).toHaveLength(1);
    expect(account(result, "x")).toMatchObject({ status: "deleted", recipes: [], profile: null });
    expect(copyId("b", pushId)).not.toBe(copyId("c", pushId));
    // Ein einzelnes Konto ergibt denselben Plan wie im Gesamtlauf.
    expect(accounts(users, { uid: "a" })).toEqual([a]);
    expect(() => accounts(users, { uid: "nie" })).toThrow("Konto nicht gefunden");
  });

  it("markiert das eigene Rezept, wenn der Ersteller nicht mehr stimmt", () => {
    const [a] = accounts({ a: { name: "A", rezepte: { r: legacy() }, favoriten: { r: "null" } } });
    expect(a?.recipes[0]?.fields.isFavorite).toBe(true);
  });

  it("nimmt das Hinweis-Rezept nie mit", () => {
    const rezepte = { [announcementId]: announcement("b"), [pushId]: legacy() };
    const result = accounts({ a: { name: "A", gruppe: { b: true }, rezepte }, b: { name: "B", rezepte } });
    expect(result.map(entry => entry.recipes.length)).toEqual([2, 1]);
    expect(JSON.stringify(result)).not.toContain("aktualisieren");
    expect([pushId, announcementId].sort()[0]).toBe(announcementId);
  });

  it("überspringt Konten ohne Anmeldung und meldet gelöschte, die noch eine haben", () => {
    const users = { a: { name: "A" }, b: { name: "B", deleted: true }, c: "kaputt", d: {} };
    const result = accounts(users, { missingAuth: new Set(["a"]) });
    expect(result.map(({ uid, status }) => [uid, status])).toEqual([
      ["a", "noAuthUser"], ["b", "deleted"], ["c", "invalid"], ["d", "migrate"],
    ]);
    expect(result.flatMap(codes)).toEqual(["noAuthUser", "deletedButAuthExists", "accountInvalid", "nameMissing"]);
  });

  it("kürzt Namen und findet das Profilbild", () => {
    const [a] = accounts({ a: { name: "n".repeat(61), image: "a.png" } });
    expect(a?.profile).toMatchObject({ displayName: "n".repeat(60), photo: "userImages/a.png" });
  });

  it("verträgt eine leere Datenbank und lehnt eine kaputte Wurzel ab", () => {
    expect(mapLegacy(null, { buckets: [] })).toEqual([]);
    expect(() => mapLegacy([], { buckets: [] })).toThrow("Wurzel");
    expect(() => mapLegacy({ users: true }, { buckets: [] })).toThrow("users");
  });
});
