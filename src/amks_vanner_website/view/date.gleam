// IMPORTS ---------------------------------------------------------------------

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import gleam/time/calendar.{type Date, type TimeOfDay}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// CONVERSIONS -----------------------------------------------------------------

/// "lördag 14 mars 2027".
///
pub fn to_human_readable(date: Date) -> String {
  weekday(date)
  <> " "
  <> int.to_string(date.day)
  <> " "
  <> month(date.month)
  <> " "
  <> int.to_string(date.year)
}

/// "15.00", the Swedish way of writing a time.
///
pub fn time_to_human_readable(time: TimeOfDay) -> String {
  pad(time.hours) <> "." <> pad(time.minutes)
}

pub fn to_iso8601(date: Date) -> String {
  int.to_string(date.year)
  <> "-"
  <> pad(calendar.month_to_int(date.month))
  <> "-"
  <> pad(date.day)
}

/// The Swedish name of the day of the week, by Sakamoto's method.
///
pub fn weekday(date: Date) -> String {
  let month = calendar.month_to_int(date.month)
  let offsets = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
  let year = case month < 3 {
    True -> date.year - 1
    False -> date.year
  }
  let offset = list.drop(offsets, month - 1) |> list.first |> result.unwrap(0)
  let day =
    { year + year / 4 - year / 100 + year / 400 + offset + date.day } % 7
  case day {
    0 -> "söndag"
    1 -> "måndag"
    2 -> "tisdag"
    3 -> "onsdag"
    4 -> "torsdag"
    5 -> "fredag"
    _ -> "lördag"
  }
}

fn month(month: calendar.Month) -> String {
  case month {
    calendar.January -> "januari"
    calendar.February -> "februari"
    calendar.March -> "mars"
    calendar.April -> "april"
    calendar.May -> "maj"
    calendar.June -> "juni"
    calendar.July -> "juli"
    calendar.August -> "augusti"
    calendar.September -> "september"
    calendar.October -> "oktober"
    calendar.November -> "november"
    calendar.December -> "december"
  }
}

fn pad(number: Int) -> String {
  string.pad_start(int.to_string(number), 2, "0")
}

// VIEW ------------------------------------------------------------------------

/// "lördag 14 mars 2027 kl. 15.00", or without the time when it isn't known.
///
pub fn view(date: Date, time: Option(TimeOfDay)) -> Element(a) {
  let #(datetime, text) = case time {
    None -> #(to_iso8601(date), to_human_readable(date))
    Some(time) -> #(
      to_iso8601(date) <> "T" <> pad(time.hours) <> ":" <> pad(time.minutes),
      to_human_readable(date) <> " kl. " <> time_to_human_readable(time),
    )
  }
  html.time([attribute.attribute("datetime", datetime)], [html.text(text)])
}
