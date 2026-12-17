### 3. Pick 6–14 pieces: elements, not sections

Each piece is one element at its real size, 200–720 wide, named by kind then content (`Button · primary, hover and press`). No piece repeats another: each drawn object and each headline appears once on the canvas.

**Required, in this order:**

1. **`Palette · …`**: one strip of every colour the source uses, each band as wide as its share; below it, each colour's hex, role and where it appears. Light and dark modes both show here.
2. **`Fonts · …`**: one specimen per family, set in the face: a large "Aa", alphabet and digits, one line per weight in use with what it's for, the family name and its swap. Skip only for a still with no lettering.
3. **`Type scale · …`**: every text style in use, largest first, each a line of real copy at its real size, labelled `role · weight · size/line · tracking`.
4. **`Signature · …`** (up to 960 wide): the moment people remember from the source, rebuilt at full fidelity. Pictures in it are drawn in CSS, SVG or `<canvas>` with the source's light, material and colour, never their photos and never a grey box.
5. **`Application · …`** (≤ 640 wide): the taste on something the source doesn't have, in the same medium, built only from the values and rules. A site → a settings card, an empty state, a dialog. A poster → a ticket or a tote. For a repo's own UI, pick the next screen the team is about to build.

**The rest come from the medium**, and only from what the source is made of:

- **Interface** (site, app, this repo): elements with their states side by side (rest, hover, press, focus, selected, disabled): buttons, links, inputs, a card, a list row, tabs, toggles, a menu. Corners and depth as one piece of small tiles. **Motion** only for movement you saw run; CSS that never fires isn't motion, and a hover already shown in an element's states needs no piece of its own.
- **Image** (cover, poster, photo, print): its marks: shapes and line, lettering, grain or paper, the crop. No states, no motion.
- **Video**: cuts, moves and timing as small loops; stills as images.
- **Object**: materials and finishes at a size where they read, and proportions.

At most one **`Layout · …`** piece, wider than 720 only if the rhythm needs it. No other piece is a section or a page. A light/dark source puts at least one element on the dark ground the way the source sets it.

Typical sets: a website is Palette, Fonts, Type scale, Signature, Button, two or three other elements, Motion if it moves beyond its states, Application. An image is Palette, Fonts if lettered, Type scale if more than one style, Signature, two or three marks, Application (6–9 pieces).

## The Canvas

`canvas.js` is the canvas runtime: names above pieces (click to copy), move handles (drag or arrows), pan by dragging empty space, Space-drag, middle-drag or two-finger scroll; zoom with ⌘/Ctrl-scroll, pinch, `+` `−`; `1` fits, `0` resets. Layout is saved per page in `localStorage`; pieces, names and sizes always come from the file. `?solo=<id>` shows one piece alone. No theme switch: each piece carries the source's theme.

The canvas around the pieces is light grey. For a dark source, set in `<head>`:
`--canvas: #141414; --canvas-ink: #8a8a8a; --canvas-ink-strong: #ededed; --canvas-panel: rgba(28,28,28,.92); --canvas-line: rgba(255,255,255,.1)`.

Never edit `canvas.js` in an output folder.
