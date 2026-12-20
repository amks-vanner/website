// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/ensemble.{type Ensemble}
import amks_vanner_website/data/page.{type History, type Page}
import amks_vanner_website/route
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/document
import gleam/list
import gleam/option.{None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// VIEW ------------------------------------------------------------------------

/// The page about the band: the introduction, a link to its history, and a
/// section for each ensemble with a list of them first.
///
pub fn view(
  site: Site,
  page: Page,
  history: History,
  ensembles: List(Ensemble),
) -> List(Element(a)) {
  [
    document.page_intro(page.title, page.body),
    html.p([attribute.class("mb-12")], [
      document.link([], route.href(site, route.History), history.page.title),
    ]),
    case ensembles {
      [] -> element.none()
      _ ->
        html.section([], [
          html.h2([attribute.class("mb-6 text-h2")], [html.text("Ensembler")]),
          html.ul(
            [attribute.class("mb-12 flex flex-wrap gap-x-5 gap-y-2")],
            list.map(ensembles, fn(ensemble) {
              html.li([], [
                document.link([], "#" <> ensemble.slug, ensemble.title),
              ])
            }),
          ),
          element.fragment(list.map(ensembles, ensemble_view(site, _))),
        ])
    },
  ]
}

fn ensemble_view(site: Site, ensemble: Ensemble) -> Element(a) {
  html.section(
    [
      attribute.id(ensemble.slug),
      attribute.class("mb-12 scroll-mt-8 border-t border-base-300 pt-8"),
    ],
    [
      html.h3([attribute.class("mb-4 text-h2")], [html.text(ensemble.title)]),
      case ensemble.image {
        Some(picture) -> document.image(site, picture, "mb-6 w-full rounded-sm")
        None -> element.none()
      },
      document.prose([], ensemble.body),
    ],
  )
}
