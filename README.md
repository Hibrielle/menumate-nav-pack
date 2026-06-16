# MenuMate Navigation Pack

A reference [MenuMate](https://github.com/Hibrielle/menumate) extension pack that gives Finder
the **"type/paste a path and jump there"** address bar it never had — using **scripts only**,
no app changes.

| Action | What it does |
|--------|--------------|
| **Go to Path…** | Right-click a folder's background → a dialog appears → type or paste a path → the current Finder window jumps there. |
| **Go to Clipboard Path** | Right-click → instantly jumps to whatever path is on your clipboard (great after copying a path from Terminal, a log, or chat). |

A folder is opened directly; a file is revealed (selected) in its enclosing folder. Supports
`~`, `file://…` URLs (percent-decoded), and opens a new Finder window if none is open.

## Install

In MenuMate → **Extension Packs** → **Import**, paste:

```
Hibrielle/menumate-nav-pack
```

MenuMate clones it read-only, shows you both scripts to review, and adds the actions
**disabled** — enable them after reviewing. (Needs the one-time "Automation › Finder"
permission, same as MenuMate's built-in navigation.)

## How it works

Both actions are plain zsh + `osascript` (see [`actions/`](actions/)). They navigate the
front Finder window via AppleScript — exactly the mechanism MenuMate uses for "Go Up One
Level". Paths are passed to AppleScript as arguments (never string-interpolated), and only
`~` is expanded (no shell eval) — injection-safe.

Fork this as a template for your own pack. See the
[Extension Pack Specification](https://github.com/Hibrielle/menumate/blob/main/docs/pack-spec.md).

## License

MIT © 2026 Hibrielle
