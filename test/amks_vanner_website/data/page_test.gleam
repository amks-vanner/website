import amks_vanner_website/data/page.{Page}
import amks_vanner_website/error
import gleam/option.{None, Some}

pub fn parse_test() {
  let source =
    "+++\ntitle = \"Hem\"\nsummary = \"Om oss\"\n+++\n\nHej **världen**.\n"

  assert page.parse("home.md", source)
    == Ok(Page(
      title: "Hem",
      summary: Some("Om oss"),
      body: "<p>Hej <strong>världen</strong>.</p>\n",
    ))
}

pub fn empty_summary_is_missing_test() {
  let source = "+++\ntitle = \"Hem\"\nsummary = \"  \"\n+++\nText"
  let assert Ok(parsed) = page.parse("home.md", source)
  assert parsed.summary == None
}

pub fn missing_title_test() {
  assert page.parse("home.md", "+++\nsummary = \"x\"\n+++\nText")
    == Error(error.ContentMissingField("home.md", "title"))
}

pub fn missing_front_matter_test() {
  assert page.parse("home.md", "# Hem")
    == Error(error.ContentMissingFrontMatter("home.md"))
}

/// The real content in `content/` must load, so a broken edit fails CI
/// before it is deployed.
pub fn content_loads_test() {
  let assert Ok(_) = page.load("content/pages")
}
