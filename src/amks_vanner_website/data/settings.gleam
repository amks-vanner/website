// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website/data/entry
import amks_vanner_website/error.{type Error}
import gleam/option.{type Option}
import gleam/result

// TYPES -----------------------------------------------------------------------

/// Site-wide contact details, written in `content/settings.toml`: shown in
/// the footer and on the association's page.
///
pub type Settings {
  Settings(
    /// The association's shared address; members' own addresses are never
    /// published.
    email: Option(String),
    facebook: Option(String),
    instagram: Option(String),
  )
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(path: String) -> Result(Settings, Error) {
  use data <- result.try(entry.read_data(path))
  use email <- result.try(entry.optional_string(data, "email"))
  use facebook <- result.try(entry.optional_url(data, "facebook"))
  use instagram <- result.try(entry.optional_url(data, "instagram"))

  Ok(Settings(email:, facebook:, instagram:))
}
