// IMPORTS ---------------------------------------------------------------------

import gleam/string
import simplifile
import tom

// TYPES -----------------------------------------------------------------------

/// Everything the build can fail on. Content variants carry the file path so
/// an editor can find the problem from the CI log alone.
///
pub type Error {
  ContentCouldNotBeRead(path: String, reason: simplifile.FileError)
  ContentMissingFrontMatter(path: String)
  ContentInvalidFrontMatter(path: String, reason: tom.ParseError)
  ContentMissingField(path: String, field: String)
  ContentInvalidField(path: String, field: String, expected: String)
  OutputCouldNotBeCleared(path: String, reason: simplifile.FileError)
  OutputCouldNotBeWritten(path: String, reason: simplifile.FileError)
  AssetsCouldNotBeCopied(reason: simplifile.FileError)
  StylesCouldNotBeBuilt(reason: String)
}

// CONVERSIONS -----------------------------------------------------------------

pub fn to_string(error: Error) -> String {
  case error {
    ContentCouldNotBeRead(path:, reason:) ->
      "Could not read " <> path <> ": " <> simplifile.describe_error(reason)
    ContentMissingFrontMatter(path:) ->
      path <> " must start with front matter between two `+++` lines."
    ContentInvalidFrontMatter(path:, reason:) ->
      path <> " has invalid front matter: " <> parse_error_to_string(reason)
    ContentMissingField(path:, field:) ->
      path <> " is missing the required field `" <> field <> "`."
    ContentInvalidField(path:, field:, expected:) ->
      path <> ": the field `" <> field <> "` should be " <> expected <> "."
    OutputCouldNotBeCleared(path:, reason:) ->
      "Could not remove the previous build in "
      <> path
      <> ": "
      <> simplifile.describe_error(reason)
    OutputCouldNotBeWritten(path:, reason:) ->
      "Could not write " <> path <> ": " <> simplifile.describe_error(reason)
    AssetsCouldNotBeCopied(reason:) ->
      "Could not copy assets: " <> simplifile.describe_error(reason)
    StylesCouldNotBeBuilt(reason:) -> "Tailwind failed: " <> reason
  }
}

fn parse_error_to_string(error: tom.ParseError) -> String {
  case error {
    tom.Unexpected(got:, expected:) ->
      "expected " <> expected <> " but found " <> string.inspect(got)
    tom.KeyAlreadyInUse(key:) ->
      "the key `" <> string.join(key, ".") <> "` appears more than once"
  }
}
