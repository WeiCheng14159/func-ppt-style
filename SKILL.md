---
name: func_ppt_style
description: Use when creating, editing, or styling academic conference slides in the FuNCtions Lab style with the officecli CLI. Recreates the lab template (Duke Engineering + FuNCtions Lab logos, navy titles) from bundled assets and adds the lab's navy + orange palette, type scale, layout grid, card system, and a talk arc that scales to any length. Asks the user to choose the output (Claude artifact, PPTX, Google Slides, Keynote, or other) before building. Triggers on requests to build or restyle a lab/conference .pptx deck, or to make slides look "like SPEAR-BF" or "the FuNCtions Lab presentation".
---

# FuNCtions Lab Slides (officecli)

Build conference decks with `officecli`. The lab template (`FunctionsLab_Slides_Template.pptx`) is not shipped; this skill recreates it from its assets:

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
| 1. Claude artifact | Create a slides artifact (Artifact tool, `quickstart` with `intent: "slides"`). Apply §2–§4 and §6–§7; convert pt to px with ×2 (1920 × 1080 frame). Place the two logos from `assets/` bottom-left as in §1. |
| 2. PowerPoint (.pptx) | Default. Follow the officecli workflow in §5. |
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
| Cover title | x 12, y 70.5, 936 × 188, 48 pt bold navy, centered |
| Cover subtitle | x 12, y 291.8, 936 × 153.6, 24 pt, centered |
| Content title | x 30, y 10.4, 900 × 57.6, 36 pt bold navy, left-aligned |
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

## 3. Type scale (pt, on the 960 × 540 slide)

Sizes follow the general PowerPoint design guidance (titles 36–44 pt, section headers 20–24 pt, body 14–16 pt, captions 10–12 pt). Larger text crowds the slide and makes every element shout; hierarchy comes from contrast between sizes, not from making everything big.

| Element | Size | Style | Color |
|---|---|---|---|
| Cover title | 48 | Bold | Navy |
| Cover subtitle / tagline | 24 | Regular | Navy |
| Cover authors | 18 | Regular | `222233` |
| Cover venue | 20 | Bold | `00539B` |
| Slide title | 36 | Bold | Navy |
| Panel / card header | 22 | Bold | Navy |
| Bullet headline | 18 | Bold | Navy |
| Bullet sub-line | 16 | Italic | `5A6A7A` |
| Body text | 14–16 | Regular | `222233` |
| Key number (stat callout) | 32–40 | Bold | Navy |
| Figure caption | 14 | Regular | `222233` |
| Chip / pill | 14 | Bold | Navy |
| Plot axes, badge numbers | 11–12 | Regular | `5A6A7A` |
| Footer | 11 | Regular | `5A6A7A` |

**Rules:**
- Anything the audience must read is **≥ 14 pt**; only footers, axis labels, and badge numbers go smaller (never below 10 pt).
- The workhorse is an **18 pt bold headline + 16 pt italic sub-line**: one concept, one explanation.
- Bold is for titles, headers, headlines, and key numbers only. Body text, captions, and sub-lines stay regular or italic.
- If text does not fit, cut words or split the slide; never grow the font to fill space or shrink below the floor.
- For a Claude artifact (1920 × 1080 px), multiply every size by 2 (title 72 px, body 28–32 px, footer 22–24 px).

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

1. **Light panel** – `roundRect`, fill `F4F8FC`, border `D7E4F3`, header 22 pt navy. Content groups, definitions.
2. **Emphasis panel** – `roundRect`, fill `E6EEF7`, no border, navy text; use orange only for a ✗ / → marker or one key number. Research gap, key numbers, future directions, "frontend agnostic", takeaways.
3. **Numbered card** – white body with `D7E4F3` border; a 44 pt header band filled `E6EEF7` holding a white `ellipse` with a navy `01`–`04` and the 22 pt navy header. Used in 3–4-up highlight rows.

**No navy (Duke blue) fills behind text.** Dark-filled text blocks look heavy and clash with the white template. Separate and emphasize with the light tints (`F4F8FC`, `E6EEF7`), thin `D7E4F3` borders, and navy *text*.

Use `adj=adj:val 4000` on `roundRect`: the default radius is too round.

### Aligning bullets across cards

When 3–4 cards sit side by side, give every bullet pair the same height so rows line up: keep headlines to one line and use the same `spaceBefore` on every headline. If a headline must wrap, place each bullet pair as its own text box on a shared grid of slots at **y = 150, 210, 270, 330, 390** (60 pt pitch), and push the sub-line down for the wrapped line.

---

## 5. Build workflow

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
officecli set "$DECK" '/slide[1]/shape[1]' --prop text="SPEAR-BF" --prop size=48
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
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Opportunity","geometry":"roundRect","adj":"adj:val 4000","x":"40pt","y":"80pt","width":"430pt","height":"390pt","fill":"F4F8FC","line":"D7E4F3","valign":"top","margin":"14pt","text":"Opportunity","font":"Helvetica Neue","size":"22","bold":"true","color":"001F6D","align":"left"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Opportunity]","type":"paragraph","props":{"text":"Bold headline","size":"18","bold":"true","color":"001F6D","spaceBefore":"12pt"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Opportunity]","type":"paragraph","props":{"text":"One italic sentence that explains it","size":"16","italic":"true","color":"5A6A7A"}},

 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Gap","x":"490pt","y":"80pt","width":"430pt","height":"390pt","fill":"E6EEF7","line":"none","geometry":"roundRect","adj":"adj:val 4000","valign":"top","margin":"14pt","text":"Research Gap","font":"Helvetica Neue","size":"22","bold":"true","color":"001F6D","align":"left"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Gap]","type":"paragraph","props":{"text":"✗ Fixed frontends","size":"18","bold":"true","color":"001F6D","spaceBefore":"12pt"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Gap]","type":"paragraph","props":{"text":"Antennas cannot be swapped","size":"16","italic":"true","color":"5A6A7A"}},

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
- **Captions:** one line under the figure, 14 pt `222233`. No "Fig. N." prefix.
- **Data plots:** make them with the `func_fig_style` skill (PNG ≥ 300 DPI). A 2 × 2 grid (two configs × two metrics) gets 14 pt navy bold row/column labels and a "Key Numbers" emphasis panel on the right that quotes the headline numbers verbatim (e.g. "16-QAM ✓ 10.79 % EVM @ 28.99 dB").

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
- [ ] Sizes follow §3: title 36, headline 18, body 14–16, nothing the audience reads below 14 pt; captions 14 pt `222233`; no "Fig. N."
- [ ] No color stripes, accent bars, or underlines anywhere
- [ ] Orange used sparingly (≤ 5 %), on text only
- [ ] Nothing in the logo zone (y > 480 pt, x < 185 pt)
- [ ] Every abbreviation expanded on first use; "Frontend agnostic" wording identical everywhere
- [ ] `validate` passes, `view issues` is clean, screenshot reviewed
- [ ] Every talk-arc role from §7 appears at least once
