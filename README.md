<div align="center">

# Health Data Hub

### Medical &amp; Fitness — a dark, animated phenotype dashboard built in Flutter

Reads a person's health organ by organ, drills into individual biomarkers,<br>
and explains what every number on screen actually means.

<p>
  <img alt="Flutter"      src="https://img.shields.io/badge/Flutter-3.44-02569B?style=for-the-badge&logo=flutter&logoColor=white">
  <img alt="Dart"         src="https://img.shields.io/badge/Dart-3.12-0175C2?style=for-the-badge&logo=dart&logoColor=white">
  <img alt="Architecture" src="https://img.shields.io/badge/Clean_Architecture-6F42C1?style=for-the-badge">
  <img alt="State"        src="https://img.shields.io/badge/Bloc_%2F_Cubit-13B9FD?style=for-the-badge">
  <img alt="Tests"        src="https://img.shields.io/badge/Tests-8_passing-2EA043?style=for-the-badge">
</p>

<img src="docs/hero.png" width="100%" alt="Health Data Hub screens">

<a href="release/health-data-hub-v1.0.0.apk"><b>&#8681; Download the APK</b></a> &nbsp;·&nbsp;
<a href="#screens">Screens</a> &nbsp;·&nbsp;
<a href="#pixel-for-pixel">Design fidelity</a> &nbsp;·&nbsp;
<a href="#architecture">Architecture</a> &nbsp;·&nbsp;
<a href="#getting-started">Run it</a>

</div>

---

<table>
<tr>
<td width="46%" valign="top">

<img src="docs/scroll.gif" width="100%" alt="Scrolling the heart report">

</td>
<td valign="top">

### It moves

Nothing on this screen is a static picture.

- Sections **fade and rise into place** as they scroll into view — the animation is wired to the sliver building, so it fires exactly when a block reaches the viewport
- The organ **breathes** on its pedestal while the pedestal's tick rings counter-rotate
- The dial **sweeps** to its value with a slow glow pulse underneath
- The hero **parallaxes** and dissolves as you scroll past it
- Numbers **count up**; routes **fade through**; the artwork rides a `Hero` between screens

Every dial, pedestal, chart, arc, seal, arrow and caret is a `CustomPainter`.
No icon font stands in for a design element.

<sub><b>12</b> hand-written painters &nbsp;·&nbsp; <b>76</b> Dart files &nbsp;·&nbsp; <b>~6.2k</b> lines &nbsp;·&nbsp; <b>0</b> analyzer warnings</sub>

</td>
</tr>
</table>

---

## Pixel for pixel

The brief said *treat the shared design as final*. So rather than eyeballing it, the `.fig` file was
unpacked — it's a ZIP wrapping a **zstd-compressed kiwi payload** — and the real type stack was read
straight out of the design source:

<div align="center">
<img src="docs/compare/heart.jpg" width="49%" alt="Heart report: design vs build">
<img src="docs/compare/biomarker.jpg" width="49%" alt="Biomarker detail: design vs build">
</div>

<div align="center">
<img src="docs/compare/body.jpg" width="49%" alt="Body overview: design vs build">
</div>

<table>
<tr><th align="left">Element</th><th align="left">Family</th><th align="left">Weight</th></tr>
<tr><td>Section headings, toggle, big scores</td><td><b>Orbitron</b></td><td>400 · 600 · 700</td></tr>
<tr><td>App bar title, paragraphs, <code>Weakness :</code></td><td><b>Exo 2</b></td><td>300 → 700</td></tr>
<tr><td>Callout bubbles pinned on the organ</td><td><b>Space Grotesk</b></td><td>400 · 700</td></tr>
<tr><td><code>View in Details</code>, marker chips</td><td><b>Space Mono</b></td><td>700</td></tr>
<tr><td>Risk rows, ABOUT paragraphs</td><td><b>Open Sans</b></td><td>400 · 700</td></tr>
<tr><td>Dial numbers, band labels, list rows</td><td><b>Inter</b></td><td>400 · 500 · 700</td></tr>
</table>

The condition dial was then reconstructed from measurements taken off a 200&nbsp;dpi render of the
PDF — not from intuition:

- **270° arc** starting at 135°, scale `0 → 80`
- **43 evenly spaced spokes** in `#FF0048`, fading out through the back half of the arc
- **Value bar** segmented on a 68-step full-circle pitch, sitting at `0.60 – 0.68 R`
- **Printed numbers pulled onto the dial axes** — `20` left, `40` top, `60` right — with `0` and `80`
  dropped low and rotated to the curve. The design does not sit them on the arc, so neither do we
