#!/bin/bash
# Reminds Claude to run the project's review agents when it finishes a turn
# (see .claude/settings.json).
#
#   review-nudge.sh reset   UserPromptSubmit: snapshot the reviewable files
#                           at the start of the turn.
#   review-nudge.sh         Stop: compare the files with the snapshot, and for
#                           each reviewer whose files changed, pass Claude a
#                           note as additionalContext, so it runs the review
#                           before it ends the turn.
#
# Comparing against a snapshot, and not watching individual tool calls, is
# what catches edits made through Bash (sed, perl, heredocs, scripts) and work
# that was committed during the turn. additionalContext keeps Claude going
# without blocking the stop. The transcript shows it as "Stop hook says: ...",
# not as an error. Each reviewer is named once per turn. When Claude stops
# again after the reviews (stop_hook_active), the hook stays quiet.
input=$(cat)
cd "$CLAUDE_PROJECT_DIR" || exit 0
git_dir=$(git rev-parse --git-dir 2>/dev/null) || exit 0
session=$(jq -r '.session_id // "unknown"' <<<"$input")
snapshot="$git_dir/claude-review-snapshot-$session"
named="$git_dir/claude-review-named-$session"

profile=assets/profil/index.html

# Sets `found` to the reviewers that cover a path. It sets a variable and
# doesn't print, so that calling it once per file doesn't fork a subshell.
reviewers_for() {
  found=()
  case $1 in
    src/app.css | src/amks_vanner_website/view/* | assets/profil/* | \
      assets/images/logo/* | assets/favicon.svg | assets/fonts/*)
      found+=(design-reviewer) ;;
  esac
  [[ $1 == *.gleam ]] && found+=(gleam-reviewer)
  return 0
}

# Prints "<hash> <path>" for every reviewable file in the working tree.
fingerprint() {
  git ls-files -co --exclude-standard |
    while read -r path; do
      reviewers_for "$path"
      [[ -f $path ]] && ((${#found[@]})) && echo "$path"
    done |
    sort >"$snapshot.paths"
  paste -d' ' <(git hash-object --stdin-paths <"$snapshot.paths") "$snapshot.paths"
  rm -f "$snapshot.paths"
}

if [[ $1 == reset ]]; then
  rm -f "$named"
  fingerprint >"$snapshot"
  exit 0
fi

[[ $(jq -r '.stop_hook_active // false' <<<"$input") == true ]] && exit 0
[[ -f $snapshot ]] || exit 0

changed=$(diff <(cat "$snapshot") <(fingerprint) | sed -n 's/^[<>] [0-9a-f]* //p' | sort -u)
[[ -n $changed ]] || exit 0

notes=()
for reviewer in design-reviewer gleam-reviewer; do
  files=$(while read -r path; do
    reviewers_for "$path"
    [[ " ${found[*]} " == *" $reviewer "* ]] && echo "$path"
  done <<<"$changed")
  [[ -n $files ]] || continue
  grep -qx "$reviewer" "$named" 2>/dev/null && continue
  echo "$reviewer" >>"$named"
  list=$(paste -sd, - <<<"$files" | sed 's/,/, /g')
  case $reviewer in
    design-reviewer)
      notes+=("Design files changed this turn ($list). Run the design-reviewer agent now (.claude/agents/design-reviewer.md) on the design changes you made, naming the files and any commits. Fix the violations you agree with. Present its profile proposals to the user, and change $profile only once they agree.") ;;
    gleam-reviewer)
      notes+=("Gleam files changed this turn ($list). Run the gleam-reviewer agent now (.claude/agents/gleam-reviewer.md) on the Gleam files you changed, and fix what it reports.") ;;
  esac
done

((${#notes[@]})) || exit 0
jq -n --arg note "${notes[*]}" \
  '{hookSpecificOutput: {hookEventName: "Stop", additionalContext: $note}}'
