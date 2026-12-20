// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/site.{type Site}
import gleam/string

// TYPES -----------------------------------------------------------------------

/// Every page on the site.
///
pub type Route {
  Home
  Concerts
  /// One concert, by its file name without `.md`: `2027-03-14-varkonsert`.
  Concert(slug: String)
  Amk
  History
  Association
  Join
}

// QUERIES ---------------------------------------------------------------------

/// The route's path from the site root, always starting and ending with `/`.
///
pub fn path(route: Route) -> String {
  case route {
    Home -> "/"
    Concerts -> "/konserter/"
    Concert(slug:) -> "/konserter/" <> slug <> "/"
    Amk -> "/om-amk/"
    History -> "/om-amk/historia/"
    Association -> "/foreningen/"
    Join -> "/bli-medlem/"
  }
}

/// A link to the route, for use in `href`. Includes the site's base path.
///
pub fn href(site: Site, route: Route) -> String {
  site.base_path <> path(route)
}

/// The route's absolute URL, for canonical links and the sitemap.
///
pub fn url(site: Site, route: Route) -> String {
  site.url <> path(route)
}

/// A link to a file in `assets/`, given its path from the site root.
///
pub fn asset(site: Site, path: String) -> String {
  site.base_path <> path
}

/// The absolute URL of a file in `assets/`, for link previews.
///
pub fn asset_url(site: Site, path: String) -> String {
  site.url <> path
}

/// Where the route's HTML is written, relative to the output folder.
///
pub fn file(route: Route) -> String {
  string.drop_start(path(route), 1) <> "index.html"
}
