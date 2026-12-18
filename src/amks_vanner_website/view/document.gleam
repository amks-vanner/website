// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/route.{type Route}
import amks_vanner_website/site.{type Site}
import gleam/list
import gleam/option.{type Option, None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// TYPES -----------------------------------------------------------------------

pub type Meta {
  Meta(title: String, description: String, route: Route)
}

// CONSTANTS -------------------------------------------------------------------

pub const site_name = "AMKs Vänner"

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
      icons_and_styles(site),
      analytics(site.analytics_token),
    ]),
    layout(site, [
      html.h1([attribute.class("mb-4 text-h1")], [
        html.text("Sidan finns inte"),
      ]),
      html.p([attribute.class("mb-6")], [
        html.text("Sidan du letar efter finns inte, eller har flyttat."),
      ]),
      html.a(
        [
          attribute.href(route.href(site, route.Home)),
          attribute.class("text-primary underline hover:text-primary-hover"),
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
    property(
      "og:image",
      route.asset_url(site, "/images/logo/amks-vanner-vapen.png"),
    ),
    icons_and_styles(site),
    analytics(site.analytics_token),
  ])
}

fn icons_and_styles(site: Site) -> Element(a) {
  element.fragment([
    html.link([
      attribute.rel("icon"),
      attribute.type_("image/svg+xml"),
      attribute.href(route.asset(site, "/favicon.svg")),
    ]),
    html.link([
      attribute.rel("apple-touch-icon"),
      attribute.href(route.asset(site, "/apple-touch-icon.png")),
    ]),
    html.link([
      attribute.rel("stylesheet"),
      attribute.href(route.asset(site, "/css/site.css")),
    ]),
    font_preloads(site),
  ])
}

/// Starts downloading the text font alongside the stylesheet, instead of
/// after it has been parsed, so the fallback font shows for as short a time
/// as possible. Only the `latin` subset: it covers Swedish, and every page
/// uses it.
///
fn font_preloads(site: Site) -> Element(a) {
  element.fragment(
    list.map(["libre-baskerville-latin"], fn(font) {
      html.link([
        attribute.rel("preload"),
        attribute.href(route.asset(site, "/fonts/" <> font <> ".woff2")),
        attribute.attribute("as", "font"),
        attribute.type_("font/woff2"),
        // Fonts are always fetched in CORS mode; without this the preloaded
        // copy isn't reused and the font downloads twice.
        attribute.attribute("crossorigin", ""),
      ])
    }),
  )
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

/// The red rule under the dark blue header echoes the red facings on the
/// band's dark blue tunic (graphical profile §02).
///
fn header(site: Site) -> Element(a) {
  html.header([attribute.class("border-b-4 border-primary bg-neutral")], [
    html.div([attribute.class("mx-auto max-w-3xl px-4 py-3")], [
      html.a(
        [
          attribute.href(route.href(site, route.Home)),
          attribute.class(
            "inline-flex items-center gap-3 text-h3 text-neutral-content",
          ),
        ],
        [logo(site), html.text(site_name)],
      ),
    ]),
  ])
}

/// Decorative: the site name always sits beside it.
///
fn logo(site: Site) -> Element(a) {
  html.img([
    attribute.src(route.asset(site, "/images/logo/amks-vanner-vapen.svg")),
    attribute.alt(""),
    attribute.width(38),
    attribute.height(44),
    attribute.class("h-11 w-auto"),
  ])
}

fn footer() -> Element(a) {
  html.footer([attribute.class("bg-neutral")], [
    html.p(
      [
        attribute.class(
          "mx-auto max-w-3xl px-4 py-6 text-small text-muted-inverse",
        ),
      ],
      [html.text(site_name)],
    ),
  ])
}
