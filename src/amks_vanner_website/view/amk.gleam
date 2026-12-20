// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/ensemble.{type Ensemble}
import amks_vanner_website/data/page.{type Amk, type History}
import amks_vanner_website/route
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/document
import gleam/list
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// VIEW ------------------------------------------------------------------------

/// The page about the band: the introduction, a link to its history, and its
/// ensembles as one list under a heading from the CMS.
///
pub fn view(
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
