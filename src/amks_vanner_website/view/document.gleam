// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/route.{type Route}
import amks_vanner_website/site.{type Site}
import gleam/option.{type Option, None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// TYPES -----------------------------------------------------------------------

pub type Meta {
  Meta(title: String, description: String, route: Route)
}

// CONSTANTS -------------------------------------------------------------------

pub const site_name = "AMKS Vänner"

// VIEW ------------------------------------------------------------------------

/// A complete HTML page: head metadata, header, the given body, and footer.
///
pub fn view(site: Site, meta: Meta, body: List(Element(a))) -> Element(a) {
  html.html([attribute.lang("sv")], [
    head(site, meta),
    layout(site, body),
  ])
}

/// The page the host serves for any missing path (`404.html`, see
/// `wrangler.jsonc`). Every link in it is absolute, since it is served at
/// whatever path was missing.
///
pub fn not_found(site: Site) -> Element(a) {
  html.html([attribute.lang("sv")], [
    html.head([], [
      html.meta([attribute.charset("utf-8")]),
      html.meta([
        attribute.name("viewport"),
        attribute.content("width=device-width, initial-scale=1"),
      ]),
      html.title([], "Sidan finns inte – " <> site_name),
      html.meta([attribute.name("robots"), attribute.content("noindex")]),
      stylesheet(site),
      analytics(site.analytics_token),
    ]),
    layout(site, [
      html.h1([attribute.class("mb-4 text-h1 font-bold")], [
        html.text("Sidan finns inte"),
      ]),
      html.p([attribute.class("mb-6")], [
        html.text("Sidan du letar efter finns inte, eller har flyttat."),
      ]),
      html.a(
        [
          attribute.href(route.href(site, route.Home)),
          attribute.class("text-primary underline"),
        ],
        [html.text("Till startsidan")],
      ),
    ]),
  ])
}

/// Markdown rendered to HTML, styled by the `prose` utility.
///
pub fn prose(
  attributes: List(attribute.Attribute(a)),
  html: String,
) -> Element(a) {
  element.unsafe_raw_html(
    "",
    "div",
    [attribute.class("prose"), ..attributes],
    html,
  )
}

/// The page title shown in the browser tab and in link previews.
///
pub fn full_title(meta: Meta) -> String {
  case meta.route {
    route.Home -> site_name
  }
}

// HEAD ------------------------------------------------------------------------

fn head(site: Site, meta: Meta) -> Element(a) {
  let title = full_title(meta)

  html.head([], [
    html.meta([attribute.charset("utf-8")]),
    html.meta([
      attribute.name("viewport"),
      attribute.content("width=device-width, initial-scale=1"),
    ]),
    html.title([], title),
    html.meta([
      attribute.name("description"),
      attribute.content(meta.description),
    ]),
    html.link([
      attribute.rel("canonical"),
      attribute.href(route.url(site, meta.route)),
    ]),
    property("og:site_name", site_name),
    property("og:title", title),
    property("og:description", meta.description),
    property("og:url", route.url(site, meta.route)),
    property("og:type", "website"),
    property("og:locale", "sv_SE"),
    stylesheet(site),
    analytics(site.analytics_token),
  ])
}

fn stylesheet(site: Site) -> Element(a) {
  html.link([
    attribute.rel("stylesheet"),
    attribute.href(route.asset(site, "/css/site.css")),
  ])
}

fn property(name: String, content: String) -> Element(a) {
  html.meta([attribute.attribute("property", name), attribute.content(content)])
}

/// Cloudflare Web Analytics: cookie-free, so no consent banner is needed.
///
fn analytics(token: Option(String)) -> Element(a) {
  case token {
    None -> element.none()
    Some(token) ->
      html.script(
        [
          attribute.attribute("defer", ""),
          attribute.src("https://static.cloudflareinsights.com/beacon.min.js"),
          attribute.attribute(
            "data-cf-beacon",
            "{\"token\": \"" <> token <> "\"}",
          ),
        ],
        "",
      )
  }
}

// BODY ------------------------------------------------------------------------

fn layout(site: Site, body: List(Element(a))) -> Element(a) {
  html.body([attribute.class("flex min-h-screen flex-col")], [
    skip_link(),
    header(site),
    html.main(
      [
        attribute.id("main"),
        attribute.class("mx-auto w-full max-w-3xl flex-1 px-4 py-12"),
      ],
      body,
    ),
    footer(),
  ])
}

fn skip_link() -> Element(a) {
  html.a(
    [
      attribute.href("#main"),
      attribute.class(
        "sr-only focus:not-sr-only focus:absolute focus:top-2 focus:left-2 focus:rounded-sm focus:bg-primary focus:px-4 focus:py-2 focus:text-primary-content",
      ),
    ],
    [html.text("Hoppa till innehållet")],
  )
}

fn header(site: Site) -> Element(a) {
  html.header([attribute.class("border-b border-base-300")], [
    html.div([attribute.class("mx-auto max-w-3xl px-4 py-4")], [
      html.a(
        [
          attribute.href(route.href(site, route.Home)),
          attribute.class("font-display text-h3 font-bold"),
        ],
        [html.text(site_name)],
      ),
    ]),
  ])
}

fn footer() -> Element(a) {
  html.footer([attribute.class("border-t border-base-300")], [
    html.p(
      [attribute.class("mx-auto max-w-3xl px-4 py-6 text-small text-muted")],
      [html.text(site_name)],
    ),
  ])
}
