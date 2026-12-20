// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/page.{type Event, type History}
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/document
import gleam/list
import gleam/option.{None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// VIEW ------------------------------------------------------------------------

/// The introduction and a timeline, in the order the editors wrote it.
///
pub fn view(site: Site, history: History) -> List(Element(a)) {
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