- **Needle heel pushed out** far enough to clear the percentage at any angle, so the number is never
  crossed at any value

Artwork — organs, the body figure, the wireframe avatar, the ambient glow plates — is exported at
full resolution from the Figma bundle. The glow plates ship with **alpha baked from luminance**, so
they composite as light without any blend-mode work at runtime.

---

## Screens

<div align="center">

| | | | |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/02-body-overview.png" width="170"><br><sub><b>Home</b><br>Health Conditions Overview</sub> | <img src="docs/screenshots/05-heart-overview.png" width="170"><br><sub><b>Organ report</b><br>Heart</sub> | <img src="docs/screenshots/09-lungs-overview.png" width="170"><br><sub><b>Palette swap</b><br>Lungs</sub> | <img src="docs/screenshots/11-biomarker-detail.png" width="170"><br><sub><b>Biomarker</b><br>Mentzer</sub> |

</div>

<details>
<summary><b>Home — Health Conditions Overview</b> &nbsp;<sub>3 shots</sub></summary>
<br>

| Overview | Trend chart | Immunity |
|:-:|:-:|:-:|
| <img src="docs/screenshots/02-body-overview.png" width="250"> | <img src="docs/screenshots/03-body-chart.png" width="250"> | <img src="docs/screenshots/04-body-immunity.png" width="250"> |

The only screen carrying the Genotype / Phenotype toggle — exactly as the design has it. Callouts
anchor themselves beside their own marker dot rather than to the screen edge, so they stay tied to
the anatomy at any width.

</details>

<details>
<summary><b>Organ report — heart</b> &nbsp;<sub>4 shots</sub></summary>
<br>

| Overview | Condition dial | Recommendation | Risk assessment |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/05-heart-overview.png" width="195"> | <img src="docs/screenshots/06-heart-dial.png" width="195"> | <img src="docs/screenshots/07-heart-recommendation.png" width="195"> | <img src="docs/screenshots/08-heart-risks.png" width="195"> |

</details>

<details>
<summary><b>Organ report — lungs</b> &nbsp;<sub>palette swap, identical widget tree</sub></summary>
<br>

<img src="docs/screenshots/09-lungs-overview.png" width="250">

Same layout, different `OrganPalette`. Backdrop, glow, dial, cards, chips and risk rows all follow
one colour object — nothing about the layout is duplicated per organ.

</details>

<details>
<summary><b>Metrics drawer</b></summary>
<br>

<img src="docs/screenshots/10-organ-drawer.png" width="250">

Opened from the wireframe figure in the app bar.

</details>

<details>
<summary><b>Biomarker detail</b> &nbsp;<sub>2 shots</sub></summary>
<br>

| Reading &amp; ranges | Impacts &amp; explainer |
|:-:|:-:|
| <img src="docs/screenshots/11-biomarker-detail.png" width="250"> | <img src="docs/screenshots/12-biomarker-about.png" width="250"> |

</details>

<details>
<summary><b>Splash</b></summary>
<br>

<img src="docs/screenshots/01-splash.png" width="250">

The figure is handed to the home screen through a `Hero`, so the app opens on the artwork it just
showed you.

</details>

---

## How you move through it

```mermaid
flowchart LR
    S([Splash]) --> B[Health Conditions Overview<br/><i>home</i>]
    B -->|figure icon| D[/Organ Metrics drawer/]
    D -->|pick an organ| O[Organ report<br/>heart · lungs · kidneys · brain]
    O -->|risk row or callout| M[Biomarker detail]
    O -->|back or figure icon| B
    M -->|back| O

    style B fill:#0d3a1b,stroke:#2be86b,color:#fff
    style O fill:#52170f,stroke:#e8402f,color:#fff
    style M fill:#4a2e0c,stroke:#e9a23b,color:#fff
```

| Screen | What's on it |
|---|---|
| **Health Conditions Overview** | Wireframe figure on a holographic pedestal, condition callouts pinned to it, hormone trend chart, explainer card, immunity dial, strength / weakness chips |
| **Organ report** | Hero organ, condition dial, recommendation card, weakness chips, chronic-risk rows — repainted end to end in that organ's colour |
| **Biomarker detail** | Six-band arc meter, the reading with its status, full range legend, the parameters that influence it, plain-English explainer |
| **Metrics drawer** | Right-hand sheet to switch organ · Organ Metrics / Blood Metrics / Hormone |

