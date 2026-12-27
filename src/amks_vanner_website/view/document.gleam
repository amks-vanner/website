// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/entry.{type Image}
import amks_vanner_website/data/page.{type Page}
import amks_vanner_website/data/settings.{type Settings}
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

/// What every page shares: the menu and the contact details in the footer.
///
pub type Frame {
  Frame(menu: List(MenuItem), settings: Settings)
}

/// A page in the menu. Concert pages count as part of the concerts page.
///
pub type MenuItem {
  MenuItem(route: Route, label: String)
}

// CONSTANTS -------------------------------------------------------------------

pub const site_name = "AMK:s vänner"

// VIEW ------------------------------------------------------------------------

/// A complete HTML page: head metadata, header, the given body, and footer.
///
pub fn view(
  site: Site,
  frame: Frame,
  meta: Meta,
  body: List(Element(a)),
) -> Element(a) {
  html.html([attribute.lang("sv")], [
    head(site, meta),
    layout(site, frame, Some(meta.route), body),
  ])
}

/// The page the host serves for any missing path (`404.html`, see
/// `wrangler.jsonc`). Every link in it is absolute, since it is served at
/// whatever path was missing.
///
pub fn not_found(site: Site, frame: Frame) -> Element(a) {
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
    layout(site, frame, None, [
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
    route.Concerts
    | route.Concert(..)
    | route.Amk
    | route.History
    | route.Association
    | route.Join -> meta.title <> " – " <> site_name
  }
}

/// A page's metadata from its CMS title and summary.
///
pub fn meta(title: String, summary: Option(String), route: Route) -> Meta {
  Meta(title:, description: option.unwrap(summary, ""), route:)
}

/// The metadata of a page in the menu.
///
pub fn page_meta(page: Page, route: Route) -> Meta {
  meta(page.title, page.summary, route)
}

/// A picture uploaded through the CMS. Its path is from the site root, as the
/// CMS writes it, so it gets the site's base path.
///
pub fn image(site: Site, image: Image, class: String) -> Element(a) {
  html.img([
    attribute.src(route.asset(site, image.src)),
    attribute.alt(image.alt),
    attribute.attribute("loading", "lazy"),
    attribute.class(class),
  ])
}

/// A page's title and the introduction written in the CMS.
///
pub fn page_intro(title: String, body: String) -> Element(a) {
  html.div([attribute.class("mb-12")], [
    html.h1([attribute.class("mb-6 text-h1")], [html.text(title)]),
    prose([], body),
  ])
}

/// A link styled as the site's red button.
///
pub fn button(href: String, label: String) -> Element(a) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        "inline-block rounded-sm bg-primary px-5 py-3 text-label uppercase text-primary-content hover:bg-primary-hover",
      ),
    ],
    [html.text(label)],
  )
}

/// A text link in the site's red.
///
pub fn link(
  attributes: List(attribute.Attribute(a)),
  href: String,
  label: String,
) -> Element(a) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        "text-primary underline underline-offset-3 hover:text-primary-hover",
      ),
      ..attributes
    ],
    [html.text(label)],
  )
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
    // A shared link must show that AMK:s vänner is the sender, so the preview
    // carries the name with the arms (graphical profile §01, decision 0008).
    // The size is the image's own; change both together.
    property("og:image", route.asset_url(site, "/images/delningsbild.png")),
    property("og:image:width", "1200"),
    property("og:image:height", "630"),
    property("og:image:alt", "AMK:s vänners vapen med föreningens namn"),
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

fn layout(
  site: Site,
  frame: Frame,
  current: Option(Route),
  body: List(Element(a)),
) -> Element(a) {
  html.body([attribute.class("flex min-h-screen flex-col")], [
    skip_link(),
    header(site, frame.menu, current),
    html.main(
      [
        attribute.id("main"),
        attribute.class("mx-auto w-full max-w-3xl flex-1 px-4 py-12"),
      ],
      body,
    ),
    footer(frame.settings),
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
/// band's dark blue tunic (graphical profile §02). Links on the dark blue
/// get a silver focus ring: the red one is too faint there.
///
fn header(
  site: Site,
  menu: List(MenuItem),
  current: Option(Route),
) -> Element(a) {
  html.header([attribute.class("border-b-4 border-primary bg-neutral")], [
    html.div(
      [
        attribute.class(
          "mx-auto flex max-w-3xl flex-col gap-3 px-4 py-3 md:flex-row md:items-center md:justify-between",
        ),
      ],
      [
        html.a(
          [
            attribute.href(route.href(site, route.Home)),
            attribute.class(
              "inline-flex shrink-0 items-center gap-3 text-h3 whitespace-nowrap text-neutral-content focus-visible:outline-accent",
            ),
          ],
          [logo(site), html.text(site_name)],
        ),
        html.nav([attribute.aria_label("Huvudmeny")], [
          html.ul(
            [attribute.class("flex flex-wrap gap-x-4 gap-y-1")],
            list.map(menu, fn(item) { menu_link(site, item, current) }),
          ),
        ]),
      ],
    ),
  ])
}

fn menu_link(site: Site, item: MenuItem, current: Option(Route)) -> Element(a) {
  let state = case is_current(item.route, current) {
    True -> [
      attribute.attribute("aria-current", "page"),
      attribute.class("border-accent"),
    ]
    False -> [attribute.class("border-transparent")]
  }
  html.li([], [
    html.a(
      [
        attribute.href(route.href(site, item.route)),
        attribute.class(
          "inline-block border-b-2 py-1 text-label uppercase text-neutral-content hover:border-accent focus-visible:outline-accent",
        ),
        ..state
      ],
      [html.text(item.label)],
    ),
  ])
}

/// A concert's page belongs to the concerts menu item.
///
fn is_current(item: Route, current: Option(Route)) -> Bool {
  case current {
    None -> False
    Some(route.Concert(..)) -> item == route.Concerts
    Some(route.Home)
    | Some(route.Concerts)
    | Some(route.Amk)
    | Some(route.History)
    | Some(route.Association)
    | Some(route.Join) -> Some(item) == current
  }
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

fn footer(settings: Settings) -> Element(a) {
  let email =
    option.map(settings.email, fn(email) { #(email, "mailto:" <> email) })
  let links =
    [
      email,
      option.map(settings.facebook, fn(url) { #("Facebook", url) }),
      option.map(settings.instagram, fn(url) { #("Instagram", url) }),
    ]
    |> option.values

  html.footer([attribute.class("bg-neutral")], [
    html.div(
      [
        attribute.class(
          "mx-auto flex max-w-3xl flex-col gap-2 px-4 py-8 text-small text-muted-inverse md:flex-row md:justify-between",
        ),
      ],
      [
        html.p([], [html.text(site_name)]),
        html.ul(
          [attribute.class("flex flex-wrap gap-x-5 gap-y-2")],
          list.map(links, fn(link) {
            html.li([], [footer_link(link.1, link.0)])
          }),
        ),
      ],
    ),
  ])
}

fn footer_link(href: String, label: String) -> Element(a) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        "text-neutral-content underline underline-offset-3 hover:text-muted-inverse focus-visible:outline-accent",
      ),
    ],
    [html.text(label)],
  )
}
