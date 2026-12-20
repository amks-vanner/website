// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/page.{type Join}
import amks_vanner_website/view/document
import gleam/option.{None, Some}
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// VIEW ------------------------------------------------------------------------

/// The CMS text and the association's Google Form. The form is also linked,
/// for anyone whose browser blocks the embedded one.
///
pub fn view(join: Join) -> List(Element(a)) {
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
