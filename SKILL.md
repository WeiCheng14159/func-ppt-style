---
name: func_ppt_style
description: Use when creating, editing, or styling academic conference slides in the FuNCtions Lab style, as a Claude slides artifact (default, exports to .pptx) or with the officecli CLI. Recreates the lab template (Duke Engineering + FuNCtions Lab logos, navy titles) from bundled assets and adds the lab's navy + orange palette, type scale, layout grid, card system, and a talk arc that scales to any length. Asks the user to choose the output (Claude artifact, PPTX, Google Slides, Keynote, or other) before building. Triggers on requests to build or restyle a lab/conference .pptx deck, or to make slides look "like SPEAR-BF" or "the FuNCtions Lab presentation".
---

# FuNCtions Lab Slides

Build conference decks as a **Claude slides artifact** (default: the artifact downloads as .pptx or PDF, so a separate PowerPoint build is rarely needed), or with `officecli` when a native .pptx built from scratch is required. The lab template (`FunctionsLab_Slides_Template.pptx`) is not shipped; this skill recreates it from its assets:

| File | What it is |
|---|---|
| `assets/duke_engineering_logo.png` | Duke Engineering logo (1331 × 751 px) |
| `assets/functions_lab_logo.png` | FuNCtions Lab logo (720 × 461 px) |
| `scripts/new_deck.sh` | Builds a blank deck matching the template: cover + N content slides, logos, slide numbers |

Everything else (cards, footer, figures) you add per slide with the recipes below.

Run `officecli help pptx <element>` whenever a property name is in doubt.

---

## 0. Ask for the output format first

Before building anything, ask the user (with `AskUserQuestion` when available) which format they want, unless they already said:

| Option | How to build it |
|---|---|
| 1. Claude artifact | **Default.** Create a slides artifact (Artifact tool, `quickstart` with `intent: "slides"`) and follow §5A. It exports to .pptx and PDF from its Share menu. |
| 2. PowerPoint (.pptx) | Only when a natively built .pptx is required. Follow the officecli workflow in §5. |
| 3. Google Slides | Build the .pptx with §5, then upload it to Google Drive and convert it to Slides (Drive connector, or the user does *File → Import slides*). Check the screenshot afterwards: Google may replace Helvetica Neue with Arial. |
| 4. Keynote | Build the .pptx with §5, then `open -a Keynote talk.pptx` and save as `.key`. Tell the user to check animations, which Keynote may convert differently. |
| 5. Others | Ask which tool (e.g. Figma, Beamer, HTML). Use §2–§4 and §6–§7 as a tool-agnostic spec, and build with that tool's own skill or workflow. |

`AskUserQuestion` takes at most 4 options and adds "Other" automatically, so offer options 1–4 and let "Other" cover option 5.

---

## 1. Template geometry

| Item | Value |
|---|---|
| Slide size | 960 × 540 pt (16:9, 13.33 × 7.5 in). **All coordinates below are in pt.** |
| Background | White |
| Font | Helvetica Neue |
| Cover title | x 12, y 70.5, 936 × 188, 56 pt bold navy, centered |
| Cover subtitle | x 12, y 291.8, 936 × 153.6, 24 pt, centered |
| Content title | x 40, y 18, 880 × 50, 32 pt bold navy, left-aligned |
| Duke logo | x 16.9, y 489.4, 76.6 × 43.2 |
| FuNCtions Lab logo | x 110.2, y 489.4, 67.6 × 43.2 |
| Slide number | x 905.3, y 508, 42.7 × 28.75, 16 pt black, right-aligned |

**Keep the logo zone (x < 185, y > 480) clear.**

In a deck from `new_deck.sh`: `shape[1]` is the title on every slide; the cover subtitle is `shape[@name=Subtitle]`; logos are `picture[@name=DukeLogo]` / `picture[@name=LabLogo]`; the number is `shape[@name=SlideNumber]`.

---

## 2. Colors

