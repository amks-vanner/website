// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/content.{type Content}
import amks_vanner_website/data/page.{type Page}
import amks_vanner_website/error.{type Error}
import amks_vanner_website/meta/sitemap
import amks_vanner_website/route.{type Route}
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/amk
import amks_vanner_website/view/association
import amks_vanner_website/view/concert as concert_view
import amks_vanner_website/view/document.{type Frame, Frame, MenuItem}
import amks_vanner_website/view/history
import amks_vanner_website/view/home
import amks_vanner_website/view/join
import filepath
import gleam/list
import gleam/result
import lustre/element.{type Element}
import simplifile
import tailwind

// MAIN ------------------------------------------------------------------------

/// Read `content/`, render every page into `dist/`, copy `assets/`, and
/// compile the stylesheet.
///
pub fn main() -> Result(Nil, Error) {
  let site = site.from_environment()
  use content <- result.try(content.load("content"))
  run(site, content, "dist")
}

pub fn run(site: Site, content: Content, out: String) -> Result(Nil, Error) {
  let frame = frame(content)
  use _ <- result.try(clear(out))
  use _ <- result.try(
    simplifile.copy_directory("assets", out)
    |> result.map_error(error.AssetsCouldNotBeCopied),
  )
  let rendered = render(site, frame, content)
  use _ <- result.try(
    list.try_each(rendered, fn(page) {
      let #(route, html) = page
      write_html(filepath.join(out, route.file(route)), html)
    }),
  )
  use _ <- result.try(write_html(
    filepath.join(out, "404.html"),
    document.not_found(site, frame),
  ))
  use _ <- result.try(write(
    filepath.join(out, "sitemap.xml"),
    sitemap.from_routes(site, list.map(rendered, fn(page) { page.0 })),
  ))
  use _ <- result.try(write(
    filepath.join(out, "robots.txt"),
    sitemap.robots(site),
  ))

  // glailglind downloads the Tailwind version pinned in `gleam.toml` under
  // `[tools.tailwind]` on first use.
  tailwind.install_and_run([
    "--input=src/app.css",
    "--output=" <> filepath.join(out, "css/site.css"),
    "--minify",
  ])
  |> result.replace(Nil)
  |> result.map_error(error.StylesCouldNotBeBuilt)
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

fn frame(content: Content) -> Frame {
  let pages = content.pages
  Frame(
    menu: [
      MenuItem(route.Concerts, pages.concerts.menu_title),
      MenuItem(route.Amk, pages.amk.page.menu_title),
      MenuItem(route.History, pages.history.page.menu_title),
      MenuItem(route.Association, pages.association.page.menu_title),
      MenuItem(route.Join, pages.join.page.menu_title),
    ],
    settings: content.settings,
  )
}

fn render(
  site: Site,
  frame: Frame,
  content: Content,
) -> List(#(Route, Element(Nil))) {
  let pages = content.pages
  let page = fn(route, meta, body) {
    #(route, document.view(site, frame, meta, body))
  }
  let menu_page = fn(route, page: Page, body) {
    #(route, document.view(site, frame, document.page_meta(page, route), body))
  }

  [
    page(
      route.Home,
      home.meta(pages.home),
      home.view(site, pages.home, content.concerts, content.ensembles),
    ),
    menu_page(
      route.Concerts,
      pages.concerts,
      concert_view.list_view(
        site,
        pages.concerts,
        content.concerts,
        content.ensembles,
      ),
    ),
    menu_page(
      route.Amk,
      pages.amk.page,
      amk.view(site, pages.amk, pages.history, content.ensembles),
    ),
    menu_page(
      route.History,
      pages.history.page,
      history.view(site, pages.history),
    ),
    menu_page(
      route.Association,
      pages.association.page,
      association.view(site, pages.association, content.settings),
    ),
    menu_page(route.Join, pages.join.page, join.view(pages.join)),
    ..list.map(content.concerts, fn(concert) {
      page(
        route.Concert(concert.slug),
        concert_view.meta(concert),
        concert_view.view(site, concert, content.ensembles),
      )
    })
  ]
}
