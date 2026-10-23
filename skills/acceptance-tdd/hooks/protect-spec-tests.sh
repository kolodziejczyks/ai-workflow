#!/bin/sh
# Claude Code PreToolUse hook: refuse edits to acceptance spec files.
#
# Reads the tool call JSON from stdin, takes its file_path (or notebook_path),
# and blocks the call (exit 2) when the path matches a line in .atdd-spec at
# the repository root. Lines are paths or globs relative to the root; blank
# lines and lines starting with # are ignored. .atdd-spec itself is protected.
#
# Needs only a POSIX shell, sed and tr. No jq.

input=$(cat)

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
spec_file="$root/.atdd-spec"
[ -f "$spec_file" ] || exit 0

path=$(printf '%s' "$input" \
  | sed -nE 's/.*"(file_path|notebook_path)"[[:space:]]*:[[:space:]]*"([^"]*)".*/\2/p' \
  | head -n 1)
[ -n "$path" ] || exit 0

normalize() {
  # JSON unescape of \\ and \/, backslashes to slashes, Git Bash /c/ to c:/, lowercase.
  printf '%s' "$1" \
    | sed 's#\\\\#/#g; s#\\/#/#g; s#\\#/#g' \
    | sed -E 's#^/([a-zA-Z])/#\1:/#' \
    | tr 'A-Z' 'a-z'
}

rel=$(normalize "$path")
root_n=$(normalize "$root")
case "$rel" in
  "$root_n"/*) rel="${rel#"$root_n"/}" ;;
esac

block() {
  printf 'Blocked: %s is an acceptance spec file listed in .atdd-spec. The spec is read-only during ATDD; ask the user to change it.\n' "$path" >&2
  exit 2
}

case "$rel" in
  .atdd-spec) block ;;
esac

while IFS= read -r pat || [ -n "$pat" ]; do
  pat=$(printf '%s' "$pat" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
  case "$pat" in
    '' | '#'*) continue ;;
  esac
  pat_n=$(normalize "$pat" | sed 's#^\./##')
  # shellcheck disable=SC2254  # patterns must stay unquoted to glob
  case "$rel" in
    $pat_n | */$pat_n) block ;;
  esac
done < "$spec_file"

exit 0
