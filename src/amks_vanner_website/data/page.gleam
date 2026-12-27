// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/entry.{type Entry, type Image}
import amks_vanner_website/error.{type Error}
import filepath
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

// TYPES -----------------------------------------------------------------------

/// A page in the menu, written in `content/pages/<name>.md`.
///
pub type Page {
  Page(
    title: String,
    /// The page's name in the menu, shorter than its title.
    menu_title: String,
    /// One or two sentences for search engines and link previews.
    summary: Option(String),
    /// HTML rendered from the Markdown body.
    body: String,
  )
}

/// The start page, with a box inviting visitors to join.
///
pub type Home {
  Home(title: String, summary: Option(String), body: String, join: Teaser)
}

/// A short invitation linking to another page.
///
/// Plain text, not Markdown: it sits on dark blue, where the red of links
/// would be too faint to read.
///
pub type Teaser {
  Teaser(heading: String, text: String, button: String)
}

/// The page about AMK, with a heading over the list of its ensembles.
///
pub type Amk {
  Amk(page: Page, ensembles_heading: String)
}

/// AMK's history: an introduction and a timeline, in the editors' order.
///
pub type History {
  History(page: Page, events: List(Event))
}

pub type Event {
  Event(
    /// Shown beside the timeline: `1982`, or a span like `1990-talet`.
    year: String,
    title: String,
    /// HTML rendered from Markdown.
    text: String,
    image: Option(Image),
  )
}

/// The page about AMK:s vänner.
///
pub type Association {
  Association(
    page: Page,
    /// The statutes as an uploaded file, linked from the page.
    statutes: Option(String),
  )
}

/// The page for joining, with the association's Google Form.
///
pub type Join {
  Join(
    page: Page,
    /// The form's address for embedding: `https://docs.google.com/forms/d/e/
    /// <id>/viewform?embedded=true`. Without one the page shows only its text.
    form_url: Option(String),
  )
}

/// The site's pages.
///
pub type Pages {
  Pages(
    home: Home,
    concerts: Page,
    amk: Amk,
    history: History,
    association: Association,
    join: Join,
  )
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(directory: String) -> Result(Pages, Error) {
  let read = fn(name) { entry.read(filepath.join(directory, name <> ".md")) }
  use home <- result.try(read("home") |> result.try(home))
  use concerts <- result.try(read("concerts") |> result.try(page))
  use amk <- result.try(read("amk") |> result.try(amk))
  use history <- result.try(read("history") |> result.try(history))
  use association <- result.try(read("association") |> result.try(association))
  use join <- result.try(read("join") |> result.try(join))

  Ok(Pages(home:, concerts:, amk:, history:, association:, join:))
}

pub fn page(entry: Entry) -> Result(Page, Error) {
  use title <- result.try(entry.string(entry, "title"))
  use menu_title <- result.try(entry.string(entry, "menu_title"))
  use summary <- result.try(entry.optional_string(entry, "summary"))

  Ok(Page(title:, menu_title:, summary:, body: entry.body_to_html(entry)))
}

pub fn home(entry: Entry) -> Result(Home, Error) {
  use title <- result.try(entry.string(entry, "title"))
  use summary <- result.try(entry.optional_string(entry, "summary"))
  use heading <- result.try(entry.string(entry, "join_heading"))
  use text <- result.try(entry.string(entry, "join_text"))
  use button <- result.try(entry.string(entry, "join_button"))

  Ok(Home(
    title:,
    summary:,
    body: entry.body_to_html(entry),
    join: Teaser(heading:, text:, button:),
  ))
}

pub fn amk(entry: Entry) -> Result(Amk, Error) {
  use page <- result.try(page(entry))
  use ensembles_heading <- result.try(entry.string(entry, "ensembles_heading"))

  Ok(Amk(page:, ensembles_heading:))
}

pub fn history(entry: Entry) -> Result(History, Error) {
  use page <- result.try(page(entry))
  use events <- result.try(entry.tables(entry, "events"))
  use events <- result.try(
    list.try_map(events, fn(event) {
      use year <- result.try(entry.string(event, "year"))
      use title <- result.try(entry.string(event, "title"))
      use text <- result.try(entry.optional_string(event, "text"))
      use image <- result.try(entry.optional_image(event))
      let text = entry.markdown_to_html(option.unwrap(text, ""))
      Ok(Event(year:, title:, text:, image:))
    }),
  )

  Ok(History(page:, events:))
}

pub fn association(entry: Entry) -> Result(Association, Error) {
  use page <- result.try(page(entry))
  use statutes <- result.try(entry.optional_string(entry, "statutes"))

  Ok(Association(page:, statutes:))
}

pub fn join(entry: Entry) -> Result(Join, Error) {
  use page <- result.try(page(entry))
  use form_url <- result.try(entry.optional_string(entry, "form_url"))
  use form_url <- result.try(case form_url {
    None -> Ok(None)
    Some(url) ->
      embed_url(url)
      |> result.map(Some)
      |> result.replace_error(error.ContentInvalidField(
        entry.path,
        "form_url",
        "the form's link from Google Forms, starting with "
          <> "https://docs.google.com/forms/d/e/ and ending in /viewform",
      ))
  })

  Ok(Join(page:, form_url:))
}

/// The address Google Forms serves for embedding, from the form's public
/// link. The editor's link (`/forms/d/<id>/edit`) and short `forms.gle`
/// links can't be embedded, so they are refused.
///
pub fn embed_url(url: String) -> Result(String, Nil) {
  let address = case string.split_once(url, "?") {
    Ok(#(address, _query)) -> address
    Error(Nil) -> url
  }
  case
    string.starts_with(address, "https://docs.google.com/forms/d/e/"),
    string.ends_with(address, "/viewform")
  {
    True, True -> Ok(address <> "?embedded=true")
    _, _ -> Error(Nil)
  }
}
