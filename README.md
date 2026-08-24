# Health Data Hub

A Flutter build of the **Medical & Fitness** module from the Aug 2026 assignment brief — a dark, animated health dashboard that reads a person's phenotype organ by organ, drills into individual biomarkers, and explains what each number means.

Everything on screen is rebuilt 1:1 from the supplied Figma file and PDFs. Fonts, dial geometry, arc angles, tick counts and colours were measured out of the design source rather than eyeballed (see [Design fidelity](#design-fidelity)).

![Health Data Hub](docs/hero.png)

<p align="left">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white">
  <img alt="Architecture" src="https://img.shields.io/badge/architecture-clean-6f42c1">
  <img alt="State" src="https://img.shields.io/badge/state-bloc%20%2F%20cubit-13B9FD">
  <img alt="Tests" src="https://img.shields.io/badge/tests-8%20passing-2ea043">
</p>

---

## Table of contents

- [Download](#download)
- [What it does](#what-it-does)
- [Screens](#screens)
- [Design fidelity](#design-fidelity)
- [Architecture](#architecture)
- [Motion](#motion)
- [Getting started](#getting-started)
- [Project layout](#project-layout)
- [Testing](#testing)
- [Notes](#notes)

---

## Download

| Build | Size | File |
|---|---|---|
| Android release (universal) | ~37 MB | [`release/health-data-hub-v1.0.0.apk`](release/health-data-hub-v1.0.0.apk) |

Sideload it directly, or build your own with `flutter build apk --release`. Split-per-ABI builds come out around 20 MB if you need a smaller artefact.

---

## What it does

- **Whole-body overview** — the landing screen. A wireframe figure on a holographic pedestal with condition callouts pinned to it, a hormone trend chart, an explainer card, an immunity dial and strength/weakness chips.
- **Organ reports** — heart, lungs, kidneys and brain. Each one repaints the entire screen in that organ's colour: backdrop, glow, dial, cards, chips and risk rows all follow one palette.
- **Biomarker detail** — a six-band arc meter, the reading with its status, the full range legend, the parameters that influence it and a plain-English explainer.
- **Metrics drawer** — right-hand sheet to switch organ, opened from the figure in the app bar.

Flow:

```mermaid
flowchart LR
    S[Splash] --> B[Health Conditions Overview<br/><i>home</i>]
    B -->|figure icon| D[Organ Metrics drawer]
    D -->|pick organ| O[Organ report<br/>heart / lungs / kidneys / brain]
    O -->|risk row or callout| M[Biomarker detail]
    O -->|back / figure icon| B
    M -->|back| O
```

---

## Screens

<details open>
<summary><b>Home — Health Conditions Overview</b></summary>
<br>

| Overview | Trend chart | Immunity |
|---|---|---|
| <img src="docs/screenshots/02-body-overview.png" width="260"> | <img src="docs/screenshots/03-body-chart.png" width="260"> | <img src="docs/screenshots/04-body-immunity.png" width="260"> |

The only screen with the Genotype / Phenotype toggle — exactly as the design has it. Callouts anchor themselves next to their marker dot rather than to the screen edge, so they stay tied to the anatomy at any width.

</details>

<details>
<summary><b>Organ report — heart</b></summary>
<br>

| Overview | Condition dial | Recommendation | Risk assessment |
|---|---|---|---|
| <img src="docs/screenshots/05-heart-overview.png" width="200"> | <img src="docs/screenshots/06-heart-dial.png" width="200"> | <img src="docs/screenshots/07-heart-recommendation.png" width="200"> | <img src="docs/screenshots/08-heart-risks.png" width="200"> |

</details>

<details>
<summary><b>Organ report — lungs (palette swap)</b></summary>
<br>

<img src="docs/screenshots/09-lungs-overview.png" width="260">

Same widget tree, different `OrganPalette`. Nothing about the layout is duplicated per organ.

</details>

<details>
<summary><b>Metrics drawer</b></summary>
<br>

<img src="docs/screenshots/10-organ-drawer.png" width="260">

</details>

<details>
<summary><b>Biomarker detail</b></summary>
<br>

| Reading & ranges | Impacts & explainer |
|---|---|
| <img src="docs/screenshots/11-biomarker-detail.png" width="260"> | <img src="docs/screenshots/12-biomarker-about.png" width="260"> |

</details>

<details>
<summary><b>Splash</b></summary>
<br>

<img src="docs/screenshots/01-splash.png" width="260">

The figure is handed to the home screen through a `Hero`, so the app opens on the artwork it just showed you.

</details>

---

## Design fidelity

The `.fig` file is a ZIP holding a zstd-compressed kiwi payload. Unpacking it gave the actual type stack instead of a guess:

| Element | Family |
|---|---|
| Section headings, toggle, big scores | Orbitron |
| App bar title, paragraphs, `Weakness :` labels | Exo 2 |
| Callout bubbles on the organ | Space Grotesk |
| `View in Details` links, marker chips | Space Mono |
| Risk rows, ABOUT paragraphs | Open Sans |
| Dial numbers, band labels, list rows | Inter |

The condition dial was reconstructed from measurements taken off a 200 dpi render of the PDF, not from intuition:

- 270° arc starting at 135°, scale `0 → 80`
- 43 evenly spaced spokes, `#FF0048`, fading out through the back half of the arc
- Value bar segmented on a 68-step full-circle pitch, sitting at `0.60–0.68 R`
- Printed numbers pulled onto the dial axes (`20` left, `40` top, `60` right) with `0` and `80` dropped low and rotated to the curve — the design does not sit them on the arc, and neither do we
- Needle heel pushed out far enough to clear the percentage at any angle, so the number is never crossed

Artwork (organs, the body figure, the wireframe avatar, the ambient glow plates) is exported at full resolution from the Figma bundle. The glow plates ship with alpha baked from luminance, so they composite as light without any blend-mode work at runtime.

Everything else — pedestal, dial, arc meter, trend chart, horizon curve, badge seals, arrows, carets — is drawn with `CustomPainter`. No icon fonts stand in for design elements.

---

## Architecture

Clean architecture, one folder per feature, dependencies pointing inwards only.

```mermaid
flowchart TD
    subgraph P[presentation]
        W[pages / widgets] --> C[cubit]
    end
    subgraph D[domain]
        U[usecases] --> R[repository interface]
        E[entities]
    end
    subgraph DA[data]
        RI[repository impl] --> DS[local data source]
        MO[models] --> E
    end
    C --> U
    RI -.implements.-> R
    DS --> J[(assets/data/*.json)]
```

- **domain** — plain Dart. Entities, repository contracts, use cases. Knows nothing about Flutter.
- **data** — models that parse the bundled JSON, a local data source over `rootBundle`, repository implementations that map failures.
- **presentation** — cubits hold screen state, widgets stay dumb.
- **core** — theme, palettes, `Result<T>`, failures, shared widgets.
- **app** — DI wiring (`get_it`) and routing with custom page transitions.

Error handling uses a hand-rolled sealed `Result<T>` plus a sealed `Failure` hierarchy, so every call site is forced to handle both branches at compile time — no `dartz`, no exceptions crossing layers.

Per-organ theming runs through `OrganPalette` behind an `InheritedWidget`. Painters and widgets read the palette from context, so swapping organ recolours the whole screen without a single conditional in the layout code.

---

## Motion

| Where | What |
|---|---|
| Section entrance | Staggered fade + slide, fired when the sliver builds — sections animate as they scroll into view |
| Organ stage | Breathing scale on the hero, drifting pedestal, notes floating in from their own edge |
| Pedestal | Slow counter-rotating tick rings and a travelling amber arc |
| Condition dial | Eased sweep of the value bar and needle, plus a slow glow pulse |
| Arc meter | `elasticOut` needle settle |
| Numbers | Counted up via `TweenAnimationBuilder` |
| Navigation | Custom fade-through route transition, `Hero` on the artwork |
| Backdrop | 9-second drift on the ambient glow so the page never sits flat |
| Scroll | Parallax on the hero stage, fading out as it leaves |

---

## Getting started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.44 / Dart 3.12 or newer. No platform channels, no native setup, no network — all data is bundled JSON.

```bash
flutter analyze                       # static analysis
flutter test                          # unit + widget tests
flutter build apk --release           # android release
flutter build ipa                     # ios release
flutter test test/_screenshots.dart   # refresh docs/screenshots
```

---

## Project layout

```
lib/
├── app/                  DI container + router
├── core/
│   ├── constants/        asset paths, motion tokens
│   ├── error/            sealed Failure types
│   ├── result/           Result<T>
│   ├── theme/            colours, text styles, OrganPalette
│   ├── usecase/          UseCase<T, Params> contract
│   └── widgets/          reveal, pulse, counters, top bar, badge seal, backdrop
├── features/
│   ├── phenotype/        domain / data / presentation
│   ├── biomarker/        domain / data / presentation
│   └── splash/
└── main.dart

assets/
├── data/                 seed json (phenotype, biomarker)
├── fonts/                Orbitron, Exo 2, Space Grotesk, Space Mono, Open Sans, Inter
└── images/               organs, icons, glow plates
```

`design/` holds the original Figma file and PDFs. It is gitignored — heavy, and not needed to build.

---

## Testing

```bash
flutter test
```

| Suite | Covers |
|---|---|
| `test/core/result_test.dart` | Both branches of `Result<T>` fold correctly |
| `test/features/phenotype/data/phenotype_repository_impl_test.dart` | Repository maps data source blow-ups to typed failures, and unknown organs to `NotFound` |
| `test/widget_test.dart` | App lands on the body overview with the toggle, the drawer swaps report and drops the toggle, risk rows render after scrolling |

`test/_screenshots.dart` is a dev utility rather than a test — the filename deliberately does not end in `_test.dart`, so `flutter test` skips it. Run it by hand to regenerate the gallery above.

---

## Notes

- Dark theme only. The design has no light variant, so none was invented.
- Bones, stomach and intestine appear in the drawer but are dimmed — the brief only supplies data for four organs, and hiding them would have lost a design detail.
- The seed JSON reproduces the copy from the mock verbatim, typos included (`Apolipoprotine A1`, `Immunoglobulim E2`, `Optial`), so the screens read exactly like the source.
