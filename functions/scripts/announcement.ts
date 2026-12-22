/**
 * Hinweis-Rezept für alle, die noch die alte App nutzen. Die Kennung sortiert
 * vor allen Push-IDs, die alte App zeigt es dadurch zuerst. Alle Ernährungs-
 * Häkchen sind gesetzt, damit kein Filter es ausblendet. Die alte App stürzt
 * bei fehlenden Listen oder Häkchen ab, deshalb ist jedes Feld gefüllt.
 */
export const announcementId = "-0-platepal-update";

export function announcement(uid: string) {
  return {
    id: announcementId, creator: uid,
    title: "Bitte PlatePal aktualisieren",
    description: "Deine Rezepte sind in die neue Version umgezogen. Bitte aktualisiere die App im Store.",
    guideText: [
      "Öffne den App Store oder Google Play.",
      "Suche nach PlatePal und tippe auf Aktualisieren.",
      "Melde dich wie gewohnt an. Deine Rezepte sind schon da.",
      "Neue Rezepte und Änderungen in dieser alten Version werden nicht mehr gespeichert.",
    ],
    ingredients: [{ name: "PlatePal 3.0.0", amount: "1 Update" }],
    image: "", vegan: true, vegetarisch: true, glutenfrei: true,
    isSubscription: false, privateRecipe: false,
  };
}
