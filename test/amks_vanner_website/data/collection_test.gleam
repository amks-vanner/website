import amks_vanner_website/data/concert
import amks_vanner_website/data/ensemble
import amks_vanner_website/error
import filepath
import gleam/list
import gleam/option
import simplifile

/// A fresh folder under `build/` holding the given files.
fn folder(name: String, files: List(#(String, String))) -> String {
  let directory = filepath.join("build/test-content", name)
  let _ = simplifile.delete(directory)
  let assert Ok(Nil) = simplifile.create_directory_all(directory)
  list.each(files, fn(file) {
    let assert Ok(Nil) =
      simplifile.write(filepath.join(directory, file.0), file.1)
  })
  directory
}

const concert_source =
  "+++\ntitle = \"Konsert\"\nstart = 2027-03-14T15:00:00\nvenue = \"Berwaldhallen\"\n+++\n"

pub fn concert_needs_date_in_name_test() {
  let directory = folder("undated", [#("varkonsert.md", concert_source)])
  assert concert.load(directory)
    == Error(
      error.ContentConcertNameWithoutDate(filepath.join(
        directory,
        "varkonsert.md",
      )),
    )
}

pub fn concert_date_without_time_test() {
  let directory =
    folder("dated", [
      #(
        "1984-05-01-skiva.md",
        "+++\ntitle = \"Skiva\"\nstart = 1984-05-01\nvenue = \"Strängnäs\"\n+++\n",
      ),
    ])
  let assert Ok([loaded]) = concert.load(directory)
  assert loaded.slug == "1984-05-01-skiva"
  assert loaded.date.year == 1984
  assert loaded.time == option.None
}

pub fn unexpected_file_test() {
  let directory = folder("stray", [#("bild.jpg", "")])
  assert concert.load(directory)
    == Error(error.ContentUnexpectedFile(filepath.join(directory, "bild.jpg")))
}

pub fn ensembles_sort_by_order_then_title_test() {
  let directory =
    folder("ensembles", [
      #("b.md", "+++\ntitle = \"Brasskvintett\"\n+++\n"),
      #("a.md", "+++\ntitle = \"Storband\"\norder = 2\n+++\n"),
      #("c.md", "+++\ntitle = \"Arméns musikkår\"\norder = 1\n+++\n"),
      #("d.md", "+++\ntitle = \"Blåsoktett\"\n+++\n"),
    ])
  let assert Ok(ensembles) = ensemble.load(directory)
  assert list.map(ensembles, fn(e) { e.slug }) == ["c", "a", "d", "b"]
}
