# Design Engineering and Motion

Design and motion guidance adapted from
`emilkowalski/skills`: `emil-design-eng`, `review-animations`, and
`animation-vocabulary`.

## Animation decision framework

Answer these before writing or approving motion:

1. **Should this animate?**
   - 100+ times per day, keyboard shortcuts, command palette toggles: no
     animation.
   - Tens of times per day, hover effects, list navigation: remove or reduce
     heavily.
   - Occasional surfaces, modals, drawers, toasts: standard animation.
   - Rare, first-time, onboarding, feedback, celebrations: can carry delight.

2. **What is the purpose?**
   - Acceptable purposes: spatial consistency, state indication, explanation,
     feedback, preventing a jarring change.
   - "Looks cool" is not enough, especially on frequent actions.

3. **Which easing?**
   - Entering or exiting: strong `ease-out`.
   - Moving or morphing on screen: strong `ease-in-out`.
   - Hover or color change: `ease`.
   - Constant motion: `linear`.
   - Avoid `ease-in` for UI. It starts slowly at the exact moment users are
     watching for feedback.

4. **How long?**
   - Button press feedback: 100-160ms.
   - Tooltips and small popovers: 125-200ms.
   - Dropdowns and selects: 150-250ms.
   - Modals and drawers: 200-500ms.
   - Most UI motion should be under 300ms unless the interaction explicitly
     needs a longer deliberate phase.

Use strong custom curves instead of weak browser defaults:

```css
:root {
  --ease-out: cubic-bezier(0.23, 1, 0.32, 1);
  --ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);
  --ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);
}
```

Use easing libraries such as `easing.dev` or `easings.co` for variants; do not
invent cubic-beziers from scratch unless you verify them visually.

## Non-negotiable review standards

Flag these as findings in UI or animation review:

1. Motion has no stated purpose.
2. High-frequency or keyboard-initiated actions animate.
3. UI uses `ease-in`, weak default easing on deliberate motion, or sluggish
   timing.
4. UI animation exceeds 300ms without a reason tied to the interaction.
5. Popovers, dropdowns, or tooltips scale from `center` instead of their trigger.
6. Any entrance starts from `scale(0)`.
7. Rapidly-triggered or gesture-driven motion uses keyframes that restart from
   zero instead of transitions, WAAPI, or springs.
8. Animation changes layout properties such as `width`, `height`, `top`, `left`,
   `margin`, or `padding`.
9. Movement ignores `prefers-reduced-motion`.
10. Hover motion is not gated behind `(hover: hover) and (pointer: fine)`.
11. Press-and-release or hold interactions use symmetric timing when the
    deliberate phase should be slower and release should snap back.
12. A group entrance appears all at once when a 30-80ms stagger would clarify the
    sequence.

## Required animation review output

When reviewing motion, lead with a markdown table. Do not use prose-only
before/after bullets.

| Before | After | Why |
| --- | --- | --- |
| `transition: all 300ms` | `transition: transform 200ms var(--ease-out)` | Limit properties; avoid accidental layout or paint animation. |
| `transform: scale(0)` | `opacity: 0; transform: scale(0.95)` | Entrances need visible physical continuity. |
| `ease-in` on dropdown | `var(--ease-out)` | Starts fast, so the UI responds immediately. |
| `transform-origin: center` on popover | Trigger-origin CSS variable | Anchored surfaces should grow from the trigger. |

Then give a verdict grouped by impact:

- **Block** for feel-breaking regressions, high-frequency animation, `scale(0)`,
  `ease-in` on UI, easy-to-fix non-GPU animation, missing reduced-motion on
  movement, or incorrect origin on anchored surfaces.
- **Approve** only when purpose, frequency, easing, duration, origin,
  interruptibility, performance, accessibility, and cohesion are all acceptable.

Always cite `file:line` for findings.

For component CSS, springs, gestures, debugging and terminology consult the relevant section of [motion patterns](../references/motion-patterns.md).
