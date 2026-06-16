#!/bin/zsh
# Jump the current Finder window to the path in the clipboard.
# Folder → opened directly; file → revealed (selected) in its folder. No typing.
emulate -L zsh
p=$(pbpaste)
[[ -n "$p" ]] || { print -u2 "Clipboard is empty"; exit 1; }

# trim surrounding whitespace/newlines
p="${p#"${p%%[![:space:]]*}"}"; p="${p%"${p##*[![:space:]]}"}"
# strip file:// and percent-decode (pure zsh, no deps)
if [[ "$p" == file://* ]]; then
  p="${p#file://}"; dec=""
  while [[ -n "$p" ]]; do
    chunk="${p%%\%*}"; dec+="$chunk"; p="${p#"$chunk"}"
    [[ "$p" == %* ]] || break
    printf -v ch '\x'"${p:1:2}"; dec+="$ch"; p="${p:3}"
  done
  p="$dec"
fi
p="${p/#\~/$HOME}"                         # expand leading ~ only (no eval — injection-safe)
[[ -e "$p" ]] || { print -u2 "Path not found (or volume not mounted): $p"; exit 1; }
if [[ -d "$p" ]]; then dir="$p"; sel=""; else dir="${p:h}"; sel="$p"; fi

osascript - "$dir" "$sel" <<'AS'
on run argv
  set d to item 1 of argv
  set s to item 2 of argv
  tell application "Finder"
    activate
    if (count of Finder windows) is 0 then
      set target of (make new Finder window) to (POSIX file d as alias)
    else
      set target of front Finder window to (POSIX file d as alias)
    end if
    if s is not "" then select (POSIX file s as alias)
  end tell
end run
AS
print "→ ${p:t}"
