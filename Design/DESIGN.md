# Paper Flowers: design handoff for Claude in Xcode

This folder is the visual source of truth. Match it closely. When a picture and this file disagree, this file wins.

- `screens/` holds a PNG of every screen, at 1x (phone screens are 390×844 pt).
- `reference/mockup_shapes.py` is the code that drew the mockups. It contains every exact path and coordinate. Read it for the shapes; don't run it.

## How to use this (for Claude in Xcode)
1. Open the PNG for the screen you're building and look at it before writing code.
2. Take colors, sizes and shapes from this file and from `reference/mockup_shapes.py`.
3. Rebuild the look in SwiftUI with `Path`, `Shape` and `Canvas`, and use the paper textures in Assets. Never embed the PNGs as the UI.
4. Compare your build with the PNG side by side (simulator screenshot vs PNG) and fix any differences.

## Tokens
### Colors
| Token | Hex | Use |
|---|---|---|
| ink | #2B211A | text, primary buttons |
| grey | #5A5249 | secondary text (≥ 5.5:1 contrast on cream) |
| cream | #FBF6EC | cards, button text on ink |
| kraft | #E8DAC2 | paper backgrounds |
| wall | #F1E7D5 | default widget wall |
| sky | #DCE4E1 | daytime sky |
| wood | #C29A6B | default window frame |
| sill | #B98E62 | sill board |
| sillDark | #8C6640 | sill front edge, curtain rod |
| tape | #E9D9A6 | tape strips and labels |
| drop | #5F95BF | water drop |
| green | #5E7A45 | stems |
| leaf | #7A9550 (with a second tone, #6E8A49 or #86A05B, for the other half of each leaf) | leaves |
| mat | #3E5747 | cutting mat |
| danger | #A33B2C | "leave this sill", "delete account" |

### Type
Use exactly two families.
- **Special Elite:** titles at 20, labels and names at 13. Never smaller than 12.
- **Atkinson Hyperlegible:** body at 15 Regular, buttons at 15 Bold, small text at 13.

Both are free Google Fonts. Bundle the .ttf files and register them in Info.plist.

### Spacing and layout
- Screen side margin: 20pt.
- Primary button: bottom-right, 20pt from the right edge, top at y = 750 on an 844pt-tall screen, 44pt tall.
- Secondary button: bottom-left, on the same row as the primary.
- Back button: a 44×44 hit area at the top-left, with the "‹" glyph at x = 20 and the title starting at x = 44.
- Tap targets: 44pt minimum everywhere. Each flower's hit area is 62×130pt.

### Paper effect (applied to every cut-paper shape)
- **Edges:** lightly ragged, 0.5–1.5px noise on the outline only. Patterns inside a shape stay crisp.
- **Shadow:** offset 1.1, 1.8; blur 0.8; ink at 34% opacity.
- **Grain:** a 3–5% overlay using the `paper_grain` asset with multiply blend.
- **No** gradients, glows, glass or blur.

## The window widget
The large widget's design canvas is 364×382 units. Scale it to the widget's actual size (on a 390pt-wide phone it renders at 338×354pt). All coordinates below are in that 364×382 space.

| Layer | Geometry |
|---|---|
| Wall | the full 364×382 rect, color from settings |
| Glass / sky | rect x 26, y 25, width 312, height 234. The scene is drawn inside it and clipped to it. |
| Frame top | (16,16) → (348,15), 10 tall |
| Frame left | x 16–26, y 16–262 |
| Frame right | x 338–348 |
| Mullion | x 179–186 |
| Transom | y ≈ 128–135 |
| Rod | (8,8) → (356,9), 5 tall, sillDark |
| Sill board | top edge at y ≈ 260–263 (slightly uneven), bottom at y 284. Front edge strip y 279–285 in sillDark. |
| Plant slots | pot bottom on y = 262. Pot centers at x = 53, 124, 182, 252, 303. |
| Names | Special Elite 13, centered under each pot, baseline y = 301. A resting friend gets a second line, "resting", at y = 316, in grey. |
| Footer | the bottom 44pt band, 12pt from the bottom. Holds the ticket button, or one line of text. |

Frame, mullion and transom use the frame color from settings. Their slight misalignment is intentional.

- **Curtains** (default covering): the exact paths are in `covering_svg`. The left curtain is longer than the right on purpose. Pleats are 2.6–3.2pt strokes, 10% darker than the fabric.
- **Other coverings:**
  - **blinds:** 12 slats, 7pt apart, from y 27, with a bottom rail at y 110
  - **shutters:** panels at x 1–20 and x 344–363, with louver lines every 10pt
  - **café:** a rod at y 150 and a scalloped half-curtain from y 151 to 232
  - **none**

## Flowers (one per friend)
A flower is one petal, mirrored across the fold and repeated `n` times around a center.
- **The `half` points** are the right half of one petal, in units of R. x is scaled by 2.2·R and y by R; the base is at (0,0) and the tip near (0,1).
- **Creases:** each petal gets a crease along its center, a white line at 38% opacity plus a 0.8pt ink line at 16% opacity, offset 0.9pt.
- **Center:** radius = R × 0.26.

