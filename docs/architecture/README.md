# Architektur

> **Status:** in Umsetzung. Verbindlich für neuen Code. Fehlende Dokumente entstehen mit dem zugehörigen Code; die Nummern entsprechen denen in Movies.

| # | Dokument | Inhalt |
|---|---|---|
| 01 | [Überblick](01-overview.md) | Zweck, Ziele, Systemkontext, Stack |
| 02 | [Struktur & Schichten](02-structure-and-layers.md) | Ordner, Schichten, Regeln |
| 03 | [Datenmodell](03-data-model.md) | Domain-Modelle, Firestore, Storage, Umzug |
| 04 | [State & Datenfluss](04-state-and-data-flow.md) | Riverpod, Schreibpfad, Abmelden, Navigation |
| 05 | [Design-System](05-design-system.md) | Palette, Schrift, Bausteine, Regeln |
| 06 | [Sicherheit & Multi-Tenancy](06-security-and-multi-tenancy.md) | Zugriffsregeln, Konto löschen, Aufräumen, App Check |
| 07 | [Fehlerbehandlung & Observability](07-error-handling-and-observability.md) | Fehlertypen, Offline, Bilder, Mindestversion, Logging |
| 08 | [Umgebung, Konfiguration & CI](08-environments-config-ci.md) | Firebase-Projekt, lokale Dateien, Schalter, GitHub Actions, Codemagic |
| 09 | [Teststrategie](09-testing.md) | Ebenen, Konventionen, Grenzen |
| 10 | [Datenumzug](10-migration.md) | Umzugsskript, Wiederholung, Ablauf am Stichtag (in Movies: Performance) |
| 11 | [KI-Import](11-ai-import.md) | Vertrag zwischen App und Function |
