#!/usr/bin/env bash
# Searchable list of every shortcut defined in herdr's config.toml.
# Opened from a herdr popup (ctrl+alt+a). Type to filter, Esc to close.
# The list is rebuilt from config.toml on every run, so it never goes stale.
set -euo pipefail

# This script is installed next to config.toml; HERDR_CONFIG overrides it.
config="${HERDR_CONFIG:-$(dirname "$(readlink -f "$0")")/config.toml}"

if [ ! -f "$config" ]; then
    echo "atajos.sh: config file not found: $config" >&2
    exit 1
fi

# Column header, aligned with the row format below.
header="$(printf '%-36s %-22s %s' 'SHORTCUT' 'ACTION' 'NOTE')"

# One row per [keys] entry (keys | action | inline note) and one row per
# [[keys.command]] block (key | type | command), plus a manual row for a
# shortcut confirmed by hand in the desktop app (not present in config.toml).
rows() {
    awk '
        function flush_cmd(    kind, what) {
            if (have_key) {
                what = cmd["command"]
                kind = (cmd["type"] != "") ? cmd["type"] : "command"
                printf "%-36s %-22s %s\n", cmd["key"], kind, what
            }
            split("", cmd)
            have_key = 0
        }
        {
            line = $0
            sub(/\r$/, "", line)          # tolerate CRLF configs
            sub(/^[ \t]+/, "", line)
            sub(/[ \t]+$/, "", line)

            # Any section header ends the current block and switches section.
            if (substr(line, 1, 1) == "[") {
                flush_cmd()
                sub(/^\[\[/, "", line)
                sub(/\]\]$/, "", line)
                if (substr(line, 1, 1) == "[") {
                    sub(/^\[/, "", line)
                    sub(/\]$/, "", line)
                }
                section = line
                next
            }

            eq = index(line, "=")
            if (eq == 0) next
            name = substr(line, 1, eq - 1)
            sub(/[ \t]+$/, "", name)
            rest = substr(line, eq + 1)
            sub(/^[ \t]+/, "", rest)

            if (section == "keys") {
                # name = "value" or name = ["a", "b"], optional trailing note
                if (name !~ /^[a-z_]+$/) next
                note = ""
                c = index(rest, "#")
                if (c > 0) {
                    note = substr(rest, c + 1)
                    sub(/^[ \t]+/, "", note)
                    rest = substr(rest, 1, c - 1)
                    sub(/[ \t]+$/, "", rest)
                }
                first = substr(rest, 1, 1)
                last = substr(rest, length(rest), 1)
                if (first == "\"" && last == "\"") {
                    value = substr(rest, 2, length(rest) - 2)
                } else if (first == "[" && last == "]") {
                    value = substr(rest, 2, length(rest) - 2)
                    gsub(/"/, "", value)
                    gsub(/[ \t]*,[ \t]*/, ", ", value)
                } else {
                    next
                }
                printf "%-36s %-22s %s\n", value, name, note
            } else if (section == "keys.command") {
                if (name != "key" && name != "type" && name != "command") next
                if (match(rest, /^"[^"]*"/)) {
                    cmd[name] = substr(rest, 2, RLENGTH - 2)
                    if (name == "key") have_key = 1
                }
            }
        }
        END { flush_cmd() }
    ' "$config"
    printf '%-36s %-22s %s\n' 'ctrl+shift+b' 'toggle_sidebar (app)' 'confirmed in the desktop app'
}

if [ "${1:-}" = "--list" ]; then
    # Machine-readable mode for tests: header + rows on stdout, no fzf.
    printf '%s\n' "$header"
    rows
    exit 0
fi

# Interactive mode: fzf over the rows. Ignore fzf's exit code so closing the
# popup with Esc does not surface as an error.
rows | fzf --reverse --border --no-sort --prompt 'shortcut> ' \
    --header "$header
Type to search | Esc to close" >/dev/null || true
