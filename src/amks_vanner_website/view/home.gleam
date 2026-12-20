// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/concert.{type Concert}
import amks_vanner_website/data/ensemble.{type Ensemble}
import amks_vanner_website/data/page.{type Home}
import amks_vanner_website/route
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/concert as concert_view
import amks_vanner_website/view/document.{type Meta}
import gleam/list
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// VIEW ------------------------------------------------------------------------

/// The welcome text, the next three concerts, and the invitation to join.
///
pub fn view(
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

pub fn meta(home: Home) -> Meta {
  document.meta(home.title, home.summary, route.Home)
}
