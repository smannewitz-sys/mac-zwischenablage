# TenClip-Symbole

Gewählter Entwurf: **A · Stapel „10“** (Auswahl am 13.12.2026, alle vier Entwürfe in `Entwuerfe.png`).

| Datei | Zweck |
|---|---|
| `AppIcon.svg` | Vorlage für das App-Symbol (1024 × 1024) |
| `MenuBarIcon.svg` | Vorlage für das Menüleisten-Symbol (Template-Bild, nur Schwarz/Transparenz) |
| `export.js` | Rendert SVG → PNG mit Playwright/Chromium |

Die fertigen Bilder liegen in `App/Resources/`:

- `AppIcon.iconset/` – alle Größen von 16 bis 1024 px. `scripts/build-app.sh` macht daraus mit `iconutil` die `AppIcon.icns`.
- `MenuBar/MenuBarIconTemplate.png` (18 px) und `@2x` (36 px). Der Name endet auf `Template`, damit macOS das Symbol automatisch hell oder dunkel einfärbt.

Schrift der „10“: Inter Display ExtraBold (SIL Open Font License). Die Schrift ist nur zum Rendern nötig, nicht in der App.
