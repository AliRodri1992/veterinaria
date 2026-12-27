#!/bin/sh
# Exercise real Git and Overcommit with a disposable repository and a Docker stand-in.
set -eu
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
export TRACE="$temp/trace"
export PATH="$temp:$PATH"
cat > "$temp/docker" <<'SCRIPT'
#!/bin/sh
set -eu
echo "$*" >> "$TRACE"
case " $* " in
  *"gitleaks"*) test "${LEAK:-}" != yes ;;
  *" run "*)
    cat sample >> "$TRACE"
    cat > "$TRACE.commands"
    if [ "${REJECT:-}" = yes ]; then exit 1; fi
    ;;
esac
SCRIPT
chmod +x "$temp/docker"
# Simulate each tool separately to check phase selection and fail-fast behavior.
mkdir -p "$temp/tools/bin"
cat > "$temp/tools/check" <<'SCRIPT'
#!/bin/sh
echo "$0 $*" >> "$TRACE"
[ "${0##*/}" != "${FAIL_TOOL:-}" ]
SCRIPT
chmod +x "$temp/tools/check"
for tool in bin/rubocop bin/security-check bin/brakeman bin/bundler-audit bin/importmap bin/docker-test bundle yarn; do
  ln -s "$temp/tools/check" "$temp/tools/$tool"
done
checks="$PWD/bin/quality-checks"
(
  cd "$temp/tools"
  export PATH="$PWD:$PATH"
  sh "$checks" pre-commit
  grep -q 'yarn lint' "$TRACE"
  if grep -q 'brakeman' "$TRACE"; then exit 1; fi
  if FAIL_TOOL=security-check sh "$checks" pre-push; then exit 1; fi
  grep -q 'bin/security-check' "$TRACE"
  if grep -q 'brakeman' "$TRACE"; then exit 1; fi
  if FAIL_TOOL=brakeman sh "$checks" pre-push; then exit 1; fi
  if grep -q 'docker-test' "$TRACE"; then exit 1; fi
  sh "$checks" pre-push
  grep -q 'bin/security-check' "$TRACE"
  grep -q 'yarn audit' "$TRACE"
  grep -q 'bin/docker-test' "$TRACE"
)
mkdir -p "$temp/repo/bin"
cp bin/quality-hooks bin/quality-checks bin/scan-secrets "$temp/repo/bin/"
cp .overcommit.yml compose.yaml "$temp/repo/"
cd "$temp/repo"
git init -q
git config core.hooksPath .git/hooks
git config commit.gpgSign false
git config user.name 'Hook Test'
git config user.email 'test@example.org'
echo staged > sample
git add .
git commit -qm 'Prepare hook fixture'
overcommit --install
overcommit --sign
overcommit --sign pre-commit
overcommit --sign pre-push
echo prepared > sample
git add sample
echo unstaged > sample
.git/hooks/pre-commit
grep -qx 'prepared' "$TRACE"
grep -q 'run --rm -T --no-deps test' "$TRACE"
grep -qx 'unstaged' sample
sha=$(git rev-parse HEAD)
zero=$(printf '%040d' 0)
push_refs() {
  printf '%s\n' "(delete) $zero refs/heads/old $sha" \
    "HEAD $sha refs/heads/new $zero" "HEAD $sha refs/heads/copy $zero" |
    .git/hooks/pre-push origin local
}
: > "$TRACE"
push_refs
test "$(grep -c 'run --rm -T test sh -es -- pre-push' "$TRACE")" -eq 1
grep -qx 'staged' "$TRACE"
grep -q 'down --volumes' "$TRACE"
if LEAK=yes .git/hooks/pre-commit; then echo 'Secret check failed open' >&2; exit 1; fi
export REJECT=yes
if push_refs; then echo 'Failed checks allowed a push' >&2; exit 1; fi
if .git/hooks/pre-commit; then echo 'Failed checks allowed a commit' >&2; exit 1; fi
echo 'Hook integration OK'
