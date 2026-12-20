// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/page.{type Association}
import amks_vanner_website/data/settings.{type Settings}
import amks_vanner_website/route
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/document
import gleam/option.{None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// VIEW ------------------------------------------------------------------------

/// The CMS text about the association, its statutes, and how to reach the
/// board: the shared address only, never board members' own.
///
pub fn view(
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
