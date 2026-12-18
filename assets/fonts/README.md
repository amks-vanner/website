# Self-hosted webfonts

Downloaded from Google Fonts and committed here so the site makes no
third-party request for typography at runtime. The graphical profile
(`assets/profil/index.html`, §03) says how the family is used.

| Family | File(s) | Variable axis | Licence |
|---|---|---|---|
| Libre Baskerville | `libre-baskerville-{latin,latin-ext}.woff2` | `wght` 400–700 | OFL 1.1 |
| Libre Baskerville Italic | `libre-baskerville-italic-{latin,latin-ext}.woff2` | `wght` 400–700 | OFL 1.1 |

Both are **variable** fonts: one file per style per subset covers every
weight, so the `@font-face` rules declare a `font-weight` range.

Only the `latin` and `latin-ext` subsets are included. `latin` covers
å/ä/ö/Å/Ä/Ö, so Swedish renders from the first file.

## Updating

Request the CSS with a browser User-Agent so Google returns woff2, then pull
the files it references:

```sh
curl -s -A 'Mozilla/5.0' \
  'https://fonts.googleapis.com/css2?family=Libre+Baskerville:ital,wght@0,400..700;1,400..700&display=swap'
```

Download the `latin` and `latin-ext` woff2 URLs, rename them to the names in
the table above, and copy the `unicode-range` values into the `@font-face`
rules in `src/app.css` and `assets/profil/index.html`; they must match the
subset each file was built for, or glyphs go missing.

Browsers cache these files for a year without asking again (`assets/_headers`),
so a changed font must get a **new file name**, or returning visitors keep the
old one. Update the names in `src/app.css`, `assets/profil/index.html`, and
`font_preloads` in `src/amks_vanner_website/view/document.gleam`.

Check å and Å in any replacement family at a large size before adopting it:
Libre Caslon, an alternative that was considered, misplaces the ring.

## Licence

SIL Open Font License 1.1, included verbatim as `OFL-libre-baskerville.txt`.
The OFL requires the licence to travel with the font files. "Libre
Baskerville" is a Reserved Font Name: a modified copy must be renamed.