| Role | Hex | Use |
|---|---|---|
| Navy (primary) | `001F6D` | Text only: titles, headers, headlines, key numbers; thin outlines (matches the template title color). **Never a fill behind text.** |
| Orange (accent) | `E99824` | Text accents only: ✗ markers, `→` takeaways, a highlighted key number. **≤ 5 % of the slide.** |
| Blue steps | `0D3B8C`, `1A56B8`, `2E7AD4` | Chart series and diagram strokes; never as a text-block fill |
| Venue blue | `00539B` | Venue line on the cover |
| Light panel | `F4F8FC` | Light card fill |
| Chip / emphasis | `E6EEF7` | Pills, chips, emphasis panels, numbered-card headers |
| Border | `D7E4F3` | Card outlines |
| Body text | `222233` | Body copy, figure captions |
| Muted gray | `5A6A7A` | Italic sub-lines, footer |
| White | `FFFFFF` | Slide background, card bodies |

---

## 3. Type scale (pt on the 960 × 540 slide; px = pt × 2 in a 1920 × 1080 artifact)

Keep the type small and the hierarchy clear: one large title, then a tight scale. Text that only fits by shrinking means there is too much text; cut words or split the slide. Big text everywhere crowds the slide and looks amateur.

| Element | pt | px (artifact) | Style | Color |
|---|---|---|---|---|
| Cover title | 56 | 112 | Bold, letter-spacing −2 px | Navy |
| Cover tagline | 22 | 44 | Regular | Navy |
| Cover authors / affiliation | 16 / 13 | 32 / 26 | Regular | `222233` / `5A6A7A` |
| Cover venue | 17 | 34 | Bold | `00539B` |
| Slide title | 32 | 64 | Bold | Navy |
| Panel / card header | 18 | 36 | Bold | Navy |
| Eyebrow label (panel kicker) | 12 | 24 | Bold, ALL CAPS, letter-spacing 3 px | `1A56B8` |
| Item headline | 14 | 28 | Bold | Navy |
| Body text | 14 | 28 | Regular | `222233` |
| Detail line / caption / table text | 12 | 24 | Regular | `5A6A7A` (captions) or `222233` (tables) |
| Key number (stat tile) | 44 | 88 | Bold, line-height 1 | Navy |
| Chip / pill | 12 | 24 | Bold | Navy |
| Footer | 12 | 24 | Regular | `5A6A7A` |

**Rules:**
- **Floor:** nothing the audience reads is below 12 pt (24 px). Plot axes and badge numbers may use 11 pt.
- **The workhorse is a 14 pt bold item headline + a 12 pt detail line**: one concept, one concrete detail (a number, a name, a mechanism). Prefer a specific detail ("4 MiB buffer, timed bursts, reports free space to the host") over a vague one ("flow control").
- Bold only for titles, headers, item headlines, and key numbers.
- Four or five sizes per deck; reuse them everywhere.

---

## 4. Slide anatomy

```
y≈10    Slide title — shape[1], left-aligned
y=76    ┌──────────── content area: x 40–920, y 76–476 ────────────┐
y=476   └──────────────────────────────────────────────────────────┘
y=489   [Duke][FuNCtions]            footer (12 pt, right-aligned)   #
```

- **No color stripes or accent bars** — no top strips, title underlines, side bars, or strips on cards. They read as AI-generated. Separate regions with whitespace, card fills, and thin borders instead.
- Margins 40 pt left/right; gutters between columns 15–20 pt.
- Two equal columns: x=40 w=430 and x=490 w=430. Three: w=280 at x=40/340/640. Four: w=207 at x=40/264/488/712.

### Container types

1. **Light panel** – `roundRect`, fill `F4F8FC`, border `D7E4F3`, header 18 pt navy. Content groups, definitions.
2. **Emphasis panel** – `roundRect`, fill `E6EEF7`, no border, navy text; use orange only for a ✗ / → marker or one key number. Research gap, key numbers, future directions, "frontend agnostic", takeaways.
3. **Numbered card** – white body with `D7E4F3` border; a 44 pt header band filled `E6EEF7` holding a white `ellipse` with a navy `01`–`04` and the 22 pt navy header. Used in 3–4-up highlight rows.

