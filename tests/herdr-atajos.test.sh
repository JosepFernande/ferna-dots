#!/usr/bin/env bash
# Tests for herdr/core/atajos.sh, the bash port of the herdr shortcut cheat
# sheet. Plain bash, no framework: prints PASS/FAIL per check and exits
# non-zero if any check fails. Run: bash tests/herdr-atajos.test.sh
set -u

repo_root="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
cd "$repo_root"

failures=0
ok()  { echo "PASS: $1"; }
bad() { echo "FAIL: $1"; failures=$((failures + 1)); }

# Cheat-sheet rows in --list mode (no fzf), built from the repo config.
out="$(HERDR_CONFIG=herdr/core/config.toml bash herdr/core/atajos.sh --list)"
list_rc=$?

if [ "$list_rc" -eq 0 ]; then
    ok "atajos.sh --list exits 0"
else
    bad "atajos.sh --list exits 0 (got $list_rc)"
fi

# row_exists <label> <pattern> — the pattern must match at least one row.
row_exists() {
    if printf '%s\n' "$out" | grep -q -- "$2"; then
        ok "$1"
    else
        bad "$1"
    fi
}

row_exists "row: alt+h, alt+shift+h -> focus_pane_left" \
    '^alt+h, alt+shift+h.*focus_pane_left'
row_exists "row: ctrl+alt+d -> close_workspace, note 'moved off Alt+d'" \
    '^ctrl+alt+d.*close_workspace.*moved off Alt+d'
row_exists "row: alt+g -> popup zsh" \
    '^alt+g.*popup.*zsh'
row_exists "row: ctrl+alt+a -> popup atajos.sh" \
    '^ctrl+alt+a.*popup.*atajos\.sh'
row_exists "manual row: ctrl+shift+b -> toggle_sidebar (app)" \
    '^ctrl+shift+b.*toggle_sidebar (app).*confirmed in the desktop app'

if printf '%s\n' "$out" | grep -q 'pwsh'; then
    bad "no row contains pwsh"
else
    ok "no row contains pwsh"
fi

HERDR_CONFIG=/nonexistent bash herdr/core/atajos.sh --list >/dev/null 2>&1
missing_rc=$?
if [ "$missing_rc" -eq 1 ]; then
    ok "missing config exits 1"
else
    bad "missing config exits 1 (got $missing_rc)"
fi

if [ "$failures" -eq 0 ]; then
    echo "herdr-atajos tests: all checks passed"
    exit 0
fi
echo "herdr-atajos tests: $failures check(s) failed"
exit 1
