#!/usr/bin/env bash
# Reads one thing from a lab's encoded solution and shows nothing else.
#   peek.sh lab-04 hint 2                 print hint 2 only
#   peek.sh lab-04 flag 'FLAG{...}'       say whether a flag is right
set -euo pipefail
cd "$(dirname "$0")/../labs"
f=$(ls -d "${1:?lab, such as lab-04}"-*/solution.b64 2>/dev/null | head -n1)
[ -n "$f" ] || { echo "No solution found for $1."; exit 1; }
case "${2:-}" in
  hint) base64 -d "$f" | sed -n '/^Hints:/,/^$/p' | grep "^${3:?hint number}\. " || echo "There is no hint $3." ;;
  flag) if base64 -d "$f" | grep -qxF "Flag: ${3:?flag}"; then echo "Right."; else echo "Not the flag."; fi ;;
  *) echo "Usage: peek.sh LAB hint N | peek.sh LAB flag 'FLAG{...}'"; exit 1 ;;
esac
