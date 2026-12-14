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
Update: T-02 was test-driven too (atajos.sh has parsing behavior) with runner `bash tests/herdr-atajos.test.sh`.

## Delivery
Strategy: ask-on-risk. Forecast: ~350 authored changed lines (excluding copied vendor-like mod assets). Branch: feat/herdr-desktop-config.

## Tasks
- [x] T-01 Add herdr-app config under `herdr/app/` without token-meter (layout blocks `token-meter` and `token-meter-usage` removed; keys `ctrl-shift-g`/`ctrl-shift-u` removed). Add `.obrero/` to .gitignore. Route: obrero. Commit: 3a0151d. Route: obrero. Review: disabled/unmanaged (RDD off, decided by global).
- [x] T-02 Add Linux core config `herdr/core/config.toml` (template placeholder `__HERDR_CONFIG_DIR__`, zsh popups) and `herdr/core/atajos.sh` (bash + fzf port of atajos.ps1). Route: obrero. Commit: 50e5a92. Route: obrero. Review: disabled/unmanaged (RDD off, decided by global).
- [x] T-03 Add `--herdr` flag to install.sh (copy app files, render config.toml, back up existing files) with test `tests/herdr-install.test.sh`. Route: obrero. Commit: d204d75. Route: obrero. Review: disabled/unmanaged (RDD off, decided by global).
- [x] T-04 Document Herdr in README.md (what is versioned, install steps, activating layout main-custom, token-meter excluded). Route: obrero. Commit: 4fbf4cd. Route: obrero. Review: disabled/unmanaged (RDD off, decided by global).

## Acceptance criteria
- On a clean HOME, `./install.sh --herdr` produces `~/.config/herdr-app/{settings.json,keys.json,themes/josep.json,layouts/main-custom.json,backgrounds/wallpaper.jpeg,mods/pane-josep,mods/workspace-chrome-josep}` and `~/.config/herdr/{config.toml,atajos.sh}` with no placeholder left.
- No versioned file references token-meter.
- Existing destination files are backed up before being replaced.

## Progress
- T-01 verified by orchestrator: all herdr/app JSON parses; `rg token-meter herdr/` exit 1; keys.json diff vs source = only the 2 token-meter lines; layout equals source minus nodes token-meter/token-meter-usage (python structural compare True); settings.json, themes/josep.json, wallpaper.jpeg byte-identical; mods identical except excluded gpui-kit.d.ts/jsconfig.json.
- T-02 verified: RED reported by worker (atajos.sh missing → checks FAIL, exit 127); GREEN rerun by orchestrator: `bash tests/herdr-atajos.test.sh` 8/8 PASS exit 0; `bash -n` 0; tomllib parse 0; no pwsh/.ps1/C:\/username in herdr/core; placeholder count 1; diff vs Windows config limited to header comments, popups (zsh, bash atajos.sh) and removed [terminal].
- T-03 verified: RED reported by worker (13 checks FAIL before implementation); GREEN rerun by orchestrator: `bash tests/herdr-install.test.sh` 16/16 PASS exit 0; atajos test still PASS; `bash -n install.sh` 0; real ~/.config/herdr not created by tests.
- T-04 verified: README diff reviewed (stack row, step 8, Herdr section, tree); only README.md changed.
- Authored changed lines (excluding copied mod assets and wallpaper): ~1089 across 17 files, mostly copied config JSON (layout/keys) and order files; ask-on-risk delivery decision pending with the user.

## Next step
User decides delivery: push branch feat/herdr-desktop-config and open PR (single PR vs chain). Real-machine check on Ubuntu pending: run `./install.sh --herdr`, open herdr-app, switch to main-custom layout, test ctrl+alt+a popup.