**No navy (Duke blue) fills behind text.** Dark-filled text blocks look heavy and clash with the white template. Separate and emphasize with the light tints (`F4F8FC`, `E6EEF7`), thin `D7E4F3` borders, and navy *text*.

Use `adj=adj:val 4000` on `roundRect`: the default radius is too round.

### Aligning bullets across cards

When 3–4 cards sit side by side, give every bullet pair the same height so rows line up: keep headlines to one line and use the same `spaceBefore` on every headline. If a headline must wrap, place each bullet pair as its own text box on a shared grid of slots at **y = 150, 210, 270, 330, 390** (60 pt pitch), and push the sub-line down for the wrapped line.

---

## 5A. Claude artifact build (default)

Create the deck from the Slides artifact type and write one `project/slides/<id>.html` per slide plus a shared `project/deck.css`. Read the type's `craft.md`, `layout.md` and `styles.md` once per deck; the rules below are this lab's application of them.

**Chrome (px, from the template ×2):**
- Title: `position:absolute; left:80px; top:36px; width:1760px; height:100px; display:flex; align-items:center`, `<h2>` 64 px bold navy.
- Logos bottom-left: Duke Engineering at (34, 979) 153 × 86, FuNCtions Lab at (220, 979) 135 × 86; a project or sponsor logo (e.g. ICE-CEM) may follow at (376, 985) 74 × 74. Upload the PNGs from `assets/` as artifact assets.
- Footer text right-aligned at y 1016, 24 px gray; slide number at (1811, 1016), 28 px. Never use "·" in the footer or anywhere on a slide.
- Content frame: `position:absolute; left:80px; top:168px; width:1760px; height:772px; display:flex; flex-direction:column; gap:32px`. Lay content out in **flow** inside it (flex rows and columns, `flex:1` panels, `justify-content:space-between`), not pinned boxes, so the title never moves between slides and nothing overlaps.

**Containers (no navy fills, no stripes):**
- Card: `background:#FFFFFF; border:1px solid #D7E4F3; border-radius:16px; box-shadow:0 4px 24px rgba(0,31,109,.06)`.
- Light panel: `background:#F4F8FC; border:1px solid #D7E4F3; border-radius:16px`.
- Emphasis panel / stat tile: `background:#E6EEF7; border-radius:16px`, navy text.
- Numbered card: white card with a `#E6EEF7` header band holding `01`–`03` (eyebrow style) and an 18 pt header.
- Chips: 24 px bold navy, white or `#E6EEF7`, fully rounded.

**Per-slide patterns that read as professional:**
- Results: a real `<table>` (24 px, `#E6EEF7` header row, `#F4F8FC` group rows) beats prose; add a photo and two stat tiles beside it.
- Numbers: stat tiles with an 88 px key number and a 24 px caption.
- Pipelines: a row of white cards (28 px headline + 24 px detail) joined by `→` in `1A56B8`.
- Two-sided comparisons: light panel (needs) vs emphasis panel (gap), four items each, orange `✗` only as a text marker.
- Architecture figures: keep the figure as one image, place 6–8 callout cards around it (28 px headline + 24 px detail), and point each to its component with a curved SVG path (white 10 px halo under a 4 px stroke whose gradient runs from `1A56B8` at 35 % opacity to orange), a small orange arrowhead polygon, and a 15 px ring on the target. Write labels as HTML text, never inside the SVG.
- Charts: draw bars in one SVG (no text inside), with tick and axis labels as positioned `<p>` elements at 24 px.
- Aim for one idea per slide but several concrete details: every panel item gets a headline and a specific detail line.
- Put the full script in `<aside>` speaker notes.

