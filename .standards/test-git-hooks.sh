#!/usr/bin/env bash
# ============================================================================
# Tests for the git hooks — run: bash .standards/test-git-hooks.sh
# ============================================================================
# Real commits and pushes, with the hooks on, between a throwaway clone and a
# bare repository. Signed with a throwaway SSH key. Only for dev-standards.
# ============================================================================
set -u
here="$(cd "$(dirname "$0")" && pwd)"
fail=0; n=0
tmp="$(mktemp -d)"
trap 'command rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL="$tmp/gitconfig" GIT_CONFIG_NOSYSTEM=1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

ssh-keygen -q -t ed25519 -N '' -f "$tmp/key"
git config --global user.name Ana; git config --global user.email ana@example.com
git config --global gpg.format ssh; git config --global user.signingkey "$tmp/key.pub"
git config --global commit.gpgsign true; git config --global init.defaultBranch develop

git init -q --bare "$tmp/origin.git"; git init -q "$tmp/app"
cd "$tmp/app" || exit 1
git remote add origin "$tmp/origin.git"
mkdir -p .standards; cp -R "$here/hooks" "$here/check.sh" "$here/git-hooks.sh" .standards/
jq '.commitScopes = ["api", "standards", "release"]' "$here/templates/standards.json" > .standards.json
git add -A

t() { # $1 pass|fail, $2 description, then the command
  local want="$1" what="$2" got; shift 2; n=$((n+1))
  if "$@" > "$tmp/out" 2>&1; then got=pass; else got=fail; fi
  [ "$got" = "$want" ] || { fail=$((fail+1)); printf 'FAIL  expected %-4s got %-4s  %s\n' "$want" "$got" "$what"; sed 's/^/        /' "$tmp/out"; }
}
said() { n=$((n+1)); grep -qF -- "$1" "$tmp/out" || { fail=$((fail+1)); printf 'FAIL  the output does not say: %s\n' "$1"; sed 's/^/        /' "$tmp/out"; }; }
c() { git commit -q --allow-empty "$@"; }

# ── turning them on ─────────────────────────────────────────────────────────
printf '#!/bin/sh\n' > .git/hooks/pre-push
t fail 'leaves hooks already in .git/hooks alone' bash .standards/git-hooks.sh
command rm -f .git/hooks/pre-push
git config core.hooksPath .husky
t fail 'leaves another hooksPath alone' bash .standards/git-hooks.sh
git config --unset core.hooksPath
t pass 'turns the hooks on' bash .standards/git-hooks.sh
t pass 'twice is fine' bash .standards/git-hooks.sh

# ── commit-msg ──────────────────────────────────────────────────────────────
t pass 'conventional subject' c -m 'chore(standards): adopt dev-standards'
t fail 'free-form subject' c -m 'Add stuff'
t fail 'scope not in the list' c -m 'feat(web): add x'
t fail 'agent co-author' c -m 'docs: x' -m 'Co-Authored-By: Claude <noreply@anthropic.com>'
said 'autoria'
t pass 'human co-author' c -m 'docs: x' -m 'Co-Authored-By: Bia <bia@example.com>'
t pass 'the diff of commit -v is not part of the message' env GIT_EDITOR='sh -c '\''printf "docs: y\n# ------------------------ >8 ------------------------\nClaude-Session: x\n" > "$1"'\'' -' git commit -q --allow-empty -v

# ── pre-push ────────────────────────────────────────────────────────────────
t pass 'first push creates develop' git push -q origin develop
c -m 'docs: straight to develop'
t fail 'a later push to develop is refused' git push -q origin develop
said 'só muda por PR'
git switch -q -c feat/1-login
t pass 'a good branch goes up' git push -q origin feat/1-login
git switch -q -c Feature_X
t fail 'branch name out of the format' git push -q origin Feature_X
git switch -q -c fix/2-x feat/1-login; git commit -q --allow-empty --no-gpg-sign -m 'fix(api): y'
t fail 'an unsigned commit' git push -q origin fix/2-x
said 'sem assinatura'
git commit -q --amend --allow-empty --no-edit -S
t pass 'the same commit, signed' git push -q origin fix/2-x
t pass 'fixup is fine locally' c --fixup HEAD
t fail 'but does not go up' git push -q origin fix/2-x
git reset -q --hard HEAD~1; git commit -q --allow-empty --no-verify -m 'WIP'
t fail 'a commit made with --no-verify is caught' git push -q origin fix/2-x
git reset -q --hard HEAD~1; git -c user.name=Claude -c user.email=noreply@anthropic.com commit -q --allow-empty -m 'docs: z'
t fail 'an agent as the author' git push -q origin fix/2-x
git reset -q --hard HEAD~1
git switch -q -c docs/3-merge feat/1-login; c -m 'docs: w'; git merge -q --no-ff -m "Merge branch 'fix/2-x'" fix/2-x
t pass 'a merge commit goes up' git push -q origin docs/3-merge
echo 'see 10.1.''2.3' > a.md; git add a.md; c -m 'docs: a private address'
t fail 'a private address in Markdown' git push -q origin docs/3-merge
git reset -q --hard HEAD~1
git tag -m v1.0.0 v1.0.0
t pass 'tags are not checked' git push -q origin v1.0.0
t pass 'deleting a branch' git push -q origin --delete feat/1-login

echo "git-hooks: $((n-fail))/$n ok"
[ "$fail" -eq 0 ]
