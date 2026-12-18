import amks_vanner_website/route
import amks_vanner_website/site
import gleam/option.{None}

pub fn href_includes_base_path_test() {
  let site =
    site.new(url: "https://example.org/website/", analytics_token: None)
  assert route.href(site, route.Home) == "/website/"
  assert route.url(site, route.Home) == "https://example.org/website/"
  assert route.asset(site, "/css/site.css") == "/website/css/site.css"
  assert route.asset_url(site, "/favicon.svg")
    == "https://example.org/website/favicon.svg"
}

pub fn root_site_has_no_base_path_test() {
  let site = site.new(url: "https://example.org", analytics_token: None)
  assert route.href(site, route.Home) == "/"
}

pub fn file_test() {
  assert route.file(route.Home) == "index.html"
}
