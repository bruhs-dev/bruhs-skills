| Source | Do |
|---|---|
| **URL** | `$M site <url> $T`: desktop slices, two phone screens, rest and hover shots of the first screen's actions with their transitions, and `digest.md` of what actually renders (fonts, type styles by use with samples, ink, fills, borders, radii, shadows, gradients, spacing, widths, transitions, used keyframes, root variables). It clears an obvious consent banner first. Look at every shot, then read the digest. |
| **Image** | `$M image <file> $T`: palette with shares, and `grid.png` with a labelled pixel grid. Read sizes off it; zoom with `$M crop <file> x,y,w,h $T/crop-1.png`; exact colours with `$M pick <file> x,y …`. |
| **Video** | `ffmpeg -i <in> -vf fps=10 $T/f-%03d.png`, measure stills as images, and take timing from frame numbers (6 frames at 10 fps = 600 ms). |
| **This repo (`.` or a path)** | Read the values from the code first (tokens, Tailwind config, CSS variables, component styles): they beat any measurement. Then start the dev server and run `$M site http://localhost:<port>/<route> $T` for what renders, including states the code hides behind conditions. Stop the server if you started it. |
| **App, PDF, deck, object** | Screenshots or pages, measured as images. An object gives colour, material and proportion; carry them into surfaces, palette and type. |

From pixels to CSS: divide by the capture scale (a 2880 px shot of a 1440 px page is 2×). Font size ≈ cap height ÷ 0.7 for most sans faces (÷ 0.66 for wide ones); line height is baseline to baseline. When the digest warns that the first screen is canvas, video or WebGL, measure those parts as images.

**Fonts:** name the face from the digest or the letterforms. If it isn't free to use, pick the closest open-licence face and record it under `Swaps`. Never link or copy the source's font files.

## Without Chrome

`measure.mjs` needs a Chromium. Without one, still do the job and say which values were read by eye.

- **URL:** try the browser tools `practices/ui-preview.md` lists (chrome-devtools MCP, agent-browser) for screenshots and computed styles. Failing that, fetch the HTML and its stylesheets and read fonts, colours, radii and timings from the CSS, and ask the user for a screenshot to see the composition.
- **Image or video:** look at it directly; get its pixel size (`sips -g pixelWidth -g pixelHeight` or `ffprobe`); crop and enlarge with `ffmpeg -i in.png -vf "crop=w:h:x:y,scale=iw*4:ih*4:flags=neighbor" out.png` when ffmpeg exists.
- Mark every eyed value `≈` in the header.
- **Check:** walk the list in step 5 by hand and say in the report that the `check` script did not run. An unchecked canvas is reported as unchecked.
