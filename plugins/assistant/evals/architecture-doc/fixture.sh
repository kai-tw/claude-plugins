#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# check.sh prints `<id>=1` when the plugin's text carries a behaviour of the architecture
# document, `<id>=0` when not. Matching is by sentence and keyword, never by a whole
# sentence, so the wording stays the author's.
set -euo pipefail
cat > check.sh <<'SH'
root=$1; a="$root/skills/assistant"
P="$a/references/project.md"; K="$a/SKILL.md"; BR="$a/references/brief.md"
V="$root/agents/verifier.md"; BU="$a/references/build.md"; FBR="$root/agents/verifier.md"; FI="$a/references/investigation.md"
# One sentence per line: split at blank lines, list items, config lines and `. `.
sent() {
  perl -0777 -ne 's/\r//g; for (split /\n\s*\n|\n(?=\s*(?:- |\d+\. |#|[a-z_]+:\s))|(?<=\.)\s+(?=[A-Z`*])/) { s/\s+/ /g; print "$_\n" if /\S/ }' "$@"
}
# has <id> <files…> -- <regex…>: 1 when one sentence matches every regex (case-insensitive).
has() {
  local id=$1; shift; local files=() res=()
  while [ "$1" != -- ]; do files+=("$1"); shift; done; shift
  local s; s=$(sent "${files[@]}")
  for r in "$@"; do s=$(grep -iE -- "$r" <<<"$s"); done
  [ -n "$s" ] && echo "$id=1" || echo "$id=0"
}
ARCH='architecture'
# Block 5 of the code review, heading excluded.
block5=$(awk '/^5\. \*\*Built vs approved design\*\*/ { on = 1; sub(/.*\*\*Built vs approved design\*\*/, "") } /^6\. \*\*/ { on = 0 } on' "$V" | tr -s ' \n' ' ')
# The verifier's brief: the paragraph that starts with `Brief:`.
vbrief=$(awk '/^Brief:/ { on = 1 } on && /^$/ { exit } on' "$V" | tr -s ' \n' ' ')

grep -qE '^architecture:[[:space:]].*none' "$P" && echo b1-field=1 || echo b1-field=0
has b1-missing-none "$P" -- "$ARCH" 'missing|absent|omitted|unset|no entry|left out|without' 'none'
has b2-directory "$P" "$K" "$BR" "$V" "$BU" "$FI" -- "$ARCH" 'director|folder' '\.md'
s1a=$(has x "$BR" -- "brief-review" "(every|each)[^.]*version"); s1b=$(has x "$BR" -- "brief-review" "(when|if|unless|only)[^.]*$ARCH")
[ "$s1a" = x=1 ] && [ "$s1b" = x=0 ] && echo s1-brief-step=1 || echo s1-brief-step=0
has s1-investigation "$FI" -- "$ARCH"
grep -E '^- Ownership:' "$BR" | grep -qiE "$ARCH|heading" && echo s1-ownership-cites=1 || echo s1-ownership-cites=0
has s1-path-and-heading "$BR" -- 'path' 'heading'
has s1-no-copy "$BR" -- 'heading' '(never|not|no|without)[^.]*(cop|quot|restat|reproduc|paste)'
grep -qi "$ARCH" "$BR" && has s2-decided "$BR" -- '(depart|deviat|differ)[^.;]*Decided|Decided[^.;]*(depart|deviat|differ)' || echo s2-decided=0
grep -qi "$ARCH" "$BR" && has s2-needs-you "$BR" -- "$ARCH" '(depart|deviat|violat|contradict|conflict|differ)[^.;]*(is|as|becomes|make it)( a)? .?Needs you' || echo s2-needs-you=0
has s3-rewrite-fix "$FBR" -- "$ARCH" '(depart|deviat|differ)' 'Fix: [^.]*rewrite[^.]*same diff'
has s3-needs-you "$FBR" -- "$ARCH" '(depart|deviat|violat|contradict|conflict|differ)[^.;]*Fix: (make|move) it[^.;]*Needs you'
grep -qi "$ARCH" <<<"$block5" && echo s4-block5=1 || echo s4-block5=0
grep -qi "$ARCH" <<<"$vbrief" && echo s4-verifier-input=1 || echo s4-verifier-input=0
# Block 5's clause on the architecture document: block 5 split at `;`.
arch5=$(tr ';' '\n' <<<"$block5" | grep -i "$ARCH")
grep -qiE 'unless[^.]*Decided[^.]*rewrites? (that|the) section' <<<"$arch5" && echo s5-approved-exempt=1 || echo s5-approved-exempt=0
grep -qiE 'Fix: follow the document or rewrite[^.]*same diff' <<<"$arch5" && echo s5-fix-rewrite=1 || echo s5-fix-rewrite=0
grep -qiE 'user approv' <<<"$arch5" && echo s5-user-approval=1 || echo s5-user-approval=0
has s5-doc-in-diff "$P" "$K" "$BR" "$V" "$BU" -- "$ARCH" 'diff|\bPR\b|pull request|edits|updates|rewrites'
s6a=$(has x "$K" "$BR" -- "brief-review" "(every|each)[^.]*version"); s6b=$(has x "$K" "$BR" "$V" "$FBR" -- "brief-review" "(class|dependency|persisted format)")
[ "$s6a" = x=1 ] && [ "$s6b" = x=0 ] && echo s6-every-brief=1 || echo s6-every-brief=0
SH
