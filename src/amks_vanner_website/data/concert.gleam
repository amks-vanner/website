// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/entry.{type Image}
import amks_vanner_website/error.{type Error}
import gleam/bool
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/result
import gleam/string
import gleam/time/calendar.{type Date, type TimeOfDay}

// TYPES -----------------------------------------------------------------------

/// A concert, written in `content/concerts/YYYY-MM-DD-name.md`.
///
pub type Concert {
  Concert(
    /// The file name without `.md`, which is also the concert's address.
    slug: String,
    title: String,
    /// One or two sentences for the concert list and link previews.
    summary: Option(String),
    date: Date,
    /// Missing when the time was never published, as for some old concerts.
    time: Option(TimeOfDay),
    venue: String,
    /// The slug of the ensemble that plays, from `content/ensembles/`.
    ensemble: Option(String),
    /// Tickets or more information elsewhere, often on forsvarsmakten.se.
    link: Option(String),
    image: Option(Image),
    /// HTML rendered from the Markdown body.
    body: String,
  )
}

pub type Status {
  Upcoming
  Past
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(directory: String) -> Result(List(Concert), Error) {
  use entries <- result.try(entry.read_collection(directory))
  use #(slug, source) <- list.try_map(entries)
  use <- bool.guard(
    !starts_with_date(slug),
    Error(error.ContentConcertNameWithoutDate(source.path)),
  )

  use title <- result.try(entry.string(source, "title"))
  use summary <- result.try(entry.optional_string(source, "summary"))
  use #(date, time) <- result.try(entry.date_with_optional_time(source, "start"))
  use venue <- result.try(entry.string(source, "venue"))
  use ensemble <- result.try(entry.optional_string(source, "ensemble"))
  use link <- result.try(entry.optional_url(source, "link"))
  use image <- result.try(entry.optional_image(source))

  Ok(Concert(
    slug:,
    title:,
    summary:,
    date:,
    time:,
    venue:,
    ensemble:,
    link:,
    image:,
    body: entry.body_to_html(source),
  ))
}

/// `YYYY-MM-DD-`, as the CMS names concert files, so the folder sorts by
/// date and two concerts with the same title get different addresses.
///
fn starts_with_date(slug: String) -> Bool {
  case string.split(slug, "-") {
    [year, month, day, _, ..] ->
      list.all([#(year, 4), #(month, 2), #(day, 2)], fn(part) {
        string.length(part.0) == part.1 && result.is_ok(int.parse(part.0))
      })
    _ -> False
  }
}

// QUERIES ---------------------------------------------------------------------

/// A concert stays upcoming through its day.
///
pub fn status(concert: Concert, today: Date) -> Status {
  case calendar.naive_date_compare(concert.date, today) {
    order.Lt -> Past
    order.Eq | order.Gt -> Upcoming
  }
}

/// Upcoming concerts, soonest first.
///
pub fn upcoming(concerts: List(Concert), today: Date) -> List(Concert) {
  concerts
  |> list.filter(fn(concert) { status(concert, today) == Upcoming })
  |> list.sort(compare)
}

/// Past concerts, most recent first.
///
pub fn past(concerts: List(Concert), today: Date) -> List(Concert) {
  concerts
  |> list.filter(fn(concert) { status(concert, today) == Past })
  |> list.sort(fn(a, b) { order.negate(compare(a, b)) })
}

/// Concerts grouped by year, in the order given.
///
pub fn by_year(concerts: List(Concert)) -> List(#(Int, List(Concert))) {
  concerts
  |> list.chunk(fn(concert) { concert.date.year })
  |> list.filter_map(fn(group) {
    case group {
      [first, ..] -> Ok(#(first.date.year, group))
      [] -> Error(Nil)
    }
  })
}

fn compare(a: Concert, b: Concert) -> order.Order {
  use <- order.lazy_break_tie(calendar.naive_date_compare(a.date, b.date))
  // On the same day, a concert without a known time comes first.
  case a.time, b.time {
    None, None -> order.Eq
    None, Some(_) -> order.Lt
    Some(_), None -> order.Gt
    Some(a_time), Some(b_time) ->
      order.break_tie(
        int.compare(a_time.hours, b_time.hours),
        int.compare(a_time.minutes, b_time.minutes),
      )
  }
}
