---
name: home-marp-slide-editing
description: Create or edit Marp Markdown slides and inspect layout and readability in the requested HTML or PDF output.
---

# Check the slides in the presentation format

Confirm `marp: true`, the theme, slide size, build procedure, and requested
output. Preserve the argument and order for layout-only work. Keep technical
distinctions and qualifying conditions visible alongside the claim.

## Match the fix to the rendered problem

- When a slide overflows, split it at a meaningful boundary. Give each slide
  a title and enough context to stand on its own.
- If Markdown appears literally inside HTML, use suitable HTML locally.
- For absolute positioning or shared theme changes, check for collisions
  between titles, images, code, and footers. Inspect other affected slides too.

Render with the established procedure. Open changed slides and their neighbors.
Check clipping, overlap, wrapping, and projected text size. When both HTML and
PDF are required, inspect each output. Report artifact locations, formats
and slides visually inspected, and anything still unverified.
