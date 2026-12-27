---
name: brand
description: This skill should be used when choosing colours, type, or spacing for the AMK:s vänner website, writing or reviewing markup in src/amks_vanner_website/view/ or src/app.css, placing the logo, or when the user mentions the look, the theme, the brand, the logo, or the graphical profile.
---

# AMK:s vänner look

**Source of truth: `assets/profil/index.html`** (published at `/profil/`):
the arms, colours with contrast, type scale, Google Docs settings, and logo
files. Change that page first; `@theme` in `src/app.css` mirrors it. Why it
looks this way: `docs/decisions/0005-graphical-profile.md`.

The name is **AMK:s vänner**: a colon before the genitive s, as Swedish
writes abbreviations (FN:s, SVT:s), and a lowercase v. Never "AMKs Vänner"
or "AMKS".

## Colour tokens

Use the token, never a hex, in markup and CSS outside `@theme`.

| Token | Hex | Profile name | Use |
|---|---|---|---|
| `neutral` | `#1A2238` | Vapenrock | header, footer, headings, dark panels |
| `neutral-content` | `#F7F8FA` | | text on `bg-neutral` |
| `muted-inverse` | `#A2AABB` | Ljusgrå | quiet text on `bg-neutral` only |
| `accent` | `#C3C9D2` | Silver | rules and markers on `bg-neutral` only |
| `primary` | `#B21C28` | Uppslagsröd | links, buttons, the rule under the header |
| `primary-hover` | `#8C1520` | Mörkröd | hover on `primary` |
| `primary-content` | `#FFFFFF` | | text on `bg-primary` |
| `base-100` | `#FAFAF8` | Bas | page background |
| `base-200` | `#EEF0F3` | Yta | panels and fields |
| `base-300` | `#D9DEE5` | Linje | borders only, never a text surface |
| `base-content` | `#161B2A` | Bläck | body text |
| `muted` | `#535A6A` | Grå | quiet text on light surfaces |

Gold (`#FAC419`) exists only inside the arms; it is not a token.

### Contrast rules

Never ship these; each fails WCAG AA:

- **Red text on `bg-neutral`** (2.3:1). Red on dark blue is a line, never text.
- **`text-muted` on `bg-neutral`** (2.3:1). Use `text-muted-inverse`.
- **`text-accent` or `text-muted-inverse` on a light surface** (1.6, 2.2).
- **Dark text on `bg-primary`.** Use `text-primary-content`.

The profile's §02 table lists every allowed pair with its ratio. A new pair
gets checked and added there first.

## Type

One family, Libre Baskerville (`font-body`, set on `body`), self-hosted in
`assets/fonts/`. Headings are regular weight (400) in `neutral`; they get
their weight from size. Size utilities carry their line-height; don't add
`leading-*`.

| Utility | Size | For |
|---|---|---|
| `text-display` | 44px | home page title, from `md:` up |
| `text-h1` | 34px | page title |
| `text-h2` | 26px | section heading |
| `text-h3` | 19px | subheading, bold, in `base-content`; the site name in the header |
| `text-body` | 17px | body text |
| `text-small` | 14px | captions, footer; never smaller on screen |
| `text-label` | 12px | menus, buttons, eyebrows; always with `uppercase` |

## Logo

**The association is the sender.** AMK:s vänner is independent of
Försvarsmakten and Arméns musikkår, and nothing may look as if it comes from
the band. Wherever the arms appear, the name **AMK:s vänner** appears too:
a lockup, or the name clearly in the same area (heading, header). The arms
alone only where the name is beside them anyway, like the favicon next to
the page title. The association calls itself AMK:s vänner, never just AMK.

Files in `assets/images/logo/`: `amks-vanner-vapen.svg` (colour) and
a black `-svart` variant (black shield, white lyre), PNGs, and lockups with the name. On the
site, the colour arms sit beside the name and are decorative (`alt=""`).
Never stretch, recolour, rotate or shadow them. Use colour, or black where
colour is impossible; never white or gold, which change the arms too much.
The colour arms never sit on gold. Minimum 32px high on screen and 16 mm
in print, alone or with the name; smaller, leave them out. The arms are about three
times the capital height in the horizontal lockup, five in the stacked one.

## Rules

- **Spacing:** the 4px scale in the `tailwind` skill; no arbitrary pixels.
- **Reading width:** body text sits in `max-w-(--container-prose)` (68ch),
  which the `prose` utility already sets for Markdown.
- **Emphasis** is bold or italic, never colour: red in running text means a
  link.
- **Documents and forms** follow the profile's §03: the Word/Google Docs
  template is `assets/profil/filer/amks-vanner-dokumentmall.docx`, built by
  `tools/dokumentmall/template.js`.
- **Markdown** carries no classes; style it through the `prose` utility in
  `src/app.css`, not with utilities in the view.
