# ADR-0001: Architektur, Stack und Doku wie in Movies

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
PlatePal soll umgebaut werden. Movies hat denselben Umbau von derselben Ausgangslage aus hinter sich, und beide Apps werden von denselben Leuten gepflegt.

## Entscheidung
PlatePal übernimmt aus Movies: Feature-first-Schichten, Riverpod 3 mit Generator, Firestore statt Realtime Database, freezed, go_router, gen-l10n, material_ui, Functions in TypeScript, GitHub Actions und die Doku-Struktur. Code wird kopiert und angepasst, ein gemeinsames Paket gibt es vorerst nicht.

## Betrachtete Alternativen
- **React Native oder nativ** – alles müsste neu entstehen.
- **Supabase** – Umzug von Konten, Bildern und Offline-Sync kostet mehr, als er bringt.

## Konsequenzen
Begründungen der Einzelentscheidungen stehen in den [Movies-ADRs](https://github.com/Manz2/movies/blob/main/docs/adr/README.md).
