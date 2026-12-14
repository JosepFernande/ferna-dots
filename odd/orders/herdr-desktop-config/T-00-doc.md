# Work order herdr-desktop-config T-00 (create feature document)
Feature doc: odd/tasks/herdr-desktop-config.md   Task: create
Objective: Create the ODD feature document and its Engram mirror (topic key `odd/herdr-desktop-config/tasks`, project `ferna-dots`) with exactly the content below. Write in English.
Allowed files: odd/tasks/herdr-desktop-config.md (new). Nothing else.

## Content to write (verbatim structure; fill nothing else in)

# Feature: herdr-desktop-config

## Objective
Version the user's Herdr setup (desktop app `herdr-app` + `herdr` core TUI config) in ferna-dots so it can be installed on another machine running Ubuntu.

## Problem / Why
Herdr config lives only on this Windows machine (`~/.config/herdr-app`, `%APPDATA%\herdr`). The target machine is Ubuntu, so the core `config.toml` (pwsh.exe, atajos.ps1, absolute Windows path) must get a Linux variant.

## Scope
- In: herdr-app user config (settings.json, keys.json, themes/josep.json, layouts/main-custom.json, backgrounds/wallpaper.jpeg, mods pane-josep and workspace-chrome-josep); Linux core config.toml template + bash port of the shortcut cheat sheet (atajos); `install.sh --herdr`; README docs.
- Out: token-meter mod and its aggregator (user decision 2026-12-14: does not work on Ubuntu); app state/cache (shared.json, window.json, view.json, installed.json, telemetry, logs, sockets, built-in mods, gpui-kit.d.ts, jsconfig.json); Windows core config.

## Constraints
- Linux paths: core `~/.config/herdr/config.toml`; app `~/.config/herdr-app` (source: https://herdr.dev/agent-guide.md and herdr-app AGENTS.md).
- Install copies files (no symlinks) because the app rewrites its own files; existing files are backed up, never silently overwritten.
- Generated artifacts in English. No AI attribution in commits.

## TDD
Mode: enabled | source: global CLAUDE.md "Strict TDD Mode: enabled" | runner: `bash tests/herdr-install.test.sh` (created in T-03). T-01/T-02 are static config data: verified by structural checks (JSON parse, grep), no runtime behavior to test-drive.

## Delivery
Strategy: ask-on-risk. Forecast: ~350 authored changed lines (excluding copied vendor-like mod assets). Branch: feat/herdr-desktop-config.

## Tasks
- [ ] T-01 Add herdr-app config under `herdr/app/` without token-meter (layout blocks `token-meter` and `token-meter-usage` removed; keys `ctrl-shift-g`/`ctrl-shift-u` removed). Add `.obrero/` to .gitignore. Route: obrero.
- [ ] T-02 Add Linux core config `herdr/core/config.toml` (template placeholder `__HERDR_CONFIG_DIR__`, zsh popups) and `herdr/core/atajos.sh` (bash + fzf port of atajos.ps1). Route: obrero.
- [ ] T-03 Add `--herdr` flag to install.sh (copy app files, render config.toml, back up existing files) with test `tests/herdr-install.test.sh`. Route: obrero.
- [ ] T-04 Document Herdr in README.md (what is versioned, install steps, activating layout main-custom, token-meter excluded). Route: obrero.

## Acceptance criteria
- On a clean HOME, `./install.sh --herdr` produces `~/.config/herdr-app/{settings.json,keys.json,themes/josep.json,layouts/main-custom.json,backgrounds/wallpaper.jpeg,mods/pane-josep,mods/workspace-chrome-josep}` and `~/.config/herdr/{config.toml,atajos.sh}` with no placeholder left.
- No versioned file references token-meter.
- Existing destination files are backed up before being replaced.

## Progress
Not started.

## Next step
T-01.

Verification commands (run all, report exit codes):
- `test -f odd/tasks/herdr-desktop-config.md`
- Read back the Engram observation and confirm it matches the file in full.
Constraints: no commit/push, no delegation, no scope widening.
Report: final json block per your agent instructions (include the Engram observation id).
