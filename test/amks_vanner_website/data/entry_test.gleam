import amks_vanner_website/data/entry.{Image}
import amks_vanner_website/error
import gleam/option.{None, Some}

pub fn parse_test() {
  let assert Ok(parsed) =
    entry.parse("a.md", "+++\ntitle = \"Hem\"\n+++\n\nHej **världen**.\n")
  assert entry.string(parsed, "title") == Ok("Hem")
  assert entry.body_to_html(parsed) == "<p>Hej <strong>världen</strong>.</p>\n"
}

pub fn missing_front_matter_test() {
  assert entry.parse("a.md", "# Hem")
    == Error(error.ContentMissingFrontMatter("a.md"))
}

pub fn blank_string_is_missing_test() {
  let assert Ok(parsed) = entry.parse("a.md", "+++\ntitle = \"  \"\n+++\n")
  assert entry.optional_string(parsed, "title") == Ok(None)
  assert entry.string(parsed, "title")
    == Error(error.ContentMissingField("a.md", "title"))
}

pub fn url_needs_scheme_test() {
  let assert Ok(parsed) =
    entry.parse("a.md", "+++\nok = \"https://x.se\"\nbad = \"www.x.se\"\n+++\n")
  assert entry.optional_url(parsed, "ok") == Ok(Some("https://x.se"))
  let assert Error(error.ContentInvalidField("a.md", "bad", _)) =
    entry.optional_url(parsed, "bad")
}

pub fn image_needs_alt_text_test() {
  let assert Ok(with_alt) =
    entry.parse(
      "a.md",
      "+++\nimage = \"/a.webp\"\nimage_alt = \"Kåren\"\n+++\n",
    )
  assert entry.optional_image(with_alt) == Ok(Some(Image("/a.webp", "Kåren")))

  let assert Ok(without_alt) =
    entry.parse("a.md", "+++\nimage = \"/a.webp\"\n+++\n")
  assert entry.optional_image(without_alt)
    == Error(error.ContentMissingField("a.md", "image_alt"))
}

pub fn tables_name_their_position_test() {
  let assert Ok(parsed) =
    entry.parse("h.md", "+++\n[[events]]\nyear = \"1982\"\n[[events]]\n+++\n")
  let assert Ok([_, second]) = entry.tables(parsed, "events")
  assert entry.string(second, "year")
    == Error(error.ContentMissingField("h.md (events #2)", "year"))
}
