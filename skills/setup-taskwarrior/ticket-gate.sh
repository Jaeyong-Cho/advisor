#!/bin/bash
# Enforces the ticket lifecycle in docs/agents/issue-tracker.md.
# Called by .claude/settings.json and the commit-msg git hook.
set -euo pipefail

PROJECT='<project>'
# A ticket whose commits change these paths closes only with a file attached.
SOURCES=(<sources>)

tickets() { # tickets <filter>...: open tickets of this repo as JSON
  task rc.verbose=nothing rc.context= \
    "(project.is:$PROJECT or project:$PROJECT.)" status:pending "$@" export
}

START='Look for a matching open ticket: scripts/ticket-gate.sh list
Start it: task rc.confirmation=off <uuid> start
If there is none, create one first (see Create in docs/agents/issue-tracker.md).'

unlinked() { # unlinked: open specs, each with the tickets of its subproject that it does not depend on
  task rc.verbose=nothing rc.context= "(project.is:$PROJECT or project:$PROJECT.)" export |
    jq -r '. as $all | $all[] | select(.status == "pending" and (.tags // [] | index("spec")))
      | . as $spec | [$all[] | select(.project == $spec.project and (.tags // [] | index("ticket"))
          and ([.uuid] | inside($spec.depends // []) | not)) | .uuid[0:8]]
      | select(length > 0) | "\($spec.uuid[0:8])  \($spec.description)  misses: \(join(" "))"'
}

RESULT='Attach files that show the result, such as a screenshot of the running app or the test output:
scripts/ticket-gate.sh finish <uuid> "<outcome>" <file>...'

ticket() { # ticket <uuid>: the full uuid of an open ticket of this repo
  local id=''
  [[ ! $1 =~ ^[0-9a-f]{8}(-[0-9a-f-]{27})?$ ]] || id=$(tickets "uuid:$1" | jq -r '.[].uuid')
  [[ -n $id ]] || { printf '%s is not the uuid of an open %s ticket.\n' "$1" "$PROJECT" >&2; return 1; }
  echo "$id"
}

attachments() { # attachments <uuid>: where its files are kept. Worktrees and scratch directories get removed.
  local data
  data=$(task _get rc.data.location)
  echo "${data/#\~/$HOME}/attachments/$1"
}

attach() { # attach <full uuid> <note> [<file>...]: copy the files and annotate the ticket with them
  local id=$1 text=$2 dir file copy
  shift 2
  [[ $text == *[![:space:]]* ]] || { echo 'Say what the result is.' >&2; return 1; }
  for file; do
    [[ -f $file && -s $file ]] || { printf '%s is not a file with content.\n' "$file" >&2; return 1; }
  done
  if (($#)); then
    dir=$(attachments "$id")
    mkdir -p "$dir"
    dir=$(mktemp -d "$dir/$(date +%Y%m%d-%H%M%S)-XXXX") # a later file of the same name keeps the earlier one
  fi
  for file; do
    copy=$dir/$(basename "$file")
    [[ ! -e $copy ]] || { printf 'Two files are named %s. Rename one.\n' "$(basename "$file")" >&2; return 1; }
    cp "$file" "$copy"
    # Taskfactory shows a line that is only an image's path as the image, and opens a link to a file.
    case $(tr '[:upper:]' '[:lower:]' <<<"${copy##*.}") in
    png | jpg | jpeg | gif | webp | bmp | tif | tiff | svg) text+=$'\n'$copy ;;
    *) text+=$'\n'"[$(basename "$file")](<$copy>)" ;;
    esac
  done
  task rc.confirmation=off "$id" annotate -- "$text"
}

case "${1:-}" in
list) # SessionStart hook
  git config core.hooksPath >/dev/null || git config core.hooksPath .githooks
  echo 'Open tickets (uuid, state, tags, project, title). Check these before starting any work:'
  tickets | jq -r 'sort_by(.start == null)[]
    | [.uuid[0:8], (if .start then "STARTED" else "-" end), (.tags // [] | join(",")), .project, .description]
    | join("  ")'
  missing=$(unlinked)
  [[ -z $missing ]] || printf 'A spec must depend on all its tickets: task rc.confirmation=off <spec> modify depends:<ticket>,...\n%s\n' "$missing"
  ;;

edit) # PreToolUse hook: exit 2 refuses the edit
  file=$(jq -r '.tool_input.file_path // .tool_input.notebook_path')
  [[ $file == "$CLAUDE_PROJECT_DIR"/* ]] || exit 0
  active=$(tickets +ACTIVE | jq length) || active=0
  if [[ $active == 0 ]]; then
    printf 'No %s ticket is started, so %s cannot be edited.\n%s\n' "$PROJECT" "$file" "$START" >&2
    exit 2
  fi
  ;;

bash) # PreToolUse hook: exit 2 refuses `task ... done` on a ticket of this repo
  command=$(jq -r .tool_input.command)
  jq -en --arg c "$command" '$c | test("(^|[\n;&|(]|\\b(do|then|else)\\b)[ \t]*(\\w+=\\S*[ \t]+)*task([ \t]+(?!(--|annotate|add|log)[ \t])[^\\s;&|]+)+[ \t]+done($|[\\s;&|)])")' >/dev/null || exit 0
  # Only uuids of other projects: not this repo's concern. A numeric id or a variable may be.
  ids=$(grep -oE '\b[0-9a-f]{8}\b' <<<"$command" || true)
  if [[ -n $ids ]] && ! tickets | jq -r '.[].uuid[0:8]' | grep -xF "$ids" >/dev/null; then exit 0; fi
  printf 'A ticket closes with its result attached, not with `task done`.\n%s\n' "$RESULT" >&2
  exit 2
  ;;

attach) # attach <uuid> <note> [<file>...]
  id=$(ticket "${2:-}")
  attach "$id" "${3:-}" "${@:4}"
  ;;

finish) # finish <uuid> <outcome> [<file>...]: attach the result and complete the ticket
  id=$(ticket "${2:-}")
  if (($# < 4)) && [[ $(tickets "uuid:$id" | jq -r '.[].annotations[]?.description') != *"/attachments/$id/"* ]] &&
    [[ -n $(git log --all --grep="^Ticket: *${id:0:8}" --format=%h -- "${SOURCES[@]/#/:/}") ]]; then
    printf 'Ticket %s changes %s but has no file attached.\n%s\n' "${id:0:8}" "${SOURCES[*]}" "$RESULT" >&2
    exit 1
  fi
  attach "$id" "${3:-}" "${@:4}"
  task rc.confirmation=off "$id" done
  ;;

stop) # Stop hook: ask once to close a ticket whose work is committed
  [[ $(jq -r .stop_hook_active) == true ]] && exit 0
  [[ -z $(git status --porcelain) ]] || exit 0
  committed=$(git log -20 --format='%(trailers:key=Ticket,valueonly)')
  open=$(tickets +ACTIVE | jq -r '.[] | .uuid[0:8] + "  " + .description' |
    while read -r id title; do
      if grep -q "^$id" <<<"$committed"; then echo "$id  $title"; fi
    done)
  [[ -n $open ]] || exit 0
  jq -n --arg open "$open" '{decision: "block", reason:
    ("These tickets are committed but still started:\n" + $open +
     "\nIf this session finished one, attach its result (screenshot, test output) and close it: scripts/ticket-gate.sh finish <uuid> \"<outcome>\" <file>..." +
     "\nIf only a human check is left: scripts/ticket-gate.sh attach <uuid> \"<what is left>\" <file>..., then task rc.confirmation=off <uuid> stop, then modify +ready-for-human -ready-for-agent" +
     "\nIf work remains, or another session owns it, leave it started and say so.")}'
  ;;

commit-msg) # git hook: the commit names a started ticket
  git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 0
  id=$(git interpret-trailers --parse "$2" | sed -n 's/^Ticket: *//p' | head -1)
  if [[ ! $id =~ ^[0-9a-f]{8}(-[0-9a-f-]{27})?$ ]]; then
    printf 'The commit message needs a trailer naming its ticket, such as "Ticket: 1d02b8e3".\n%s\n' "$START" >&2
    exit 1
  fi
  if [[ $(tickets +ACTIVE "uuid:$id" | jq length) != 1 ]]; then
    printf 'Ticket %s is not a started %s ticket.\n%s\n' "$id" "$PROJECT" "$START" >&2
    exit 1
  fi
  ;;

*)
  echo 'usage: ticket-gate.sh list | edit | bash | attach <uuid> <note> [<file>...] | finish <uuid> <outcome> [<file>...] | stop | commit-msg <file>' >&2
  exit 64
  ;;
esac
