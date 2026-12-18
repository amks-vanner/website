//// `gleam dev`: builds the site, serves `dist/` at http://localhost:8000, and
//// rebuilds and reloads open pages whenever something in `content/`, `src/`
//// or `assets/` changes.
////
//// Development only: this folder and its dependencies (mist, polly, shellout)
//// never reach the production build.

// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website_dev/builder
import amks_vanner_website_dev/server
import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/list
import polly

// CONSTANTS -------------------------------------------------------------------

/// The port to serve on. The build's links point here too, whatever
/// `SITE_URL` says, since this server only serves at the root.
const port = 8000

const watched = ["content", "src", "assets"]

/// How often to look for changed files. Polling is slower to notice than the
/// operating system's file events, but needs no extra tools on any platform.
const poll_ms = 250

// MAIN ------------------------------------------------------------------------

pub fn main() -> Nil {
  let url = "http://localhost:" <> int.to_string(port)

  case builder.start(url) {
    Error(_) -> fail("Could not start the builder.")
    Ok(builder) -> {
      let watcher =
        list.fold(watched, polly.new(), polly.add_dir)
        |> polly.interval(poll_ms)
        |> polly.add_callback(fn(event) {
          case event {
            polly.Created(..) | polly.Changed(..) | polly.Deleted(..) ->
              process.send(builder, builder.FileChanged)
            polly.Error(..) -> Nil
          }
        })
        |> polly.watch

      case watcher, server.start(port, builder) {
        Error(errors), _ ->
          fail("Could not watch the files:\n" <> polly.describe_errors(errors))
        _, Error(_) ->
          fail("Could not serve on port " <> int.to_string(port) <> ".")
        Ok(_), Ok(_) -> {
          io.println("Serving " <> url <> "/ — building…")
          process.send(builder, builder.FileChanged)
          process.sleep_forever()
        }
      }
    }
  }
}

fn fail(message: String) -> Nil {
  io.println_error(message)
  halt(1)
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> Nil
