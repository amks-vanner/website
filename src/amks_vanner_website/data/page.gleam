// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/error.{type Error}
import filepath
import gleam/dict.{type Dict}
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import mork
import simplifile
import tom.{type Toml}

// TYPES -----------------------------------------------------------------------

/// A page written in `content/pages/<name>.md`: TOML front matter between two
/// `+++` lines, which is what Sveltia CMS writes with
/// `format: toml-frontmatter`, followed by a Markdown body.
///
pub type Page {
  Page(
    title: String,
    /// One or two sentences for search engines and link previews.
    summary: Option(String),
    /// HTML rendered from the Markdown body.
    body: String,
  )
}

/// The site's pages.
///
pub type Pages {
  Pages(home: Page)
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(directory: String) -> Result(Pages, Error) {
  use home <- result.try(read(filepath.join(directory, "home.md")))
  Ok(Pages(home:))
}

pub fn read(path: String) -> Result(Page, Error) {
  use source <- result.try(
    simplifile.read(path)
    |> result.map_error(error.ContentCouldNotBeRead(path, _)),
  )
  parse(path, source)
}

pub fn parse(path: String, source: String) -> Result(Page, Error) {
  use #(front_matter, body) <- result.try(split(path, source))
  use fields <- result.try(
    tom.parse(front_matter)
    |> result.map_error(error.ContentInvalidFrontMatter(path, _)),
  )
  use title <- result.try(string_field(path, fields, "title"))
  use summary <- result.try(optional_string_field(path, fields, "summary"))

  Ok(Page(title:, summary:, body: markdown_to_html(string.trim(body))))
}

fn split(path: String, source: String) -> Result(#(String, String), Error) {
  case string.replace(source, "\r\n", "\n") {
    "+++\n+++" <> body -> Ok(#("", body))
    "+++\n" <> rest ->
      string.split_once(rest, "\n+++")
      |> result.replace_error(error.ContentMissingFrontMatter(path))
    _ -> Error(error.ContentMissingFrontMatter(path))
  }
}

// FIELDS ----------------------------------------------------------------------

/// A required text field. An empty string counts as missing, because the CMS
/// writes one when an editor clears a field.
///
fn string_field(
  path: String,
  fields: Dict(String, Toml),
  field: String,
) -> Result(String, Error) {
  use value <- result.try(optional_string_field(path, fields, field))
  option.to_result(value, error.ContentMissingField(path, field))
}

fn optional_string_field(
  path: String,
  fields: Dict(String, Toml),
  field: String,
) -> Result(Option(String), Error) {
  case tom.get_string(fields, [field]) {
    Ok(value) ->
      case string.trim(value) {
        "" -> Ok(None)
        value -> Ok(Some(value))
      }
    Error(tom.NotFound(_)) -> Ok(None)
    Error(tom.WrongType(..)) ->
      Error(error.ContentInvalidField(path, field, "text"))
  }
}

// CONVERSIONS -----------------------------------------------------------------

fn markdown_to_html(markdown: String) -> String {
  mork.configure()
  |> mork.tables(True)
  |> mork.parse_with_options(markdown)
  |> mork.to_html
}
