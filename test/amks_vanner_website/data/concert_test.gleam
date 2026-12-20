import amks_vanner_website/data/concert.{type Concert, Concert}
import gleam/list
import gleam/option.{None}
import gleam/time/calendar.{Date}

fn concert(slug: String, date: calendar.Date) -> Concert {
  Concert(
    slug:,
    title: slug,
    summary: None,
    date:,
    time: None,
    venue: "Plats",
    ensemble: None,
    link: None,
    image: None,
    body: "",
  )
}

pub fn concert_is_upcoming_through_its_day_test() {
  let today = Date(2027, calendar.March, 14)
  let concerts = [
    concert("2027-03-13-a", Date(2027, calendar.March, 13)),
    concert("2027-03-20-c", Date(2027, calendar.March, 20)),
    concert("2027-03-14-b", Date(2027, calendar.March, 14)),
  ]
  assert list.map(concert.upcoming(concerts, today), fn(c) { c.slug })
    == ["2027-03-14-b", "2027-03-20-c"]
  assert list.map(concert.past(concerts, today), fn(c) { c.slug })
    == ["2027-03-13-a"]
}

pub fn by_year_test() {
  let concerts = [
    concert("b", Date(2026, calendar.May, 1)),
    concert("a", Date(2026, calendar.January, 1)),
    concert("c", Date(2025, calendar.May, 1)),
  ]
  let assert [#(2026, [_, _]), #(2025, [_])] = concert.by_year(concerts)
}
