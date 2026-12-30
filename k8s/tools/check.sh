#!/usr/bin/env bash
# Checks that the lab record is complete and gives nothing away. Changes nothing.
# Run it from anywhere before you commit: bash k8s/tools/check.sh
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
bad=0
fail() { echo "FAIL  $*"; bad=$((bad+1)); }

while IFS= read -r f; do bash -n "$f" || fail "$f has a syntax error"; done < <(find k8s -name '*.sh')

for d in k8s/labs/lab-*/; do
  l=$(basename "$d"); n=$(echo "$l" | cut -d- -f1,2)
  for f in brief.md setup.sh solution.b64 result.md; do [ -f "$d$f" ] || fail "$l has no $f"; done
  s=$(base64 -d "${d}solution.b64" 2>/dev/null) || fail "$l: solution.b64 can't be decoded"
  printf '%s\n' "${s:-}" | grep -qE '^(Flag: FLAG\{[^}]+\}|Predictions:)' || fail "$l: the solution needs a 'Flag: ' or 'Predictions:' line"
  printf '%s\n' "${s:-}" | grep -q '^Hints:$' || fail "$l: the solution has no Hints"
  grep -q "^NS=$n\$" "${d}setup.sh" || fail "$l: setup.sh must use the namespace $n"
  grep -q '"\$answer" != "lab"' "${d}setup.sh" || fail "$l: setup.sh doesn't wait for the word lab"
  grep -q '= "cleanup"' "${d}setup.sh" || fail "$l: setup.sh has no cleanup"
  grep -q '^MARK=home-lab-exercise$' "${d}setup.sh" || fail "$l: setup.sh doesn't mark its namespace"
  grep -q 'StorageClass\|PersistentVolumeClaim' "${d}setup.sh" && fail "$l: setup.sh needs storage, check cluster.md"
  grep -q "labs/$l/" k8s/PROGRESS.md || fail "$l isn't in PROGRESS.md"
  if grep -q "^- \*\*Open lab:\*\*.*$n" k8s/PROGRESS.md; then
    grep -q '^- \*\*Result:\*\* Open' "${d}result.md" || fail "$l is the open lab, but result.md has a result"
  else
    grep -q '^- \*\*Result:\*\* Open' "${d}result.md" && fail "$l has no result and isn't the Open lab in PROGRESS.md"
  fi
done

while IFS= read -r f; do base64 -d "$f" >/dev/null 2>&1 || fail "$f can't be decoded"; done < <(find k8s -name '*.b64')
[ "$(grep -c '^- \*\*Open lab:\*\*' k8s/PROGRESS.md)" = 1 ] || fail "PROGRESS.md needs exactly one Open lab line"
grep -q '^## Next lab' k8s/PROGRESS.md || fail "PROGRESS.md has no Next lab"

# Spoilers and private details, outside the encoded files and the old Helm proofs.
files=$(find . -path ./.git -prune -o -path ./helm -prune -o -type f ! -name '*.b64' -print)
while IFS= read -r x; do fail "plain flag: $x"; done \
  < <(echo "$files" | xargs grep -nE 'FLAG\{[a-z0-9-]+\}' 2>/dev/null | grep -v 'the-lesson-in-a-few-words')
while IFS= read -r x; do fail "looks like an address: $x"; done \
  < <(echo "$files" | xargs grep -nE '(^|[^0-9.])(10|192\.168|172\.(1[6-9]|2[0-9]|3[01]))(\.[0-9]{1,3}){2,3}([^0-9]|$)|[A-Za-z0-9._-]+@[A-Za-z0-9-]+\.[a-z]{2,}' 2>/dev/null)
while IFS= read -r x; do fail "plain solution: $x"; done < <(find k8s \( -name 'solution*.md' -o -name 'answers*.md' \))

if [ "$bad" -eq 0 ]; then echo "OK: the record is complete."; else echo "$bad to fix."; exit 1; fi
