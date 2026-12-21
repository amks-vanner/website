// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/concert.{type Concert}
import amks_vanner_website/data/ensemble.{type Ensemble}
import amks_vanner_website/data/page.{
  type Amk, type Association, type Event, type History, type Home, type Join,
}
import amks_vanner_website/data/settings.{type Settings}
import amks_vanner_website/route
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/concert as concert_view
import amks_vanner_website/view/document.{type Meta}
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// HOME ------------------------------------------------------------------------

/// The welcome text, the next three concerts, and the invitation to join.
///
pub fn home_view(
  site: Site,
  home: Home,
  concerts: List(Concert),
  ensembles: List(Ensemble),
) -> List(Element(a)) {
  [
    html.h1([attribute.class("mb-6 text-h1 md:text-display")], [
      html.text(home.title),
    ]),
    document.prose([attribute.class("mb-12")], home.body),
    case list.take(concert.upcoming(concerts, site.today), 3) {
      [] -> element.none()
      next ->
        html.section([attribute.class("mb-12")], [
          html.h2([attribute.class("mb-6 text-h2")], [
            html.text("Kommande konserter"),
          ]),
          html.div([attribute.class("mb-4")], [
            concert_view.cards(site, next, ensembles),
          ]),
          document.link([], route.href(site, route.Concerts), "Alla konserter"),
        ])
    },
    html.section([attribute.class("rounded-sm bg-neutral p-8")], [
      html.h2([attribute.class("mb-4 text-h2 text-neutral-content")], [
        html.text(home.join.heading),
      ]),
      html.p(
        [attribute.class("mb-6 max-w-(--container-prose) text-neutral-content")],
        [html.text(home.join.text)],
      ),
      document.button(route.href(site, route.Join), home.join.button),
    ]),
  ]
}

pub fn home_meta(home: Home) -> Meta {
  document.meta(home.title, home.summary, route.Home)
}

// AMK -------------------------------------------------------------------------

/// The page about the band: the introduction, a link to its history, and its
/// ensembles as one list under a heading from the CMS.
///
pub fn amk_view(
  site: Site,
  amk: Amk,
  history: History,
  ensembles: List(Ensemble),
) -> List(Element(a)) {
  [
    document.page_intro(amk.page.title, amk.page.body),
    html.p([attribute.class("mb-12")], [
      document.link([], route.href(site, route.History), history.page.title),
    ]),
    case ensembles {
      [] -> element.none()
      _ ->
        html.section([], [
          html.h2([attribute.class("mb-6 text-h2")], [
            html.text(amk.ensembles_heading),
          ]),
          html.ul(
            [
              attribute.class(
                "max-w-(--container-prose) divide-y divide-base-300 border-y border-base-300",
              ),
            ],
            list.map(ensembles, ensemble_view),
          ),
        ])
    },
  ]
}

/// Concert pages link to an ensemble by its slug, so each item keeps it as
/// an anchor.
///
fn ensemble_view(ensemble: Ensemble) -> Element(a) {
  html.li(
    [
      attribute.id(ensemble.slug),
      attribute.class(
        "flex scroll-mt-8 flex-col gap-1 py-4 md:flex-row md:gap-6",
      ),
    ],
    [
      html.span([attribute.class("font-bold md:w-48 md:shrink-0")], [
        html.text(ensemble.title),
      ]),
      document.prose([], ensemble.body),
    ],
  )
}

// HISTORY ---------------------------------------------------------------------

/// The introduction and a timeline, in the order the editors wrote it.
///
pub fn history_view(site: Site, history: History) -> List(Element(a)) {
  [
    document.page_intro(history.page.title, history.page.body),
    html.ol(
      [attribute.class("max-w-(--container-prose) border-l-2 border-primary")],
      list.map(history.events, event_view(site, _)),
    ),
  ]
}

/// The year sits above the heading rather than beside it, so long spans
/// like "1990-talet" fit on a phone. A red dot on the line marks each entry.
///
fn event_view(site: Site, event: Event) -> Element(a) {
  html.li([attribute.class("relative pb-10 pl-6 last:pb-0")], [
    html.span(
      [
        attribute.class(
          "absolute top-2 -left-2 size-3.5 rounded-full border-2 border-primary bg-base-100",
        ),
        attribute.attribute("aria-hidden", "true"),
      ],
      [],
    ),
    html.p([attribute.class("text-label uppercase text-muted")], [
      html.text(event.year),
    ]),
    html.h2([attribute.class("mb-2 text-h3")], [html.text(event.title)]),
    case event.image {
      Some(picture) -> document.image(site, picture, "mb-4 w-full rounded-sm")
      None -> element.none()
    },
    document.prose([], event.text),
  ])
}

// ASSOCIATION -----------------------------------------------------------------

/// The CMS text about the association, its statutes, and how to reach the
/// board: the shared address only, never board members' own.
///
pub fn association_view(
  site: Site,
  association: Association,
  settings: Settings,
) -> List(Element(a)) {
  [
    document.page_intro(association.page.title, association.page.body),
    case association.statutes {
      Some(path) ->
        html.section([attribute.class("mb-12")], [
          html.h2([attribute.class("mb-4 text-h2")], [html.text("Stadgar")]),
          document.link(
            [],
            route.asset(site, path),
            "Läs föreningens stadgar (PDF)",
          ),
        ])
      None -> element.none()
    },
    case settings.email {
      Some(email) ->
        html.section([], [
          html.h2([attribute.class("mb-4 text-h2")], [html.text("Kontakt")]),
          html.p([], [
            html.text("Styrelsen nås på "),
            document.link([], "mailto:" <> email, email),
            html.text("."),
          ]),
        ])
      None -> element.none()
    },
  ]
}

// JOIN ------------------------------------------------------------------------

/// The CMS text and the association's Google Form. The form is also linked,
/// for anyone whose browser blocks the embedded one.
///
pub fn join_view(join: Join) -> List(Element(a)) {
  [
    document.page_intro(join.page.title, join.page.body),
    case join.form_url {
      Some(url) ->
        html.section([], [
          html.iframe([
            attribute.src(url),
            attribute.title("Formulär för att bli medlem"),
            attribute.attribute("loading", "lazy"),
            attribute.class(
              "mb-4 h-screen w-full rounded-sm border border-base-300 bg-base-100",
            ),
          ]),
          html.p([], [
            document.link(
              [attribute.target("_blank"), attribute.rel("noopener")],
              string.replace(url, "?embedded=true", ""),
              "Öppna formuläret i en ny flik",
            ),
          ]),
        ])
      None -> element.none()
    },
  ]
}
