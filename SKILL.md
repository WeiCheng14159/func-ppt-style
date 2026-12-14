---
name: func_ppt_style
description: Use when creating, editing, or styling academic conference slides in the FuNCtions Lab style with the officecli CLI. Builds on FunctionsLab_Slides_Template.pptx (Duke Engineering + FuNCtions Lab logos, navy titles) and adds the lab's navy + orange palette, type scale, layout grid, card system, and a talk arc that scales to any length. Asks the user to choose the output (Claude artifact, PPTX, Google Slides, Keynote, or other) before building. Triggers on requests to build or restyle a lab/conference .pptx deck, or to make slides look "like SPEAR-BF" or "the FuNCtions Lab presentation".
---

# FuNCtions Lab Slides (officecli)

Build conference decks from `FunctionsLab_Slides_Template.pptx` (next to this file) using `officecli`. The template supplies the master: white background, Duke Engineering + FuNCtions Lab logos bottom-left, slide number bottom-right, Helvetica Neue, navy bold titles. Everything else (accent strip, title rule, cards, footer) you add per slide with the recipes below.

Run `officecli help pptx <element>` whenever a property name is in doubt.

---

## 0. Ask for the output format first

Before building anything, ask the user (with `AskUserQuestion` when available) which format they want, unless they already said:

| Option | How to build it |
|---|---|
| 1. Claude artifact | Create a slides artifact (Artifact tool, `quickstart` with `intent: "slides"`). Apply §2–§4 and §6–§7; convert pt to px with ×2 (1920 × 1080 frame). Recreate the logo strip from the template's images. |
| 2. PowerPoint (.pptx) | Default. Follow the officecli workflow in §5. |
| 3. Google Slides | Build the .pptx with §5, then upload it to Google Drive and convert it to Slides (Drive connector, or the user does *File → Import slides*). Check the screenshot afterwards: Google may replace Helvetica Neue with Arial. |
| 4. Keynote | Build the .pptx with §5, then `open -a Keynote talk.pptx` and save as `.key`. Tell the user to check animations, which Keynote may convert differently. |
| 5. Others | Ask which tool (e.g. Figma, Beamer, HTML). Use §2–§4 and §6–§7 as a tool-agnostic spec, and build with that tool's own skill or workflow. |

`AskUserQuestion` takes at most 4 options and adds "Other" automatically, so offer options 1–4 and let "Other" cover option 5.

---

## 1. Template facts

| Item | Value |
|---|---|
| Slide size | 960 × 540 pt (16:9, 13.33 × 7.5 in). **All coordinates below are in pt.** |
| Slide 1 | Cover (layout `TITLE`): `shape[1]` = title, `shape[2]` = subtitle |
| Slide 2 | Content (layout `Title and Content`): `shape[1]` = title, `shape[2]` = body, `shape[3]` = slide number |
| Other layout | `1_Title and Content` (two body columns); prefer cloning slide 2 instead (see §5) |
| Font | Helvetica Neue (theme fallback: Arial) |
| Logos (master) | x 17–180, y 489–532. **Keep this area clear.** |
| Slide number | x ≈ 905, y ≈ 508, 16 pt |

---

## 2. Colors

| Role | Hex | Use |
|---|---|---|
| Navy (primary) | `001F6D` | Titles, headers, dark panels, rules (matches the template title color) |
| Orange (accent) | `E99824` | Top strip, small dividers, ✗ markers, `→` takeaways. **≤ 5 % of the slide.** |
| Navy steps 2–4 | `0D3B8C`, `1A56B8`, `2E7AD4` | Headers of numbered cards 02–04 |
| Venue blue | `00539B` | Venue line on the cover |
| Light panel | `F4F8FC` | Light card fill |
| Chip | `E6EEF7` | Pills / chips; sub-line text on dark panels |
| Border | `D7E4F3` | Card outlines, light dividers |
| Body text | `222233` | Body copy, figure captions |
| Muted gray | `5A6A7A` | Italic sub-lines, footer |
| White | `FFFFFF` | Text on navy |

---

## 3. Type scale (pt, on the 960 × 540 slide)

| Element | Size | Style | Color |
|---|---|---|---|
| Cover title | 54 | Bold | Navy |
| Cover subtitle / tagline | 28 | Regular | Navy |
| Cover authors | 20 | Regular | `222233` |
| Cover venue | 22 | Bold | `00539B` |
| Slide title | 40 | Bold (template default) | Navy |
| Panel / card header | 28 | Bold | Navy, or white on dark |
| Bullet headline | 24 | Bold | Navy, or white on dark |
| Bullet sub-line | 20 | Italic | `5A6A7A`, or `E6EEF7` on dark |
| Figure caption | 18 | Regular | `222233` |
| Chip / pill | 18 | Regular or Bold | Navy / white |
| Footer | 12 | Regular | `5A6A7A` |