| Friend | Paper | Petals | R | Stem | Center | Pot | Gust lean | Half-shape |
|---|---|---|---|---|---|---|---|---|
| you | dots | 6 | 21 | 34 | button | #C96F4A | 13° | (0,0),(.17,.17),(.27,.48),(.23,.79),(.11,.97),(0,1) |
| junie | gingham | 5 | 18 | 50 | seeds | #7D8F6A (tin) | 19° | (0,0),(.13,.2),(.25,.56),(.13,.83),(0,1) |
| ari | stripe | 7 | 18 | 24 | cross | #9C8670 | 10° | (0,0),(.14,.2),(.25,.6),(.2,.93),(.08,.85),(0,.92) |
| bea | ditsy | 8 | 22 | 40 | star | #4E6E8E | 16° | (0,0),(.08,.25),(.13,.6),(.08,.9),(0,1) |
| pip | newsprint | 5 | 17 | 56 | kraft | #B5544A | 22° | (0,0),(.18,.25),(.29,.62),(.21,.95),(.08,1),(0,.88) |

In the real app, petal shape, paper and count come from each person's own cut. The table holds the mockup samples.

- **Stems** are thin paper strips about 4.5pt wide with a slight kink, plus a small darker "glue" patch under the flower head.
- **Leaves** are two halves in different greens.
- **Pots:** each friend has a different hand-cut shape (see `POTS`), with a separate rim strip on top.
- **Resting friend:** the flower is desaturated (saturation 0.3, brightness 1.06) and the head tilts 38°. Never use transparency for this.
- **Empty pot (you, before your first cut):** a stem plus 6 dashed petal outlines (1.1pt ink at 50%, dash 3.5/3).

## Views outside the window (no location)
- **Scenes:** open sky, rooftops, sea, garden, hills. Each is drawn once as paper layers; see `scene_svg`.
- **Light:**
  - day: sky #DCE4E1, sun at (282,62)
  - sunset: sky #F2CDAA with bands #EBAE8C and #E39A7E, a low orange sun #E8834F, scene colors 8% darker
  - night: sky #2C3854, crescent moon and small stars, scene colors 55% darker, some rooftop windows lit #F2C76B
- **Light timing:** computed on the device from the time-zone city and the date. Widget timeline entries are scheduled at each change.

## Ticket button (primary action)
- **Shape:** an ink body plus a 34pt stub with a zig-zag perforated edge. Label in Atkinson Bold 15, cream. Height 44. The stub carries a tiny petal mark, never a number.
- **On release:**
  - the body tilts −1.5° over 0.18s ease-out
  - the stub drops 16pt, moves 10pt right and rotates 26° over 0.35s, cubic-bezier(.5,0,.75,0)
  - navigation happens on the same frame
- **Later presses:** the full tear plays only on the first press after the app opens. Every press after that gets a 120ms tick instead.
- **Variants:** a cream secondary variant with ink text. Widget tickets are static.
- **Reduced motion:** the stub fades to 40% over 0.12s, with no movement.

## Motion
- **Gust (in app and in the menu-bar panel only; never on widgets):**
  - each flower leans by its own angle (table above), staggered 40ms from left to right
  - lean takes 0.45s ease-out (.2,.8,.2,1), then holds 0.45s
  - spring back with response 0.9 and damping 0.55
  - the curtains billow and 1–2 petals blow off and land on the sill
- **After a gust:** widgets show 1–2 fallen petals on the sill.
- **Watering:** the drop falls in 0.35s ease-in and squashes on a spring, the flower dips 3°, and the drop stays on the flower afterwards.
- **Unfold:** each petal rotates out from 0° to its angle over 1s, staggered 90ms apart.
- **Reduced motion:** all of these become simple fades.

## Settings (`09-settings-full.png`)
A paper page. Each section is a cream card, tilted slightly (−0.4° to +0.35°), some with a tape strip.

### Sections, in order
1. **Window preview:** a live preview of your window at the top.
2. **Your window:**
   - **Covering:** curtains, blinds, shutters, café, none
   - **Fabric:** cream, sage #B9C4AE, apricot #E8C9A0, rose #D9A5A0, slate #5E7A8C, navy #3E4C6B, gingham, stripe
   - **Frame:** natural #C29A6B, white #F3EFE6, sage #8FA08A, navy #3E4C6B, cherry #8E3B34
   - **Wall:** cream #F1E7D5, blush #EFD9CF, olive #C9C7A2, ink-blue #C7D0D8, linen #E6E1D3
3. **Outside:**
   - the view picker (thumbnails)
   - a "day, sunset & night" switch
4. **Your sill:**
   - the friends list (a pot-colored chip next to each name)
   - "invite someone (send a seed packet)"
   - "leave this sill" (danger color)
5. **Widgets:** show names, which friend the small widget shows, how to add a widget.
6. **Motion & sound:** wind (follows Reduce Motion), paper sounds, haptics.
7. **Notifications:** "when a friend cuts a new petal", off by default.
8. **Account & privacy:** name, signed in with Apple, blocked, privacy policy, delete account (danger color).
9. **About:** feedback, credits, version.

### Controls
- **Swatches:** 48×48 paper squares. The selected one gets a 2pt ink outline and a tape strip.
- **Switches:** a paper tab split into "on" and "off". The selected half is filled ink with cream text. It still needs `.accessibilityValue` and must behave as a toggle for VoiceOver.
- **Rows:** at least 52pt tall, separated by dashed dividers.

### Room presets (shown at first launch, editable later)

| Room | View | Covering | Fabric | Frame | Wall |
|---|---|---|---|---|---|
| City flat | rooftops | blinds | sage | sage | blush |
| Seaside | sea | shutters | slate | white | linen |
| Cottage | garden | café | apricot | natural | cream |
| Open sky | sky | curtains | cream | natural | cream |
| Hillside | hills | curtains | apricot | natural | olive |
| Night owl | rooftops | curtains | navy | navy | ink-blue |