---

## Architecture

Clean architecture, one folder per feature, dependencies pointing inwards only.

```mermaid
flowchart TD
    subgraph P [presentation]
        direction TB
        W[pages · widgets] --> C[cubit]
    end
    subgraph D [domain]
        direction TB
        U[usecases] --> R[repository interface]
        E[entities]
    end
    subgraph DA [data]
        direction TB
        RI[repository impl] --> DS[local data source]
        MO[models] --> E
    end
    C --> U
    RI -. implements .-> R
    DS --> J[(assets/data/*.json)]
```

| Layer | Holds | Knows about Flutter? |
|---|---|:-:|
| `domain` | Entities, repository contracts, use cases | no |
| `data` | JSON models, `rootBundle` data source, repository impls, failure mapping | no |
| `presentation` | Cubits for screen state, dumb widgets, painters | yes |
| `core` | Theme, `OrganPalette`, `Result<T>`, failures, shared widgets | yes |
| `app` | `get_it` wiring, routing, custom page transitions | yes |

**Errors** run through a hand-rolled sealed `Result<T>` plus a sealed `Failure` hierarchy, so every
call site is forced to handle both branches at compile time. No `dartz`, no exceptions crossing
layers.

**Theming** runs through `OrganPalette` behind an `InheritedWidget`. Painters and widgets read the
palette from context, so switching organ recolours the entire screen without a single conditional
in the layout code.

---

## Motion

| Where | What |
|---|---|
| Section entrance | Staggered fade + slide, fired when the sliver builds — blocks animate exactly as they reach the viewport |
| Organ stage | Breathing scale on the hero, drifting pedestal, notes floating in from their own edge |
| Pedestal | Slow counter-rotating tick rings and a travelling amber arc |
| Condition dial | Eased sweep of the value bar and needle, plus a slow glow pulse |
| Arc meter | `elasticOut` needle settle |
| Numbers | Counted up through `TweenAnimationBuilder` |
| Navigation | Custom fade-through route transition, `Hero` on the artwork |
| Backdrop | 9-second drift on the ambient glow so the page never sits flat |
| Scroll | Parallax on the hero stage, fading out as it leaves |

---

## Getting started

```bash
flutter pub get
flutter run
```

Flutter **3.44** / Dart **3.12** or newer. No platform channels, no native setup, no network — all
data is bundled JSON.

```bash
flutter analyze                       # static analysis
flutter test                          # unit + widget tests
flutter build apk --release           # android release
flutter build ipa                     # ios release
flutter test test/_screenshots.dart   # regenerate docs/screenshots + the gif frames
```

### Download

| Build | Size | File |
|---|---|---|
| Android release · universal | ~37 MB | [`release/health-data-hub-v1.0.0.apk`](release/health-data-hub-v1.0.0.apk) |

Split-per-ABI builds land around 20 MB if you need a smaller artefact:
`flutter build apk --release --split-per-abi`.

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
│   └── widgets/          reveal · pulse · counters · top bar · badge seal · backdrop
├── features/
│   ├── phenotype/        domain / data / presentation
│   ├── biomarker/        domain / data / presentation
│   └── splash/
└── main.dart

assets/
├── data/                 seed json (phenotype, biomarker)
├── fonts/                Orbitron · Exo 2 · Space Grotesk · Space Mono · Open Sans · Inter
└── images/               organs · icons · glow plates

docs/                     screenshots, comparison sheets, scroll gif
release/                  signed-for-debug release apk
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
| `test/features/phenotype/data/phenotype_repository_impl_test.dart` | Repository maps data-source blow-ups to typed failures, and unknown organs to `NotFound` |
| `test/widget_test.dart` | App lands on the body overview with the toggle; the drawer swaps report and drops the toggle; risk rows render after scrolling |

`test/_screenshots.dart` is a dev utility rather than a test — the filename deliberately does not end
in `_test.dart`, so `flutter test` skips it. Run it by hand to regenerate the gallery above.

---

## Notes

- **Dark theme only.** The design has no light variant, so none was invented.
- **Bones, stomach and intestine** appear in the drawer but are dimmed. The brief only supplies data
  for four organs, and hiding the rest would have lost a design detail.
- **The seed JSON reproduces the copy from the mock verbatim, typos included** — `Apolipoprotine A1`,
  `Immunoglobulim E2`, `Optial` — so the screens read exactly like the source.