**Rule:** anything the audience must read is **≥ 18 pt**. Only footers, badge numbers, and plot axes go smaller.
The workhorse is a **24 pt bold headline + 20 pt italic sub-line**: one concept, one explanation.

---

## 4. Slide anatomy

```
y=0     ████████████ 4 pt orange top strip (full width) ████████████
y≈10    Slide title — template placeholder shape[1], set align=left
y=62    ──────── 1.5 pt navy rule, x=40 → 920 ────────
y=76    ┌──────────── content area: x 40–920, y 76–476 ────────────┐
y=476   └──────────────────────────────────────────────────────────┘
y=489   [Duke][FuNCtions]            footer (12 pt, right-aligned)   #
```

- Margins 40 pt left/right; gutters between columns 15–20 pt.
- Two equal columns: x=40 w=430 and x=490 w=430. Three: w=280 at x=40/340/640. Four: w=207 at x=40/264/488/712.

### Container types

1. **Light panel** – `roundRect`, fill `F4F8FC`, border `D7E4F3`, header 28 pt navy. Content groups, definitions.
2. **Dark panel** – `rect` (or `roundRect` with `adj=adj:val 2000`), fill `001F6D`, 4 pt orange strip across its top, white text. Research gap, key numbers, future directions, "frontend agnostic".
3. **Numbered card** – a 50 pt navy header bar (steps `001F6D` → `2E7AD4` for cards 1–4) with a small white `ellipse` holding `01`–`04`, over a white body with `D7E4F3` border. Used in 4-up highlight rows.

Use `adj=adj:val 4000` on `roundRect`: the default radius is too round.

### Aligning bullets across cards

When 3–4 cards sit side by side, give every bullet pair the same height so rows line up: keep headlines to one line and use the same `spaceBefore` on every headline. If a headline must wrap, place each bullet pair as its own text box on a shared grid of slots at **y = 150, 210, 270, 330, 390** (60 pt pitch), and push the sub-line down for the wrapped line.

---

## 5. Build workflow

### Step 1 – Copy the template and create the slides

```bash
SKILL_DIR=<this skill's folder>
DECK=talk.pptx
cp "$SKILL_DIR/FunctionsLab_Slides_Template.pptx" "$DECK"

# Clone the pristine content slide BEFORE editing it (one clone per extra content slide).
for i in $(seq 1 8); do officecli add "$DECK" / --from '/slide[2]'; done
```

Cloning slide 2 keeps the layout, logos, and slide-number placeholder. (`add --type slide --prop layout=…` does **not** create the slide-number placeholder.)

### Step 2 – Fill the cover

```bash
officecli set "$DECK" '/slide[1]/shape[1]' --prop text="SPEAR-BF" --prop size=54
officecli set "$DECK" '/slide[1]/shape[2]' --prop text="One-line tagline\nAuthor A, Author B, Author C\nIEEE DySPAN 2026"
```

Then style the subtitle lines per §3 with `set '/slide[1]/shape[2]/paragraph[N]'`. Optional hero photo of the real setup, faded behind the text:

```bash
officecli add "$DECK" '/slide[1]' --type picture --prop src=/abs/path/setup.jpg \
  --prop x=0 --prop y=0 --prop width=960pt --prop height=480pt --prop opacity=0.15
officecli move "$DECK" '/slide[1]/picture[1]' --index 0    # send to back
```

### Step 3 – Add chrome to every content slide (batch)

Set the title **before** removing the body placeholder (positions shift after a remove). Name your shapes and address them with `shape[@name=…]` afterwards.

```json
[
 {"command":"set","path":"/slide[2]/shape[1]","props":{"text":"Motivation & Gap","align":"left"}},
 {"command":"remove","path":"/slide[2]/shape[2]"},
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"TopStrip","x":"0","y":"0","width":"960pt","height":"4pt","fill":"E99824","line":"none"}},
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"TitleRule","x":"40pt","y":"62pt","width":"880pt","height":"1.5pt","fill":"001F6D","line":"none"}},
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Footer","x":"190pt","y":"508pt","width":"700pt","height":"22pt","fill":"none","line":"none","text":"SPEAR-BF · IEEE DySPAN 2026","font":"Helvetica Neue","size":"12","color":"5A6A7A","align":"right","valign":"bottom"}}
]
```

Run with `officecli batch "$DECK" --input chrome.json`. A batch is atomic: one failure rolls back the whole batch.

### Step 4 – Add content (batch)

