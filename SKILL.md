---
name: func_ppt_style
description: Use when creating, editing, or styling academic or project talk slides in the FuNCtions Lab style. Builds a Claude slides artifact (which downloads as .pptx or PDF) in Duke blue and orange, with Space Grotesk / Inter / JetBrains Mono type, white cover and closing slides, white cards on an off-white canvas, paper figures reused at full size, click-by-click figure reveals, result tables instead of big-number tiles, hand-drawn SVG illustrations, cited footnotes, and a bottom-left row of partner logos plus the project logo on every slide, with sponsor logos bottom-right on the cover (following the sponsor's own template, e.g. ARO). Triggers on requests to build or restyle a lab, conference, or sponsor-meeting deck, or to make slides look like "the FuNCtions Lab presentation".
---

# FuNCtions Lab Slides

Build talks as a **Claude slides artifact**. The artifact presents in the browser and downloads as .pptx or PDF from its Share menu, so there is no separate PowerPoint build. A native officecli path is kept in §9 for the rare case that needs one.

| File | What it is |
|---|---|
| `assets/artifact/deck.css` | The shared stylesheet. Copy it to `project/deck.css` unchanged |
| `assets/artifact/examples/*.html` | One slide per pattern: cover, two-column, figure reveal, results table, outlook grid, closing |
| `assets/duke_engineering_logo.png`, `assets/functions_lab_logo.png` | Lab logos, for decks with no sponsor template. Upload as artifact assets |
| `scripts/preview_artifact.sh` | Renders slides to PNG with headless Chrome for visual QA |
| `scripts/new_deck.sh` | Optional officecli template for a native .pptx (§9) |

---

## 1. Workflow

1. **Plan first, confirm with the user.** Write the slide list (title, content, visual, minutes per slide) and wait for approval. Fold in the venue, the presenter and date, the audience and what it cares about, and any sponsor or program the talk must align with (read its website and cite it).
2. **Create the artifact** with the Artifact tool: `quickstart` (`intent: "slides"`), then create from the Slides type and follow its instructions for `project/deck.json`, `project/deck.css` and `project/slides/<id>.html`.
3. **Fonts in `deck.json` `faces`:** Space Grotesk (`wght@400..700`), Inter (`wght@400;600;700`) and JetBrains Mono (`wght@400;600`), each as a Google Fonts css2 `href`.
4. **Upload assets** (logos, paper figures re-rendered from PDF at 600 dpi with `pdftocairo -png -r 600`, photos, GIFs, a QR code) and use the returned `/_blob/<id>` URLs.
5. **Write slides** from the examples, three per publish, with full spoken speaker notes in `<aside>`.
6. **Preview** every slide (§8), fix overflow, wraps and empty bands, then publish.
7. **Before editing a published deck, read it again**: the user may have edited it in the page. Merge onto what you read; keep their edits.

---

## 2. Palette

| Role | Hex | Use |
|---|---|---|
| Duke blue | `#012169` | Titles (including the cover title), headings, labels, table headers, diagram objects |
| Orange | `#E99824` | Eyebrow labels, click highlights, arrows and signals in diagrams, numbered step badges |
| Ink | `#14202B` | Body text |
| Muted | `#5B6672` | Detail lines, captions, footnotes, footer |
| Canvas | `#F7F8FA` | Content slide background |
| White | `#FFFFFF` | Cover and closing slide backgrounds, cards, figure frames |
| Line | `#DDE3EC` | Card borders, rules |
| Blue tint | `#E9EEF6` | Table header rows, the one tinted panel on a slide |
| Orange tint | `#FDF3E4` | Highlighted table rows (e.g. "our system") |

**Rules:**
- **No Duke-blue backgrounds anywhere**: not behind text blocks, and not on the cover or closing slide. Those two are plain white (`background:#FFFFFF`) with no photo or pattern behind the text.
- **No stripes or accent bars**: no top strips, title underlines, side bars, or coloured card edges. Separate with whitespace, white cards and thin `#DDE3EC` borders.
- **No enlarged coloured numbers in bordered boxes** (no "big number" stat tiles). Put results in tables or in a sentence; bold a value inline if it must stand out.
- **Never use the "·" character** anywhere on a slide, including the footer.
- No emoji, gradients, or heavy shadows; one soft card shadow is defined in `deck.css`.

---

## 3. Typography (px on the 1920 × 1080 slide)

| Element | Size | Face, weight | Color |
|---|---|---|---|
| Cover title | 150 | Space Grotesk 600, letter-spacing −4 px | Duke blue |
| Cover tagline | 44 | Inter | `#3A4A66` |
| Cover authors / affiliation and date | 32 / 26 | Inter 600 / Inter | Ink / muted |
| Eyebrow (section label above the title) | 24 | Inter 600, caps, letter-spacing 3 px | Orange |
| Slide title (`h2`) | 56 | Space Grotesk 600 | Duke blue |
| Card or step heading (`h3`, `.k`) | 28–32 | Space Grotesk 600 | Duke blue |
| Label (`.label`) | 24 | Inter 700, caps | Duke blue |
| Body (`.tx`) | 28 | Inter | Ink |
| Detail, caption, table text (`.mu`, `table.data`) | 24 | Inter | Muted / ink |
| Code, commands, repo names (`.mono`) | 24–26 | JetBrains Mono | inherit |
| Footnote (`.note`), footer | 24 | Inter | Muted |

Nothing the audience reads is below 24 px. If text only fits smaller, cut words or split the slide. Every item gets a headline plus one concrete detail (a number, a name, a mechanism).

---

## 4. Slide frame

- Content slides: `section` padding `96px 112px 150px`, a column flex with `gap:32px`, starting with `<div class="head"><p class="eyebrow">…</p><h2>…</h2></div>` so the title sits at the same height on every slide.
- Lay out the body in **flow** (flex rows and columns, `flex:1`). Pin only the footer, footnotes, and figure overlays.
- **Footer band** (`.foot`, pinned at `left:21px; top:1023px`, 43 px tall): copy the bottom-left logo row from the sponsor's or program's own slide template when there is one (for ARO decks: Duke, Northeastern, Yale and Raytheon from the master slide, cropped as the template crops them), then the project logo (e.g. ICE-CEM), a spacer, the venue name, and the page number (`<p class="pg"></p>`, filled by a CSS counter). Without a template, use the Duke Engineering and FuNCtions Lab logos. Every slide, including the cover and closing, carries the row and the project logo.
- **Sponsor logos on the cover**: the sponsor template's title-slide logos (for ARO: DEVCOM and the Army Research Office seal) go bottom-right in `.sponsor` at `left:1578px; top:987px`, 86 px tall.
- **Footnotes** for citations: `<p class="note">` pinned at `left:112px; top:932px`, with a superscript marker (¹) in the text or title. Cite every named external system or paper (software stacks, prior work, a colleague's paper) this way. Put two citations on two lines (`<br>`) starting at `top:900px` so they clear the footer.
- Cover and closing slides have a plain white background (`style="background:#FFFFFF"`) and the logo row without venue text or page number.

---

## 5. Slide patterns (see `assets/artifact/examples/`)

| Pattern | Use it for | Notes |
|---|---|---|
| `cover.html` | Title slide | Venue as orange eyebrow, title, tagline, authors with "(PI)", affiliation, date |
| `two-column.html` | Motivation, background, comparisons | A card of needs on the left, a comparison table on the right (our rows in orange tint), one sentence reading the table, citation footnote |
| `figure-reveal.html` | System architecture from the paper | Full figure on the left; one click per component lights an orange box on the figure and a numbered entry on the right; earlier ones dim |
| `results-table.html` | Evaluation | Setup row with photos, pipeline of white cards joined by `→`, results in a plain table with units in the caption |
| `outlook-grid.html` | Future work, program alignment | 2 × 2 cards, each a hand-drawn SVG illustration beside label, next step and "Builds on"; cite the program website |
| `closing.html` | Q & A | White background, "Questions?" in Duke blue, bordered QR code to the repository, an off-white card listing what is supported or released |

Other rules that made decks work:
- **Reuse the paper's figures and plots** at full size in a white `.fig` frame with a one-line caption below. Do not crop the figure to make room for callouts; reveal parts with click highlights instead.
- **Redraw setup diagrams natively** when the paper figure is too dense to read on a slide: rows of white cards with device photos, joined by small SVG arrows, grouped under labels.
- **Tables:** `table.data`, header row `#E9EEF6`, group rows `#F1F4F9`, our rows `#FDF3E4`, numeric columns right-aligned with `font-variant-numeric:tabular-nums`, units stated once in the header or caption. Size each column so numbers never wrap.
- **Demos:** GIFs and screen recordings go large (the main one around 1000 px wide), each with a caption that says what is shown and on which hardware.
- **Illustrations:** inline SVG of simple shapes only, no text inside (labels are HTML text), Duke blue objects, orange signals, `#C5D1E6` and `#5B6672` secondary lines, plus an `aria-label`.

---

## 6. Click-by-click reveals

`deck.css` defines `.fragment` (hidden until its click), `.hl` (an orange highlight box pinned over a figure, with a `.tag` number) and `.step` (a numbered list entry). Give a highlight box and its list entry the same `data-fragment-index`. Earlier steps fade to 45–50 % opacity and the current one stays full.

To place a box over a component of a figure drawn at `(FX, FY)` with width `FW`, use `s = FW / figure_width_px` and set `left = FX + x × s`, `top = FY + y × s`, `width = w × s`, `height = h × s` for the component's box `(x, y, w, h)` in the figure's own pixels, padded by about 6 px. Narrate in the same order in the speaker notes. Reveals play in Present mode; PDF and PPTX exports show the final state.

---

## 7. Talk arc (any length)

Cover → background (what the audience must know) → the system at a glance (figure reveal) → motivation or gap, aligned with the audience's program → the core challenge with a worked example → demo → evaluation slides (one per result) → outlook (what comes next, cited) → Q & A. Plan about 2 minutes per slide; drop or merge evaluation slides first when time is short.

---

## 8. Preview and QA

Render every slide before handing over:

```bash
scripts/preview_artifact.sh <scratch>/deck/project <blob-map.txt> <out-dir> cover background architecture …
```

`blob-map.txt` maps each `/_blob/<id>` to a local file (`<id> <path>` per line) so images render offline. The script shows all fragments, uses the deck fonts, and writes one PNG per slide plus 2 × 2 contact sheets. Check for text overflow, wrapped numbers in tables, highlight boxes off their component, empty bands, and any "·".

---

## 9. Optional: native .pptx with officecli

Only when the user needs a .pptx built from scratch rather than the artifact's export. `scripts/new_deck.sh out.pptx N` creates a cover plus N content slides with the two logos and slide numbers (960 × 540 pt). Apply the same palette and rules: Duke blue text and outlines only, white cards with `DDE3EC` borders, `E9EEF6` header rows, orange only for highlights; titles 28 pt, body 14 pt, details 12 pt (half the px sizes above). Verify with `officecli validate`, `officecli view <deck> issues` and `officecli view <deck> screenshot`.

---

## Checklist

- [ ] Plan confirmed with the user before building
- [ ] Duke blue + orange; no Duke-blue backgrounds or fills anywhere (cover and closing are plain white); no stripes or accent bars
- [ ] No enlarged coloured numbers in bordered boxes; results in tables or sentences
- [ ] No "·" anywhere
- [ ] Eyebrow + title at the same height on every content slide; the template's logo row plus the project logo on every slide; sponsor logos bottom-right on the cover
- [ ] Paper figures reused at full size; complex ones revealed click by click
- [ ] Every citation has a footnote; sponsor or program goals cite their website
- [ ] Nothing below 24 px; no wrapped numbers in tables
- [ ] Speaker notes on every slide; every slide previewed
