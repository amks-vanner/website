---
name: brand
description: This skill should be used when choosing colours, type, or spacing for the AMKS Vänner website, writing or reviewing markup in src/amks_vanner_website/view/ or src/app.css, or when the user mentions the look, the theme, the brand, or the graphical profile.
---

# AMKS Vänner look

There is no graphical profile yet. Until there is one, the theme in
`src/app.css` (`@theme`) is the source of truth: change a value there, never
in markup. When a profile arrives, record it with the `decision-record`
skill, put it in `docs/`, and make this skill point at it.

## Rules

- **Theme tokens only, never hex** in markup: `text-primary`,
  `bg-base-100`, `border-base-300`, `text-muted`. A colour that is missing
  becomes a new token in `@theme`, with its contrast against the surface it
  sits on in a comment.
- **Type:** headings use the display family (`font-display`, set for
  `h1`–`h6` in the base layer); body text uses `font-body`. Sizes come from
  the scale: `text-display`, `text-h1`, `text-h2`, `text-h3`, `text-body`,
  `text-small`. Each carries its own line-height.
- **Text contrast:** at least 4.5:1 (WCAG AA). `base-300` is for borders,
  never a text surface.
- **Spacing:** the 4px scale in the `tailwind` skill; no arbitrary pixels.
- **Reading width:** body text sits in `max-w-(--container-prose)` (68ch),
  which the `prose` utility already sets for Markdown.
- **Markdown** carries no classes; style it through the `prose` utility in
  `src/app.css`, not with utilities in the view.