```json
[
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Opportunity","geometry":"roundRect","adj":"adj:val 4000","x":"40pt","y":"80pt","width":"430pt","height":"390pt","fill":"F4F8FC","line":"D7E4F3","valign":"top","margin":"14pt","text":"Opportunity","font":"Helvetica Neue","size":"28","bold":"true","color":"001F6D","align":"left"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Opportunity]","type":"paragraph","props":{"text":"Bold headline","size":"24","bold":"true","color":"001F6D","spaceBefore":"12pt"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Opportunity]","type":"paragraph","props":{"text":"One italic sentence that explains it","size":"20","italic":"true","color":"5A6A7A"}},

 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"Gap","x":"490pt","y":"80pt","width":"430pt","height":"390pt","fill":"001F6D","line":"none","valign":"top","margin":"14pt","text":"Research Gap","font":"Helvetica Neue","size":"28","bold":"true","color":"FFFFFF","align":"left"}},
 {"command":"add","parent":"/slide[2]","type":"shape","props":{"name":"GapStrip","x":"490pt","y":"80pt","width":"430pt","height":"4pt","fill":"E99824","line":"none"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Gap]","type":"paragraph","props":{"text":"✗ Fixed frontends","size":"24","bold":"true","color":"FFFFFF","spaceBefore":"12pt"}},
 {"command":"add","parent":"/slide[2]/shape[@name=Gap]","type":"paragraph","props":{"text":"Antennas cannot be swapped","size":"20","italic":"true","color":"E6EEF7"}},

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

- **Block diagrams:** draw them with native shapes and connectors, never as one image, so they stay editable and sharp. Show hierarchy by fill: base layer (e.g. hardware) navy, middle layers `F4F8FC`, top layer (applications) orange. Group columns in a rounded outline. For vertical edge labels use `textDirection=vertical90`.
- **Photos / schematics:** give one or two figures about 50–60 % of the slide, keep the native aspect ratio (set width and height from the image's ratio), and put a "Key Numbers" dark panel beside them.
- **Captions:** one line under the figure, 18 pt `222233`. No "Fig. N." prefix.
- **Data plots:** make them with the `func_fig_style` skill (PNG ≥ 300 DPI). A 2 × 2 grid (two configs × two metrics) gets 18 pt navy bold row/column labels and a "Key Numbers" dark panel on the right that quotes the headline numbers verbatim (e.g. "16-QAM ✓ 10.79 % EVM @ 28.99 dB").

---

## 7. Talk arc (any length)

Each row is a role the talk must play. Fold or expand slides to fit the time slot.

| Role | Layout |
|---|---|
| Cover | Title, tagline, authors, venue; faded photo of the real setup behind |
| Motivation & Gap | Light "Opportunity" panel left, dark "Gap" panel right; optional bottom strip of 3 technology chips + board photo |
| Key Contributions | 4 numbered cards (≤ 5 bullet pairs each) + a bottom strip with the headline metric |
| Architecture overview | Large block diagram + 3 callout chips below |
| Architecture zoom (optional) | Copy of the overview with non-focus parts dimmed; first slides to drop when long |
| Software stack | Framework block diagram + "Key Knobs" side panel |
| Experimental setup | Lab photos ≈ 60 %; configs bottom-left; dark **"Frontend agnostic"** panel bottom-right |
| Method | 4 numbered step chips left, matching plots right, small "Scope" panel (what it does not cover) |
| Method outcome | Wide measurement figure + 3 one-sentence takeaway chips |
| Results | 2 × 2 plot grid + "Key Numbers" dark panel |
| Conclusion | "Key Achievements" light panel + "Future Directions" dark panel, each future item written as **now → next** |
| Q & A | "Q & A", "Thank You! / Questions?", open-source QR code, sponsor logos |

**Pacing:** one idea per slide; reveal dense cards one click at a time instead of shrinking fonts; protect time for the cover, setup, and results slides.

---

## 8. Pitfalls

| Problem | Fix |
|---|---|
| `shape[@phType=title]` fails in a path | Use `shape[1]` (title), `shape[2]` (body), `shape[3]` (slide number) on a fresh clone, or `@id=` / `@name=` |
| Editing slide 2 before cloning | Clone first; otherwise every copy inherits the edits |
| Paths shift after `remove` | Set placeholders first, then remove; address your own shapes by `@name=` |
| `$` vanishes in text | Use single quotes or a batch JSON file |
| Picture not found in batch | Use an absolute `src` path |
| Screenshot or other tools see stale content | `officecli close` (or `save`) first |

## Checklist

- [ ] Built from `FunctionsLab_Slides_Template.pptx`; logos and slide numbers intact
- [ ] Every content slide has the orange top strip, left-aligned title, navy rule, and footer `<paper short title> · IEEE <venue>`
- [ ] Readable text ≥ 18 pt; captions 18 pt `222233`; no "Fig. N."
- [ ] Orange used sparingly (≤ 5 %)
- [ ] Nothing in the logo zone (y > 480 pt, x < 185 pt)
- [ ] Every abbreviation expanded on first use; "Frontend agnostic" wording identical everywhere
- [ ] `validate` passes, `view issues` is clean, screenshot reviewed
- [ ] Every talk-arc role from §7 appears at least once
