#!/usr/bin/env bash
# Tests for `install.sh --herdr`: copies the versioned Herdr config
# (herdr-app + herdr core) into an isolated temp HOME. Plain bash, no
# framework: prints PASS/FAIL per check and exits non-zero if any check
# fails. Run: bash tests/herdr-install.test.sh
#
# The real $HOME is never touched: HOME is overridden to a mktemp dir for
# every install.sh run (the symlink section links inside that temp dir).
set -u

repo_root="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
cd "$repo_root"

failures=0
ok()  { echo "PASS: $1"; }
bad() { echo "FAIL: $1"; failures=$((failures + 1)); }

# ── Isolated temp HOME ──
TMP_HOME="$(mktemp -d)"
export HOME="$TMP_HOME"
export HERDR_APP_DIR="$TMP_HOME/.config/herdr-app"
export HERDR_CORE_DIR="$TMP_HOME/.config/herdr"
trap 'rm -rf "$TMP_HOME"' EXIT

# install.sh links into $HOME/.config/nvim, so .config must exist first.
mkdir -p "$HOME/.config"

# User file present on the machine but not in the repo: install must
# never delete or overwrite it.
mkdir -p "$HERDR_APP_DIR"
printf '{"userState":true}\n' > "$HERDR_APP_DIR/shared.json"

# ── Check 1: first run exits 0 ──
out1="$(./install.sh --herdr 2>&1)"; rc1=$?
if [ "$rc1" -eq 0 ]; then
    ok "install.sh --herdr exits 0"
else
    bad "install.sh --herdr exits 0 (got $rc1)"
    printf '%s\n' "$out1"
fi

# ── Check 2: app files copied byte-identical ──
app_files="settings.json keys.json themes/josep.json layouts/main-custom.json backgrounds/wallpaper.jpeg mods/pane-josep/main.js mods/workspace-chrome-josep/main.js"
for rel in $app_files; do
    if cmp -s "herdr/app/$rel" "$HERDR_APP_DIR/$rel"; then
        ok "app file identical to repo: $rel"
    else
        bad "app file identical to repo: $rel"
    fi
done

# ── Check 3: atajos.sh exists and is executable ──
if [ -f "$HERDR_CORE_DIR/atajos.sh" ] && [ -x "$HERDR_CORE_DIR/atajos.sh" ]; then
    ok "core atajos.sh exists and is executable"
else
    bad "core atajos.sh exists and is executable"
fi

# ── Check 4: config.toml rendered without placeholder ──
cfg="$HERDR_CORE_DIR/config.toml"
if [ -f "$cfg" ] && ! grep -q '__HERDR_CONFIG_DIR__' "$cfg"; then
    ok "config.toml has no __HERDR_CONFIG_DIR__ placeholder"
else
    bad "config.toml has no __HERDR_CONFIG_DIR__ placeholder"
fi
if grep -qF -- "bash $HERDR_CORE_DIR/atajos.sh" "$cfg" 2>/dev/null; then
    ok "config.toml runs atajos.sh from the absolute core dir"
else
    bad "config.toml runs atajos.sh from the absolute core dir"
fi

# ── Check 5: modified file is backed up, then restored ──
printf 'x' >> "$HERDR_APP_DIR/settings.json"
cp "$HERDR_APP_DIR/settings.json" "$TMP_HOME/settings-modified.json"
out2="$(./install.sh --herdr 2>&1)"; rc2=$?
baks=("$HERDR_APP_DIR"/settings.json.bak-*)
if [ -e "${baks[0]}" ] && cmp -s "${baks[0]}" "$TMP_HOME/settings-modified.json"; then
    ok "modified settings.json backed up to settings.json.bak-*"
else
    bad "modified settings.json backed up to settings.json.bak-*"
    printf '%s\n' "$out2"
fi
if cmp -s "herdr/app/settings.json" "$HERDR_APP_DIR/settings.json"; then
    ok "settings.json equals the repo file again"
else
    bad "settings.json equals the repo file again"
fi

# ── Check 6: unchanged file never gets a .bak ──
out3="$(./install.sh --herdr 2>&1)"; rc3=$?
keys_baks=("$HERDR_APP_DIR"/keys.json.bak-*)
if [ ! -e "${keys_baks[0]}" ]; then
    ok "no .bak created for unchanged keys.json"
else
    bad "no .bak created for unchanged keys.json"
    printf '%s\n' "$out3"
fi

# ── Check 7: user file not in the repo survives ──
if [ -f "$HERDR_APP_DIR/shared.json" ] && grep -q '"userState":true' "$HERDR_APP_DIR/shared.json"; then
    ok "user file not in the repo (shared.json) survives install"
else
    bad "user file not in the repo (shared.json) survives install"
fi

# ── Check 8: no-flags help mentions --herdr ──
help_out="$(./install.sh 2>&1)"; help_rc=$?
if [ "$help_rc" -eq 0 ] && printf '%s\n' "$help_out" | grep -qF -- '--herdr'; then
    ok "help with no flags mentions --herdr"
else
    bad "help with no flags mentions --herdr (rc=$help_rc)"
fi

if [ "$failures" -eq 0 ]; then
    echo "herdr-install tests: all checks passed"
    exit 0
fi
echo "herdr-install tests: $failures check(s) failed"
exit 1
