// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/page.{type Page}
import amks_vanner_website/route.{type Route}
import amks_vanner_website/view/document.{type Meta, Meta}
import gleam/option
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// VIEW ------------------------------------------------------------------------

/// A page's title and its Markdown body.
///
pub fn view(page: Page) -> List(Element(a)) {
  [
    html.h1([attribute.class("mb-8 text-h1 font-bold")], [html.text(page.title)]),
    document.prose([], page.body),
  ]
}

pub fn meta(page: Page, route: Route) -> Meta {
  Meta(title: page.title, description: option.unwrap(page.summary, ""), route:)
}
