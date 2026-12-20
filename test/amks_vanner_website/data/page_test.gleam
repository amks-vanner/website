import amks_vanner_website/data/entry
import amks_vanner_website/data/page
import amks_vanner_website/error

pub fn embed_url_test() {
  assert page.embed_url(
      "https://docs.google.com/forms/d/e/abc/viewform?usp=sf_link",
    )
    == Ok("https://docs.google.com/forms/d/e/abc/viewform?embedded=true")
  assert page.embed_url("https://docs.google.com/forms/d/abc/edit")
    == Error(Nil)
  assert page.embed_url("https://forms.gle/abc") == Error(Nil)
}

pub fn invalid_form_url_names_the_field_test() {
  let assert Ok(source) =
    entry.parse(
      "join.md",
      "+++\ntitle = \"Bli medlem\"\nmenu_title = \"Bli medlem\"\nform_url = \"https://forms.gle/x\"\n+++\n",
    )
  let assert Error(error.ContentInvalidField("join.md", "form_url", _)) =
    page.join(source)
}

pub fn page_needs_menu_title_test() {
  let assert Ok(source) =
    entry.parse("amk.md", "+++\ntitle = \"Om AMK\"\n+++\n")
  assert page.page(source)
    == Error(error.ContentMissingField("amk.md", "menu_title"))
}
