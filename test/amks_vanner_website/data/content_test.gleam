import amks_vanner_website/data/content

/// The real content in `content/` must load, so a broken edit fails CI
/// before it is deployed.
pub fn content_loads_test() {
  let assert Ok(_) = content.load("content")
}
