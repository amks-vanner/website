// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/concert.{type Concert}
import amks_vanner_website/data/ensemble.{type Ensemble}
import amks_vanner_website/data/page.{type Pages}
import amks_vanner_website/data/settings.{type Settings}
import amks_vanner_website/error.{type Error}
import filepath
import gleam/list
import gleam/option.{None, Some}
import gleam/result

// TYPES -----------------------------------------------------------------------

/// Everything in the `content/` folder, read and checked.
///
pub type Content {
  Content(
    pages: Pages,
    concerts: List(Concert),
    ensembles: List(Ensemble),
    settings: Settings,
  )
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(root: String) -> Result(Content, Error) {
  use pages <- result.try(page.load(filepath.join(root, "pages")))
  use ensembles <- result.try(ensemble.load(filepath.join(root, "ensembles")))
  use concerts <- result.try(concert.load(filepath.join(root, "concerts")))
  use _ <- result.try(check_ensembles(root, concerts, ensembles))
  use settings <- result.try(
    settings.load(filepath.join(root, "settings.toml")),
  )

  Ok(Content(pages:, concerts:, ensembles:, settings:))
}

/// Every ensemble a concert names must exist, or its link would lead nowhere.
///
fn check_ensembles(
  root: String,
  concerts: List(Concert),
  ensembles: List(Ensemble),
) -> Result(Nil, Error) {
  list.try_each(concerts, fn(concert) {
    case concert.ensemble {
      None -> Ok(Nil)
      Some(slug) ->
        ensemble.find(ensembles, slug)
        |> result.replace(Nil)
        |> result.replace_error(error.ContentUnknownEnsemble(
          filepath.join(root, "concerts/" <> concert.slug <> ".md"),
          slug,
        ))
    }
  })
}
