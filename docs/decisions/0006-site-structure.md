# 0006. Five sections, all text from the CMS

Status: Accepted · 2026-12-20

## Context

The site needs AMK's concert calendar, the association, the band and its
ensembles, the band's history, and a way to join. Editors who don't write
code must be able to change all of it, and the association has a Google
Form for new members.

## Decision

Five menu sections: Konserter (`/konserter/`), Om AMK (`/om-amk/`), Historia
(`/om-amk/historia/`), Föreningen (`/foreningen/`) and Bli medlem
(`/bli-medlem/`). Every page's text, menu name and summary is a CMS field;
code holds only structural labels such as "Kommande konserter" and date
formats.

- **Concerts** are a CMS collection with a page each, not only a list with
  outside links, so each concert has an address to share even when the
  Armed Forces' calendar only says "se lokal annonsering". Every past concert
  stays listed, by year. The site rebuilds nightly, so a concert turns past
  by itself the day after.
- **Ensembles** are a collection shown as sections of the Om AMK page rather
  than pages of their own: most have only a sentence or two. A concert can
  name the ensemble that plays.
- **History** is a timeline list on the history page, in the editors'
  order, rather than a collection: it is read as one story.
- **Contact** is the association's shared email address only, set once in
  the site settings; board members' names and own addresses are not
  published.
- **Joining** embeds the Google Form. The CMS accepts only the form's public
  `/forms/d/e/…/viewform` link, since editor links and `forms.gle` short
  links can't be embedded; the page also links to the form for browsers
  that block the embed.
