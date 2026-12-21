// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/error.{type Error}
import filepath
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import gleam/time/calendar.{type Date, type TimeOfDay}
import mork
import simplifile
import tom.{type Toml}

// TYPES -----------------------------------------------------------------------

/// One content file: TOML fields and, for Markdown files, a Markdown body.
/// Sveltia CMS writes Markdown entries with `format: toml-frontmatter`, which
/// puts the fields between two `+++` lines.
///
pub type Entry {
  Entry(path: String, fields: Dict(String, Toml), body: String)
}

/// A picture uploaded through the CMS, with the text a screen reader reads
/// in its place.
///
pub type Image {
  Image(src: String, alt: String)
}

// CONSTRUCTORS ----------------------------------------------------------------

/// Read a Markdown file with TOML front matter.
///
pub fn read(path: String) -> Result(Entry, Error) {
  use source <- result.try(
    simplifile.read(path)
    |> result.map_error(error.ContentCouldNotBeRead(path, _)),
  )

  parse(path, source)
}

pub fn parse(path: String, source: String) -> Result(Entry, Error) {
  use #(front_matter, body) <- result.try(split(path, source))
  use fields <- result.try(
    tom.parse(front_matter)
    |> result.map_error(error.ContentInvalidFrontMatter(path, _)),
  )

  Ok(Entry(path:, fields:, body: string.trim(body)))
}

/// Read a plain TOML data file, such as the site settings. The entry has no
/// body.
///
pub fn read_data(path: String) -> Result(Entry, Error) {
  use source <- result.try(
    simplifile.read(path)
    |> result.map_error(error.ContentCouldNotBeRead(path, _)),
  )
  use fields <- result.try(
    tom.parse(source)
    |> result.map_error(error.ContentInvalidToml(path, _)),
  )

  Ok(Entry(path:, fields:, body: ""))
}

/// Read every `.md` file in a collection folder, sorted by name, each with
/// its slug: the file name without `.md`. Any other file is an error rather
/// than silently left off the site. Hidden files are ignored.
///
pub fn read_collection(
  directory: String,
) -> Result(List(#(String, Entry)), Error) {
  use files <- result.try(
    simplifile.read_directory(directory)
    |> result.map_error(error.ContentCouldNotBeListed(directory, _)),
  )

  files
  |> list.filter(fn(file) { !string.starts_with(file, ".") })
  |> list.sort(string.compare)
  |> list.try_map(fn(file) {
    let path = filepath.join(directory, file)
    case string.ends_with(file, ".md") {
      False -> Error(error.ContentUnexpectedFile(path))
      True -> {
        use entry <- result.try(read(path))
        Ok(#(string.drop_end(file, 3), entry))
      }
    }
  })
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
pub fn string(entry: Entry, field: String) -> Result(String, Error) {
  required(entry, field, optional_string(entry, field))
}

pub fn optional_string(
  entry: Entry,
  field: String,
) -> Result(Option(String), Error) {
  use value <- result.map(
    optional(entry, field, "text", fn(toml) {
      case toml {
        tom.String(value) -> Ok(value)
        _ -> Error(Nil)
      }
    }),
  )
  case option.map(value, string.trim) {
    Some("") -> None
    trimmed -> trimmed
  }
}

/// An optional web address. It must start with `https://` or `http://`, so a
/// typo like `www.example.se` doesn't become a broken relative link.
///
pub fn optional_url(
  entry: Entry,
  field: String,
) -> Result(Option(String), Error) {
  use value <- result.try(optional_string(entry, field))
  case value {
    None -> Ok(None)
    Some(url) ->
      case
        string.starts_with(url, "https://")
        || string.starts_with(url, "http://")
      {
        True -> Ok(Some(url))
        False ->
          Error(error.ContentInvalidField(
            entry.path,
            field,
            "a full address starting with https://",
          ))
      }
  }
}

/// An optional whole number.
///
pub fn optional_int(entry: Entry, field: String) -> Result(Option(Int), Error) {
  optional(entry, field, "a whole number", fn(toml) {
    case toml {
      tom.Int(value) -> Ok(value)
      _ -> Error(Nil)
    }
  })
}

/// A date with an optional time: a TOML date-time, or a bare date when the
/// time isn't known, such as for an old concert.
///
pub fn date_with_optional_time(
  entry: Entry,
  field: String,
) -> Result(#(Date, Option(TimeOfDay)), Error) {
  required(
    entry,
    field,
    optional(entry, field, "a date, with or without a time", fn(toml) {
      case toml {
        tom.DateTime(date:, time:, ..) -> Ok(#(date, Some(time)))
        tom.Date(date) -> Ok(#(date, None))
        _ -> Error(Nil)
      }
    }),
  )
}

/// A list of tables, such as `[[events]]`, each read as its own entry. The
/// entries' paths name their position, so errors point at the right item.
///
pub fn tables(entry: Entry, field: String) -> Result(List(Entry), Error) {
  use tables <- result.map(
    optional(entry, field, "a list of items", fn(toml) {
      case toml {
        tom.ArrayOfTables(tables) -> Ok(tables)
        // The same list written inline: `field = [{ … }, { … }]`.
        tom.Array(values) ->
          list.try_map(values, fn(value) {
            case value {
              tom.InlineTable(fields) | tom.Table(fields) -> Ok(fields)
              _ -> Error(Nil)
            }
          })
        _ -> Error(Nil)
      }
    }),
  )
  tables
  |> option.unwrap([])
  |> list.index_map(fn(fields, index) {
    let path =
      entry.path <> " (" <> field <> " #" <> int.to_string(index + 1) <> ")"
    Entry(path:, fields:, body: "")
  })
}

/// An optional picture in `image`, with its description in `image_alt`. A
/// picture without a description is an error: a screen reader would have
/// nothing to read.
///
pub fn optional_image(entry: Entry) -> Result(Option(Image), Error) {
  use src <- result.try(optional_string(entry, "image"))
  case src {
    None -> Ok(None)
    Some(src) -> {
      use alt <- result.try(string(entry, "image_alt"))
      Ok(Some(Image(src:, alt:)))
    }
  }
}

/// A field that may be left out. `decode` reads its value, failing when the
/// value is of the wrong type; `expected` names the right type in the error.
///
fn optional(
  entry: Entry,
  field: String,
  expected: String,
  decode: fn(Toml) -> Result(a, Nil),
) -> Result(Option(a), Error) {
  let invalid = error.ContentInvalidField(entry.path, field, expected)
  case tom.get(entry.fields, [field]) {
    Error(tom.NotFound(_)) -> Ok(None)
    Error(tom.WrongType(..)) -> Error(invalid)
    Ok(value) ->
      decode(value)
      |> result.map(Some)
      |> result.replace_error(invalid)
  }
}

fn required(
  entry: Entry,
  field: String,
  value: Result(Option(a), Error),
) -> Result(a, Error) {
  use value <- result.try(value)
  option.to_result(value, error.ContentMissingField(entry.path, field))
}

// CONVERSIONS -----------------------------------------------------------------

/// The body rendered from Markdown to HTML.
///
pub fn body_to_html(entry: Entry) -> String {
  markdown_to_html(entry.body)
}

/// Markdown from a field rendered to HTML, the same way as a body.
///
pub fn markdown_to_html(markdown: String) -> String {
  mork.configure()
  |> mork.tables(True)
  |> mork.parse_with_options(markdown)
  |> mork.to_html
}
