// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/route.{type Route}
import amks_vanner_website/site.{type Site}
import gleam/list
import gleam/string

// CONSTRUCTORS ----------------------------------------------------------------

/// A sitemap listing every route. Written as plain strings rather than Lustre
/// elements, which would put the entries in the XHTML namespace.
///
pub fn from_routes(site: Site, routes: List(Route)) -> String {
  let urls =
    list.map(routes, fn(route) {
      "  <url><loc>" <> escape(route.url(site, route)) <> "</loc></url>\n"
    })

  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
  <> "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n"
  <> string.concat(urls)
  <> "</urlset>\n"
}

/// Points crawlers at the sitemap.
///
pub fn robots(site: Site) -> String {
  "User-agent: *\nAllow: /\n\nSitemap: " <> site.url <> "/sitemap.xml\n"
}

fn escape(text: String) -> String {
  text
  |> string.replace("&", "&amp;")
  |> string.replace("<", "&lt;")
  |> string.replace(">", "&gt;")
}
