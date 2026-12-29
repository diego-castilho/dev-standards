#!/usr/bin/env bash
# ============================================================================
# Tests for .standards/rulesets.sh — run: bash .standards/test-rulesets.sh
# ============================================================================
# A stub gh answers the reads and records the rulesets it receives, so
# nothing reaches GitHub. Only for dev-standards itself.
# ============================================================================
set -u
here="$(cd "$(dirname "$0")" && pwd)"
fail=0; n=0

tmp="$(mktemp -d)"
trap 'command rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"; git init -q "$tmp/repo"
cat > "$tmp/bin/gh" <<'EOF'
#!/usr/bin/env bash
# SEEN: JSON list of the check names of the latest PR
all="$*"; filter=""
while [ $# -gt 0 ]; do [ "$1" = "--jq" ] && filter="$2"; shift; done
answer() { if [ -n "$filter" ]; then jq -r "$filter"; else cat; fi; }
case "$all" in
  *"-X POST"*rulesets*) jq -c . >> "$OUT/rulesets.json" ;;
  *check-runs*) jq -n --argjson s "$SEEN" '{check_runs: ($s | map({name: ., app: {id: 15368}}))}' | answer ;;
  *pulls*) echo '[{"head": {"sha": "abc"}}]' | answer ;;
  *rulesets*) echo '[]' | answer ;;
esac
EOF
chmod +x "$tmp/bin/gh"

run() { # $1 requiredChecks (JSON or null), $2 checks seen on the latest PR, then the arguments
  local want="$1" seen="$2"; shift 2
  jq -n --argjson c "$want" '{project: {repo: "owner/app"}} + (if $c then {requiredChecks: $c} else {} end)' > "$tmp/repo/.standards.json"
  : > "$tmp/rulesets.json"
  (cd "$tmp/repo" && OUT="$tmp" SEEN="$seen" PATH="$tmp/bin:$PATH" bash "$here/rulesets.sh" "$@") >/dev/null 2>&1
}
ok() { # $1 description, then the command that must succeed
  local what="$1"; shift
  n=$((n+1)); "$@" >/dev/null 2>&1 || { fail=$((fail+1)); printf 'FAIL  %s\n' "$what"; }
}
sent() { jq -se "$1" "$tmp/rulesets.json"; }
rule() { printf '(.[] | select(.name == "standards-%s") | .rules[] | select(.type == "%s") | .parameters)' "$1" "$2"; }

ok 'applies when the latest PR has every check' run '["a · b", "verify"]' '["verify", "a · b", "extra"]'
ok 'both branches' sent 'map(.name) == ["standards-main", "standards-develop"]'
ok 'main takes only squash' sent "$(rule main pull_request).allowed_merge_methods == [\"squash\"]"
ok 'develop takes only merge commits' sent "$(rule develop pull_request).allowed_merge_methods == [\"merge\"]"
for b in main develop; do
  ok "$b requires the checks, from GitHub Actions" sent \
    "$(rule $b required_status_checks).required_status_checks == [{context: \"a · b\", integration_id: 15368}, {context: \"verify\", integration_id: 15368}]"
  ok "$b requires an up-to-date branch" sent "$(rule $b required_status_checks).strict_required_status_checks_policy"
done

n=$((n+1)); run '["verify", "changes"]' '["verify"]' && { fail=$((fail+1)); echo 'FAIL  refuses a check the latest PR does not have'; }
ok 'and sends nothing' sent 'length == 0'
ok '--force applies anyway' run '["verify", "changes"]' '[]' --force
ok 'with both rulesets' sent 'length == 2'
ok 'without requiredChecks it still applies' run null '[]'
ok 'but without the checks rule' sent 'length == 2 and ([.[].rules[].type] | index("required_status_checks") == null)'

echo "rulesets: $((n-fail))/$n ok"
[ "$fail" -eq 0 ]
