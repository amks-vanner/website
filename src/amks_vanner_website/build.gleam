// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/page.{type Pages}
import amks_vanner_website/error.{type Error}
import amks_vanner_website/meta/sitemap
import amks_vanner_website/route.{type Route}
import amks_vanner_website/site.{type Site}
import amks_vanner_website/tailwind
import amks_vanner_website/view/document
import amks_vanner_website/view/page as page_view
import filepath
import gleam/list
import gleam/result
import lustre/element.{type Element}
import simplifile

// MAIN ------------------------------------------------------------------------

/// Read `content/`, render every page into `dist/`, copy `assets/`, and
/// compile the stylesheet.
///
pub fn main() -> Result(Nil, Error) {
  let site = site.from_environment()
  use pages <- result.try(page.load(filepath.join("content", "pages")))
  run(site, pages, "dist")
}

pub fn run(site: Site, pages: Pages, out: String) -> Result(Nil, Error) {
  use _ <- result.try(clear(out))
  use _ <- result.try(
    simplifile.copy_directory("assets", out)
    |> result.map_error(error.AssetsCouldNotBeCopied),
  )
  let rendered = render(site, pages)
  use _ <- result.try(
    list.try_each(rendered, fn(page) {
      let #(route, html) = page
      write_html(filepath.join(out, route.file(route)), html)
    }),
  )
  use _ <- result.try(write_html(
    filepath.join(out, "404.html"),
    document.not_found(site),
  ))
  use _ <- result.try(write(
    filepath.join(out, "sitemap.xml"),
    sitemap.from_routes(site, list.map(rendered, fn(page) { page.0 })),
  ))
  use _ <- result.try(write(
    filepath.join(out, "robots.txt"),
    sitemap.robots(site),
  ))

  tailwind.run(input: "src/app.css", output: filepath.join(out, "css/site.css"))
}

/// Remove the previous build, so a page whose content was deleted is not
/// published again. A missing folder is fine.
///
fn clear(out: String) -> Result(Nil, Error) {
  case simplifile.delete(out) {
    Ok(Nil) | Error(simplifile.Enoent) -> Ok(Nil)
    Error(reason) -> Error(error.OutputCouldNotBeCleared(out, reason))
  }
}

fn write_html(path: String, html: Element(a)) -> Result(Nil, Error) {
  write(path, element.to_document_string(html))
}

fn write(path: String, contents: String) -> Result(Nil, Error) {
  simplifile.create_directory_all(filepath.directory_name(path))
  |> result.try(fn(_) { simplifile.write(path, contents) })
  |> result.map_error(error.OutputCouldNotBeWritten(path, _))
}

// PAGES -----------------------------------------------------------------------

fn render(site: Site, pages: Pages) -> List(#(Route, Element(Nil))) {
  [
    #(
      route.Home,
      document.view(
        site,
        page_view.meta(pages.home, route.Home),
        page_view.view(pages.home),
      ),
    ),
  ]
}
