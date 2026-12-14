# Work order herdr-desktop-config T-05 (update feature document)
Feature doc: odd/tasks/herdr-desktop-config.md   Task: close T-01..T-04
Objective: Update the feature document and its Engram mirror (topic key `odd/herdr-desktop-config/tasks`, observation #250 — update/upsert the same topic, do not create a new topic) with the verified evidence below, verbatim.
Allowed files: odd/tasks/herdr-desktop-config.md. Nothing else.

Changes:
1. Check off T-01, T-02, T-03, T-04. Append to each task line: ` Commit: <id>. Route: obrero. Review: disabled/unmanaged (RDD off, decided by global).` with ids: T-01 3a0151d, T-02 50e5a92, T-03 d204d75, T-04 4fbf4cd.
2. In "## TDD" append: "Update: T-02 was test-driven too (atajos.sh has parsing behavior) with runner `bash tests/herdr-atajos.test.sh`."
3. Replace "## Progress" body with:
   - T-01 verified by orchestrator: all herdr/app JSON parses; `rg token-meter herdr/` exit 1; keys.json diff vs source = only the 2 token-meter lines; layout equals source minus nodes token-meter/token-meter-usage (python structural compare True); settings.json, themes/josep.json, wallpaper.jpeg byte-identical; mods identical except excluded gpui-kit.d.ts/jsconfig.json.
   - T-02 verified: RED reported by worker (atajos.sh missing → checks FAIL, exit 127); GREEN rerun by orchestrator: `bash tests/herdr-atajos.test.sh` 8/8 PASS exit 0; `bash -n` 0; tomllib parse 0; no pwsh/.ps1/C:\/username in herdr/core; placeholder count 1; diff vs Windows config limited to header comments, popups (zsh, bash atajos.sh) and removed [terminal].
   - T-03 verified: RED reported by worker (13 checks FAIL before implementation); GREEN rerun by orchestrator: `bash tests/herdr-install.test.sh` 16/16 PASS exit 0; atajos test still PASS; `bash -n install.sh` 0; real ~/.config/herdr not created by tests.
   - T-04 verified: README diff reviewed (stack row, step 8, Herdr section, tree); only README.md changed.
   - Authored changed lines (excluding copied mod assets and wallpaper): ~1089 across 17 files, mostly copied config JSON (layout/keys) and order files; ask-on-risk delivery decision pending with the user.
4. Replace "## Next step" body with: "User decides delivery: push branch feat/herdr-desktop-config and open PR (single PR vs chain). Real-machine check on Ubuntu pending: run `./install.sh --herdr`, open herdr-app, switch to main-custom layout, test ctrl+alt+a popup."

Verification commands (run all, report exit codes):
- `rg -c '\[x\] T-0' odd/tasks/herdr-desktop-config.md`  (expect 4)
- Read back the Engram observation and confirm it matches the file in full.
Constraints: no commit/push, no delegation, no scope widening.
Report: final json block per your agent instructions (include the Engram observation id).
