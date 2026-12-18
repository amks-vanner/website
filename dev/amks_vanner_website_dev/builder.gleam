//// Rebuilds the site when a file changes, and tells every open browser tab.
////
//// A burst of changes (an editor saving several files) waits for a short
//// pause and then becomes one build. Changes that arrive while a build runs
//// queue exactly one more build, and a failed build that is about to be
//// replaced by that next build isn't reported: if the problem remains, the
//// next build reports it.

// IMPORTS ---------------------------------------------------------------------

import gleam/erlang/process.{type Subject, type Timer}
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/otp/actor
import gleam/result
import gleam/string
import shellout

// TYPES -----------------------------------------------------------------------

/// What a browser tab is told after a build.
///
pub type Notice {
  Reload
  BuildFailed(output: String)
}

pub type Message {
  FileChanged
  Subscribe(tab: Subject(Notice))
  PauseEnded
  BuildFinished(Result(Nil, String))
}

type State {
  State(
    self: Subject(Message),
    status: Status,
    tabs: List(Subject(Notice)),
    /// The last build's error, sent to tabs that connect while it stands.
    failure: Option(String),
    /// The address the build writes into links, matching the server's port.
    site_url: String,
  )
}

type Status {
  Idle
  Pausing(timer: Timer)
  Building(then: AfterBuild)
}

/// Whether files changed while the current build was running.
type AfterBuild {
  Done
  BuildAgain
}

// CONSTANTS -------------------------------------------------------------------

const pause_ms = 100

// START -----------------------------------------------------------------------

pub fn start(site_url: String) -> Result(Subject(Message), actor.StartError) {
  actor.new_with_initialiser(1000, fn(self) {
    State(self:, status: Idle, tabs: [], failure: None, site_url:)
    |> actor.initialised
    |> actor.returning(self)
    |> Ok
  })
  |> actor.on_message(handle_message)
  |> actor.start
  |> result.map(fn(started) { started.data })
}

// MESSAGES --------------------------------------------------------------------

fn handle_message(
  state: State,
  message: Message,
) -> actor.Next(State, Message) {
  case message {
    Subscribe(tab:) -> {
      case state.failure {
        Some(output) -> process.send(tab, BuildFailed(output))
        None -> Nil
      }
      actor.continue(State(..state, tabs: [tab, ..live(state.tabs)]))
    }

    FileChanged ->
      case state.status {
        Idle -> actor.continue(pause(state))
        Pausing(timer:) -> {
          process.cancel_timer(timer)
          actor.continue(pause(state))
        }
        Building(..) ->
          actor.continue(State(..state, status: Building(then: BuildAgain)))
      }

    PauseEnded ->
      case state.status {
        Pausing(..) -> actor.continue(build(state))
        // A pause cancelled after its message was already on its way.
        Idle | Building(..) -> actor.continue(state)
      }

    BuildFinished(result) ->
      case state.status, result {
        Building(then: BuildAgain), _ -> actor.continue(build(state))
        Building(then: Done), Ok(Nil) -> {
          io.println("Rebuilt the site.")
          let tabs = notify(state.tabs, Reload)
          actor.continue(State(..state, status: Idle, tabs:, failure: None))
        }
        Building(then: Done), Error(output) -> {
          io.println_error(output)
          let tabs = notify(state.tabs, BuildFailed(output))
          actor.continue(
            State(..state, status: Idle, tabs:, failure: Some(output)),
          )
        }
        Idle, _ | Pausing(..), _ -> actor.continue(state)
      }
  }
}

fn pause(state: State) -> State {
  let timer = process.send_after(state.self, pause_ms, PauseEnded)
  State(..state, status: Pausing(timer:))
}

/// Runs `gleam run build` in its own process, so changes to the Gleam code are
/// compiled too, and the actor keeps answering while the build runs.
///
fn build(state: State) -> State {
  let State(self:, site_url:, ..) = state
  process.spawn(fn() {
    let result =
      shellout.command(run: "gleam", with: ["run", "build"], in: ".", opt: [
        shellout.SetEnvironment([
          #("SITE_URL", site_url),
          #("CLOUDFLARE_ANALYTICS_TOKEN", ""),
        ]),
      ])
      |> result.replace(Nil)
      |> result.map_error(fn(failure) { without_progress(failure.1) })
    process.send(self, BuildFinished(result))
  })
  State(..state, status: Building(then: Done))
}

/// Gleam's progress lines ("Compiled in 0.3s", "Running amks_vanner_website.main")
/// say nothing about what went wrong.
///
fn without_progress(output: String) -> String {
  output
  |> string.split("\n")
  |> list.filter(fn(line) {
    let line = string.trim_start(line)
    !list.any(["Compiling ", "Compiled in ", "Running "], string.starts_with(
      line,
      _,
    ))
  })
  |> string.join("\n")
  |> string.trim
}

fn notify(
  tabs: List(Subject(Notice)),
  notice: Notice,
) -> List(Subject(Notice)) {
  let tabs = live(tabs)
  list.each(tabs, process.send(_, notice))
  tabs
}

/// Drops tabs that have closed: their connection process has exited.
///
fn live(tabs: List(Subject(Notice))) -> List(Subject(Notice)) {
  list.filter(tabs, fn(tab) {
    case process.subject_owner(tab) {
      Ok(pid) -> process.is_alive(pid)
      Error(Nil) -> False
    }
  })
}
