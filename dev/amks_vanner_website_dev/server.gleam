//// Serves `dist/` the way Cloudflare does in production (`wrangler.jsonc`):
//// `/about` redirects to `/about/`, a folder serves its `index.html`, and a
//// missing page gets `404.html`. Every page except the CMS also gets the
//// live-reload script, added while serving so it never reaches `dist/`.

// IMPORTS ---------------------------------------------------------------------

import amks_vanner_website_dev/builder.{type Notice, BuildFailed, Reload}
import filepath
import gleam/bytes_tree
import gleam/erlang/process.{type Subject}
import gleam/http.{Get, Head}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/option.{None, Some}
import gleam/otp/actor
import gleam/otp/static_supervisor.{type Supervisor}
import gleam/result
import gleam/string
import gleam/string_tree
import gleam/uri
import mist.{type Connection, type ResponseData}
import simplifile

// CONSTANTS -------------------------------------------------------------------

const root = "dist"

const events_path = "/__dev/events"

const script_path = "/__dev/live-reload.js"

const script_file = "dev/live-reload.js"

// START -----------------------------------------------------------------------

pub fn start(
  port: Int,
  builder: Subject(builder.Message),
) -> Result(actor.Started(Supervisor), actor.StartError) {
  mist.new(handle_request(_, builder))
  |> mist.port(port)
  |> mist.after_start(fn(_, _, _) { Nil })
  |> mist.start
}

// REQUESTS --------------------------------------------------------------------

fn handle_request(
  request: Request(Connection),
  builder: Subject(builder.Message),
) -> Response(ResponseData) {
  case request.method, request.path {
    Get, path if path == events_path -> events(request, builder)
    Get, path | Head, path if path == script_path -> script()
    Get, _ | Head, _ -> serve(request)
    _, _ -> text(405, "Method not allowed")
  }
}

/// Keeps a connection open and sends a `reload` or `build-error` event after
/// each build.
///
fn events(
  request: Request(Connection),
  builder: Subject(builder.Message),
) -> Response(ResponseData) {
  mist.server_sent_events(
    request:,
    initial_response: response.new(200),
    init: fn(tab) {
      process.send(builder, builder.Subscribe(tab))
      Nil
    },
    loop: fn(state, notice: Notice, connection) {
      let event = case notice {
        Reload -> mist.event(string_tree.new()) |> mist.event_name("reload")
        BuildFailed(output:) ->
          mist.event(string_tree.from_string(output))
          |> mist.event_name("build-error")
      }
      case mist.send_event(connection, event) {
        Ok(Nil) -> actor.continue(state)
        Error(Nil) -> actor.stop()
      }
    },
  )
}

fn script() -> Response(ResponseData) {
  case simplifile.read(script_file) {
    Ok(source) -> body(200, "text/javascript", source)
    Error(_) -> text(500, "Could not read " <> script_file)
  }
}

fn serve(request: Request(Connection)) -> Response(ResponseData) {
  let path = uri.percent_decode(request.path) |> result.unwrap(request.path)
  // path_segments drops `..`, so a request can't reach outside dist/.
  let file = filepath.join(root, string.join(uri.path_segments(path), "/"))
  case string.ends_with(path, "/"), simplifile.is_file(file) {
    True, _ -> page(200, filepath.join(file, "index.html"), path)
    False, Ok(True) -> file_response(file, path)
    False, Ok(False) | False, Error(_) ->
      case simplifile.is_file(filepath.join(file, "index.html")) {
        Ok(True) -> {
          // Built from the path as sent, still encoded, keeping any query.
          let location = case request.query {
            Some(query) -> request.path <> "/?" <> query
            None -> request.path <> "/"
          }
          response.new(307)
          |> response.set_header("location", location)
          |> response.set_body(mist.Bytes(bytes_tree.new()))
        }
        Ok(False) | Error(_) -> not_found(path)
      }
  }
}

fn file_response(file: String, path: String) -> Response(ResponseData) {
  case filepath.extension(file) {
    Ok("html") -> page(200, file, path)
    _ ->
      case mist.send_file(file, offset: 0, limit: None) {
        Ok(contents) ->
          response.new(200)
          |> response.set_header("content-type", content_type(file))
          |> response.set_header("cache-control", "no-store")
          |> response.set_body(contents)
        Error(_) -> not_found(path)
      }
  }
}

/// An HTML page, with the live-reload script before `</body>`. The CMS
/// (`/admin/`) is left alone: reloading it would throw away unsaved edits.
///
fn page(status: Int, file: String, path: String) -> Response(ResponseData) {
  case simplifile.read(file) {
    Ok(html) ->
      case string.starts_with(path, "/admin/") {
        True -> body(status, "text/html; charset=utf-8", html)
        False ->
          html
          |> string.replace(
            "</body>",
            "<script src=\"" <> script_path <> "\"></script></body>",
          )
          |> body(status, "text/html; charset=utf-8", _)
      }
    Error(_) -> not_found(path)
  }
}

fn not_found(path: String) -> Response(ResponseData) {
  case simplifile.is_file(filepath.join(root, "404.html")) {
    Ok(True) -> page(404, filepath.join(root, "404.html"), path)
    Ok(False) | Error(_) -> text(404, "Not found, and dist/ has no 404.html")
  }
}

// HELPERS ---------------------------------------------------------------------

fn body(
  status: Int,
  type_: String,
  contents: String,
) -> Response(ResponseData) {
  response.new(status)
  |> response.set_header("content-type", type_)
  |> response.set_header("cache-control", "no-store")
  |> response.set_body(mist.Bytes(bytes_tree.from_string(contents)))
}

fn text(status: Int, message: String) -> Response(ResponseData) {
  body(status, "text/plain; charset=utf-8", message)
}

/// The types the site uses; anything else is served as plain bytes.
///
fn content_type(file: String) -> String {
  case filepath.extension(file) {
    Ok("css") -> "text/css; charset=utf-8"
    Ok("js") -> "text/javascript"
    Ok("svg") -> "image/svg+xml"
    Ok("webp") -> "image/webp"
    Ok("avif") -> "image/avif"
    Ok("png") -> "image/png"
    Ok("jpg") | Ok("jpeg") -> "image/jpeg"
    Ok("woff2") -> "font/woff2"
    Ok("xml") -> "application/xml"
    Ok("txt") -> "text/plain; charset=utf-8"
    Ok("yml") | Ok("yaml") -> "text/yaml; charset=utf-8"
    Ok("json") -> "application/json"
    Ok("pdf") -> "application/pdf"
    _ -> "application/octet-stream"
  }
}
