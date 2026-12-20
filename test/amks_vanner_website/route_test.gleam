import amks_vanner_website/route
import amks_vanner_website/site
import gleam/option.{None}
import gleam/time/calendar.{Date}

fn site(url: String) -> site.Site {
  site.new(url:, analytics_token: None, today: Date(2027, calendar.January, 1))
}

pub fn href_includes_base_path_test() {
  let site = site("https://example.org/website/")
  assert route.href(site, route.Home) == "/website/"
  assert route.url(site, route.Home) == "https://example.org/website/"
  assert route.asset(site, "/css/site.css") == "/website/css/site.css"
  assert route.asset_url(site, "/favicon.svg")
    == "https://example.org/website/favicon.svg"
}

pub fn root_site_has_no_base_path_test() {
  assert route.href(site("https://example.org"), route.Home) == "/"
}

pub fn file_test() {
  assert route.file(route.Home) == "index.html"
  assert route.file(route.Concert("2027-03-14-varkonsert"))
    == "konserter/2027-03-14-varkonsert/index.html"
  assert route.file(route.History) == "om-amk/historia/index.html"
}
