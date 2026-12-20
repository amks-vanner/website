// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/entry.{type Image}
import amks_vanner_website/error.{type Error}
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/order
import gleam/result
import gleam/string

// TYPES -----------------------------------------------------------------------

/// One of AMK's ensembles, written in `content/ensembles/<name>.md`.
///
pub type Ensemble {
  Ensemble(
    /// The file name without `.md`, which concerts use to name the ensemble
    /// and the page uses as the section's anchor.
    slug: String,
    title: String,
    /// Where the ensemble comes on the page: lowest first. Ensembles without
    /// one come last, by name.
    order: Option(Int),
    image: Option(Image),
    /// HTML rendered from the Markdown body.
    body: String,
  )
}

// CONSTRUCTORS ----------------------------------------------------------------

/// Every ensemble, in page order.
///
pub fn load(directory: String) -> Result(List(Ensemble), Error) {
  use entries <- result.try(entry.read_collection(directory))
  use ensembles <- result.try(
    list.try_map(entries, fn(item) {
      let #(slug, source) = item
      use title <- result.try(entry.string(source, "title"))
      use order <- result.try(entry.optional_int(source, "order"))
      use image <- result.try(entry.optional_image(source))
      Ok(Ensemble(
        slug:,
        title:,
        order:,
        image:,
        body: entry.body_to_html(source),
      ))
    }),
  )

  Ok(list.sort(ensembles, compare))
}

// QUERIES ---------------------------------------------------------------------

pub fn find(ensembles: List(Ensemble), slug: String) -> Result(Ensemble, Nil) {
  list.find(ensembles, fn(ensemble) { ensemble.slug == slug })
}

fn compare(a: Ensemble, b: Ensemble) -> order.Order {
  let by_order = case a.order, b.order {
    option.Some(a), option.Some(b) -> int.compare(a, b)
    option.Some(_), option.None -> order.Lt
    option.None, option.Some(_) -> order.Gt
    option.None, option.None -> order.Eq
  }
  order.break_tie(by_order, string.compare(a.title, b.title))
}
