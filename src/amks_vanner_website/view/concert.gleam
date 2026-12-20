// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/concert.{type Concert}
import amks_vanner_website/data/ensemble.{type Ensemble}
import amks_vanner_website/data/page.{type Page}
import amks_vanner_website/route
import amks_vanner_website/site.{type Site}
import amks_vanner_website/view/date
import amks_vanner_website/view/document.{type Meta}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// PAGES -----------------------------------------------------------------------

/// The calendar: upcoming concerts soonest first, then every past concert by
/// year, most recent first.
///
pub fn list_view(
  site: Site,
  page: Page,
  concerts: List(Concert),
  ensembles: List(Ensemble),
) -> List(Element(a)) {
  let upcoming = concert.upcoming(concerts, site.today)
  let past = concert.past(concerts, site.today)

  [
    document.page_intro(page.title, page.body),
    html.section([attribute.class("mb-16")], [
      html.h2([attribute.class("mb-6 text-h2")], [
        html.text("Kommande konserter"),
      ]),
      case upcoming {
        [] ->
          html.p([attribute.class("text-muted")], [
            html.text("Inga kommande konserter just nu."),
          ])
        _ -> cards(site, upcoming, ensembles)
      },
    ]),
    case concert.by_year(past) {
      [] -> element.none()
      years ->
        html.section([], [
          html.h2([attribute.class("mb-6 text-h2")], [
            html.text("Tidigare konserter"),
          ]),
          element.fragment(
            list.map(years, fn(group) {
              let #(year, concerts) = group
              html.div([attribute.class("mb-10")], [
                html.h3([attribute.class("mb-4 text-h3")], [
                  html.text(int.to_string(year)),
                ]),
                rows(site, concerts),
              ])
            }),
          ),
        ])
    },
  ]
}

/// One concert's page.
///
pub fn view(
  site: Site,
  concert: Concert,
  ensembles: List(Ensemble),
) -> List(Element(a)) {
  let status = concert.status(concert, site.today)

  [
    html.article([], [
      html.p([attribute.class("mb-2 text-label uppercase text-muted")], [
        html.text(case status {
          concert.Past -> "Tidigare konsert"
          concert.Upcoming -> "Konsert"
        }),
      ]),
      html.h1([attribute.class("mb-6 text-h1")], [html.text(concert.title)]),
      html.dl([attribute.class("mb-8 flex flex-col gap-2")], [
        fact("När", date.view(concert.date, concert.time)),
        fact("Var", html.text(concert.venue)),
        case ensemble_of(concert, ensembles) {
          Ok(ensemble) ->
            fact(
              "Ensemble",
              document.link(
                [],
                route.href(site, route.Amk) <> "#" <> ensemble.slug,
                ensemble.title,
              ),
            )
          Error(Nil) -> element.none()
        },
      ]),
      case concert.image {
        Some(picture) -> document.image(site, picture, "mb-8 w-full rounded-sm")
        None -> element.none()
      },
      document.prose([attribute.class("mb-8")], concert.body),
      case concert.link, status {
        Some(url), concert.Upcoming ->
          html.p([attribute.class("mb-8")], [
            document.button(url, "Biljetter och mer information"),
          ])
        Some(url), concert.Past ->
          html.p([attribute.class("mb-8")], [
            document.link([], url, "Mer information"),
          ])
        None, _ -> element.none()
      },
      document.link([], route.href(site, route.Concerts), "Alla konserter"),
    ]),
  ]
}

pub fn meta(concert: Concert) -> Meta {
  let description =
    date.to_human_readable(concert.date) <> ", " <> concert.venue
  document.meta(
    concert.title,
    Some(case concert.summary {
      Some(summary) -> summary <> " " <> description <> "."
      None -> description <> "."
    }),
    route.Concert(concert.slug),
  )
}

// COMPONENTS ------------------------------------------------------------------

/// Concerts as cards with date, place and summary, for upcoming concerts on
/// this page and the start page.
///
pub fn cards(
  site: Site,
  concerts: List(Concert),
  ensembles: List(Ensemble),
) -> Element(a) {
  html.ul(
    [attribute.class("flex flex-col gap-4")],
    list.map(concerts, fn(concert) {
      html.li([], [
        html.article(
          [
            attribute.class(
              "relative flex flex-col gap-1 rounded-sm border-l-4 border-primary bg-base-200 p-5",
            ),
          ],
          [
            html.p([attribute.class("text-small text-muted")], [
              date.view(concert.date, concert.time),
            ]),
            html.h3([attribute.class("text-h3")], [
              html.a(
                [
                  attribute.href(route.href(site, route.Concert(concert.slug))),
                  attribute.class(
                    "hover:text-primary after:absolute after:inset-0",
                  ),
                ],
                [html.text(concert.title)],
              ),
            ]),
            html.p([attribute.class("text-small")], [
              html.text(
                concert.venue
                <> case ensemble_of(concert, ensembles) {
                  Ok(ensemble) -> " · " <> ensemble.title
                  Error(Nil) -> ""
                },
              ),
            ]),
            case concert.summary {
              Some(summary) -> html.p([], [html.text(summary)])
              None -> element.none()
            },
          ],
        ),
      ])
    }),
  )
}

/// Past concerts as a compact list: date, title and place.
///
fn rows(site: Site, concerts: List(Concert)) -> Element(a) {
  html.ul(
    [
      attribute.class(
        "flex flex-col divide-y divide-base-300 border-y border-base-300",
      ),
    ],
    list.map(concerts, fn(concert) {
      html.li(
        [attribute.class("flex flex-col gap-1 py-3 md:flex-row md:gap-6")],
        [
          html.span(
            [attribute.class("text-small text-muted md:w-48 md:shrink-0")],
            [
              date.view(concert.date, None),
            ],
          ),
          html.span([], [
            document.link(
              [],
              route.href(site, route.Concert(concert.slug)),
              concert.title,
            ),
            html.span([attribute.class("text-small text-muted")], [
              html.text(", " <> concert.venue),
            ]),
          ]),
        ],
      )
    }),
  )
}

fn fact(label: String, value: Element(a)) -> Element(a) {
  html.div([attribute.class("flex items-baseline gap-4")], [
    html.dt([attribute.class("w-24 shrink-0 text-label uppercase text-muted")], [
      html.text(label),
    ]),
    html.dd([], [value]),
  ])
}

fn ensemble_of(
  concert: Concert,
  ensembles: List(Ensemble),
) -> Result(Ensemble, Nil) {
  concert.ensemble
  |> option.to_result(Nil)
  |> result.try(ensemble.find(ensembles, _))
}
