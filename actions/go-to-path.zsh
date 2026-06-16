#!/bin/zsh
# Type or paste a path and jump there in Finder (the address bar Finder lacks).
# Folder → opened directly; file → revealed (selected) in its folder.
# Manifest sets timeoutSeconds=300 so there's time to type.
emulate -L zsh
p=$(osascript <<'AS' 2>/dev/null
tell application "System Events"
  activate
  set r to display dialog "Enter or paste a path:" default answer "" with title "Go to Path…" buttons {"Cancel","Go"} default button "Go"
  return text returned of r
end tell
AS
) || exit 0                                # Cancel → osascript exits non-zero → quietly stop
[[ -n "$p" ]] || exit 0

p="${p#"${p%%[![:space:]]*}"}"; p="${p%"${p##*[![:space:]]}"}"
if [[ "$p" == file://* ]]; then
  p="${p#file://}"; dec=""
  while [[ -n "$p" ]]; do
    chunk="${p%%\%*}"; dec+="$chunk"; p="${p#"$chunk"}"
    [[ "$p" == %* ]] || break
    printf -v ch '\x'"${p:1:2}"; dec+="$ch"; p="${p:3}"
  done
  p="$dec"
fi
p="${p/#\~/$HOME}"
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