**Check before handing over:** render each slide (headless Chrome or the type's `viewer.md` preview), look for wraps, overflow and empty bands, and scan every file for "·".

---

## 5. officecli build (native .pptx, optional)

### Step 1 – Create the deck

```bash
SKILL_DIR=<this skill's folder>
DECK=talk.pptx
"$SKILL_DIR/scripts/new_deck.sh" "$DECK" 9    # cover + 9 content slides
```

Need another slide later? Clone a blank content slide, then fix its number:

```bash
officecli add "$DECK" / --from '/slide[2]'
officecli set "$DECK" '/slide[11]/shape[@name=SlideNumber]' --prop text=11
```

Slide numbers are plain text, so renumber after inserting, deleting, or reordering slides.

### Step 2 – Fill the cover

```bash
officecli set "$DECK" '/slide[1]/shape[1]' --prop text="SPEAR-BF" --prop size=56
officecli set "$DECK" '/slide[1]/shape[@name=Subtitle]' --prop text="One-line tagline\nAuthor A, Author B, Author C\nIEEE DySPAN 2026"
```

Then style the subtitle lines per §3 with `set '/slide[1]/shape[@name=Subtitle]/paragraph[N]'`. Optional hero photo of the real setup, faded behind the text:

```bash
officecli add "$DECK" '/slide[1]' --type picture --prop name=Hero --prop src=/abs/path/setup.jpg \
  --prop x=0 --prop y=0 --prop width=960pt --prop height=480pt --prop opacity=0.15
officecli move "$DECK" '/slide[1]/picture[@name=Hero]' --index 0    # send to back
```

### Step 3 – Title and footer on every content slide (batch)

Name every shape you add and address it with `shape[@name=…]` afterwards.

```json
[
 {"command":"set","path":"/slide[2]/shape[1]","props":{"text":"Motivation & Gap"}},
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Footer","x":"190pt","y":"508pt","width":"700pt","height":"22pt","fill":"none","line":"none","text":"SPEAR-BF, IEEE DySPAN 2026","font":"Helvetica Neue","size":"11","color":"5A6A7A","align":"right","valign":"bottom"}}
]
```

Run with `officecli batch "$DECK" --input chrome.json`. A batch is atomic: one failure rolls back the whole batch.

### Step 4 – Add content (batch)

```json
[
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Opportunity","geometry":"roundRect","adj":"adj:val 4000","x":"40pt","y":"80pt","width":"430pt","height":"390pt","fill":"F4F8FC","line":"D7E4F3","valign":"top","margin":"14pt","text":"Opportunity","font":"Helvetica Neue","size":"18","bold":"true","color":"001F6D","align":"left"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Opportunity]","type":"paragraph","props":{"text":"Bold headline","size":"14","bold":"true","color":"001F6D","spaceBefore":"12pt"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Opportunity]","type":"paragraph","props":{"text":"One concrete detail that explains it","size":"12","color":"5A6A7A"}},

 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Gap","x":"490pt","y":"80pt","width":"430pt","height":"390pt","fill":"E6EEF7","line":"none","geometry":"roundRect","adj":"adj:val 4000","valign":"top","margin":"14pt","text":"Research Gap","font":"Helvetica Neue","size":"18","bold":"true","color":"001F6D","align":"left"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Gap]","type":"paragraph","props":{"text":"✗ Fixed frontends","size":"14","bold":"true","color":"001F6D","spaceBefore":"12pt"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Gap]","type":"paragraph","props":{"text":"Antennas cannot be swapped","size":"12","color":"5A6A7A"}},

 {"command":"add","parent":"/slide[2]","type":"picture","props":{"src":"/abs/path/setup.png","x":"60pt","y":"250pt","width":"300pt","height":"169pt","alt":"Lab setup"}},
 {"command":"add","parent":"/slide[2]","type":"notes","props":{"text":"Speaker notes"}}
]
```

Other useful elements: `table`, `chart`, `connector` (for block diagrams), `animation`:

```bash
officecli add "$DECK" '/slide[3]/shape[@name=Card1]' --type animation --prop effect=fade --prop trigger=onClick
```

### Step 5 – Verify

```bash
officecli close "$DECK"                 # flush to disk
officecli validate "$DECK"
officecli view "$DECK" issues
officecli view "$DECK" screenshot -o preview.png --grid 3   # then look at the image
```

Check the screenshot for overlaps, text overflow, and anything intruding on the logo area.

---

## 6. Figures and diagrams

- **Block diagrams:** draw them with native shapes and connectors, never as one image, so they stay editable and sharp. Show hierarchy by light fills, darkest at the base: base layer (e.g. hardware) `D7E4F3`, middle layers `E6EEF7`, top layer (applications) `F4F8FC`, all with navy text. Group columns in a rounded outline. For vertical edge labels use `textDirection=vertical90`.
- **Photos / schematics:** give one or two figures about 50–60 % of the slide, keep the native aspect ratio (set width and height from the image's ratio), and put a "Key Numbers" emphasis panel beside them.
- **Captions:** one line under the figure, 12 pt (24 px) `5A6A7A`. No "Fig. N." prefix.
- **Data plots:** make them with the `func_fig_style` skill (PNG ≥ 300 DPI). A 2 × 2 grid (two configs × two metrics) gets 12 pt navy bold row/column labels and a "Key Numbers" emphasis panel on the right that quotes the headline numbers verbatim (e.g. "16-QAM ✓ 10.79 % EVM @ 28.99 dB").

---

## 7. Talk arc (any length)

Each row is a role the talk must play. Fold or expand slides to fit the time slot.

| Role | Layout |
|---|---|
| Cover | Title, tagline, authors, venue; faded photo of the real setup behind |
| Motivation & Gap | Light "Opportunity" panel left, emphasis "Gap" panel right; optional bottom row of 3 technology chips + board photo |
| Key Contributions | 4 numbered cards (≤ 5 bullet pairs each) + one line below stating the headline metric |
| Architecture overview | Large block diagram + 3 callout chips below |
| Architecture zoom (optional) | Copy of the overview with non-focus parts dimmed; first slides to drop when long |
| Software stack | Framework block diagram + "Key Knobs" side panel |
| Experimental setup | Lab photos ≈ 60 %; configs bottom-left; emphasis **"Frontend agnostic"** panel bottom-right |
| Method | 4 numbered step chips left, matching plots right, small "Scope" panel (what it does not cover) |
| Method outcome | Wide measurement figure + 3 one-sentence takeaway chips |
| Results | 2 × 2 plot grid + "Key Numbers" emphasis panel |
| Conclusion | "Key Achievements" light panel + "Future Directions" emphasis panel, each future item written as **now → next** |
| Q & A | "Q & A", "Thank You! / Questions?", open-source QR code, sponsor logos |

**Pacing:** one idea per slide; reveal dense cards one click at a time instead of shrinking fonts; protect time for the cover, setup, and results slides.

---

## 8. Pitfalls

| Problem | Fix |
|---|---|
| `shape[@phType=title]` fails in a path | Use `shape[1]` for the title, `@name=` for everything else |
| Cloning a slide that already has content | Clone a blank content slide; otherwise the copy inherits the edits |
| Slide numbers wrong after reordering | They are plain text: update every `shape[@name=SlideNumber]` |
| Paths shift after `remove` | Address shapes by `@name=`, not position |
| `$` vanishes in text | Use single quotes or a batch JSON file |
| Picture not found in batch | Use an absolute `src` path |
| Screenshot or other tools see stale content | `officecli close` (or `save`) first |

## Checklist

- [ ] Built with `scripts/new_deck.sh`; logos intact and slide numbers in order
- [ ] Every content slide has a left-aligned title and the footer `<paper short title>, IEEE <venue>` (never use the "·" character on a slide)
- [ ] Sizes follow §3: title 32 pt (64 px), item headline and body 14 pt (28 px), details and captions 12 pt (24 px), nothing the audience reads below 12 pt; no "Fig. N."
- [ ] No navy fills behind text; panels use `F4F8FC` / `E6EEF7` tints and white cards
- [ ] No color stripes, accent bars, or underlines anywhere
- [ ] Orange used sparingly (≤ 5 %), on text only
- [ ] Nothing in the logo zone (y > 480 pt, x < 185 pt)
- [ ] Every abbreviation expanded on first use; "Frontend agnostic" wording identical everywhere
- [ ] `validate` passes, `view issues` is clean, screenshot reviewed
- [ ] Every talk-arc role from §7 appears at least once
