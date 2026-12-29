#!/usr/bin/env bash
# ============================================================================
# Tests for .standards/install.sh — run: bash .standards/test-install.sh
# ============================================================================
# Installs into throwaway repositories and checks what lands there. Offline:
# a stub gh without `gh skill` makes the installer copy the skills.
# Only for dev-standards itself; projects do not receive this file.
# ============================================================================
set -u
here="$(cd "$(dirname "$0")" && pwd)"
fail=0; n=0

tmp="$(mktemp -d)"
export GIT_CONFIG_GLOBAL=/dev/null
trap 'command rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
printf '#!/bin/sh\nexit 1\n' > "$tmp/bin/gh"; chmod +x "$tmp/bin/gh"

ok() { # $1 description, then the command that must succeed
  local what="$1"; shift
  n=$((n+1))
  "$@" >/dev/null 2>&1 || { fail=$((fail+1)); printf 'FAIL  %s\n' "$what"; }
}
project() { # $1 name; creates an empty repository and prints its path
  git init -q -b develop "$tmp/$1" && printf '%s' "$tmp/$1"
}
install_into() { PATH="$tmp/bin:$PATH" bash "$here/install.sh" --into "$1" --name Demo --repo owner/demo; }
title_ok() { (cd "$1" && bash .standards/check.sh title "$2" chore/sync-standards develop); }

# ── new project ─────────────────────────────────────────────────────────────
new="$(project new)"
ok 'installs into an empty repository' install_into "$new"
ok 'new project accepts the sync PR title (#23)' title_ok "$new" 'chore(standards): sync to v1.2.3'
ok 'new project passes check.sh config' bash -c "cd '$new' && bash .standards/check.sh config"

ok 'new project turns agent attribution off' \
  jq -e '.attribution == {commit: "", pr: "", sessionUrl: false}' "$new/.claude/settings.json"
ok 'new project turns Codex attribution off' grep -qx 'commit_attribution = ""' "$new/.codex/config.toml"
ok 'new project has the git hooks on' bash -c "[ \"\$(git -C '$new' config core.hooksPath)\" = .standards/hooks ] && [ -x '$new/.standards/hooks/pre-push' ]"

# ── existing project, with its own scopes ───────────────────────────────────
old="$(project old)"
jq '.commitScopes = ["api", "web"] | .standardsVersion = "0.4.0"' "$here/templates/standards.json" > "$old/.standards.json"
git -C "$old" config core.hooksPath .husky
mkdir -p "$old/.claude"
printf '{"model": "opus", "attribution": {"commit": "By a bot"}}\n' > "$old/.claude/settings.json"
ok 'updates an existing project' install_into "$old"
ok 'sync adds the standards scope and keeps the rest (#23)' \
  jq -e '.commitScopes == ["api", "web", "standards"]' "$old/.standards.json"
ok 'sync turns agent attribution off and keeps the other settings' \
  jq -e '.model == "opus" and .attribution == {commit: "", pr: "", sessionUrl: false}' "$old/.claude/settings.json"
ok 'existing project accepts the sync PR title (#23)' title_ok "$old" 'chore(standards): sync to v1.2.3'
ok 'sync leaves the hooks the project uses alone' bash -c "[ \"\$(git -C '$old' config core.hooksPath)\" = .husky ]"
ok 'a second sync works' install_into "$old"
ok 'a second sync does not repeat the scope (#23)' \
  jq -e '.commitScopes == ["api", "web", "standards"]' "$old/.standards.json"

echo "install: $((n-fail))/$n ok"
[ "$fail" -eq 0 ]
