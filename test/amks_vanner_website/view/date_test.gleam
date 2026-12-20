import amks_vanner_website/view/date
import gleam/option.{None, Some}
import gleam/time/calendar.{Date, TimeOfDay}
import lustre/element

pub fn weekday_test() {
  assert date.weekday(Date(2026, calendar.December, 20)) == "söndag"
  assert date.weekday(Date(2027, calendar.March, 13)) == "lördag"
  assert date.weekday(Date(2024, calendar.February, 29)) == "torsdag"
  assert date.weekday(Date(1982, calendar.January, 1)) == "fredag"
}

pub fn view_test() {
  let day = Date(2027, calendar.March, 14)
  assert element.to_string(date.view(day, Some(TimeOfDay(15, 0, 0, 0))))
    == "<time datetime=\"2027-03-14T15:00\">söndag 14 mars 2027 kl. 15.00</time>"
  assert element.to_string(date.view(day, None))
    == "<time datetime=\"2027-03-14\">söndag 14 mars 2027</time>"
}
