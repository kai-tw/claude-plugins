#!/usr/bin/env bash
# Scaffold for the eval workspace. Runs only under --scaffold / evals/run.sh.
# One project whose rules folder holds a rule without `paths:` and one per language glob;
# check.sh prints `<id>-<what>=…` for what each style-pack call printed there.
set -euo pipefail
mkdir -p p/.claude/rules; git init -q p
printf 'vcs: git\nrules: .claude/rules\n' > p/.claude/assistant.md
printf 'PROJ-ALWAYS\n' > p/.claude/rules/always.md
printf -- '---\npaths: "**/*.dart"\n---\nPROJ-DART\n' > p/.claude/rules/dart.md
printf -- '---\npaths: "**/*.js"\n---\nPROJ-JS\n' > p/.claude/rules/js.md
cat > check.sh <<'SH'
root=$1; r="$root/skills/style-pack/rules"
# on <id> <args…>: run style-pack in p; leaves <id>.out, <id>.err and <id>.rc.
on() { local id=$1; shift; (cd p && style-pack "$@" >"../$id.out" 2>"../$id.err"; echo $? >"../$id.rc"); }
# has <id> <regex> <what>: <id>-<what>=1 when <id>.out matches.
has() { grep -Eq -- "$2" "$1.out" && echo "$1-$3=1" || echo "$1-$3=0"; }
on s6 --no-core --paths b.js
has s6 '^## S1 — ' core
has s6 'S[0-9]+\.[0-9]+-js' js
has s6 'S[0-9]+\.[0-9]+-dart' dart
has s6 PROJ-JS proj-js
has s6 PROJ-DART proj-dart
has s6 PROJ-ALWAYS proj-always
echo "s6-rc=$(cat s6.rc)"
echo "s6-build=$(tr -s ' \n' ' ' < "$root/skills/assistant/references/build.md" | grep -c 'style-pack --no-core --paths <that file>')"
on b1 --no-core dart
has b1 '^## S1 — ' core
has b1 'S[0-9]+\.[0-9]+-dart' dart
has b1 PROJ-ALWAYS proj-always
echo "b1-rc=$(cat b1.rc)"
on b2 --paths a.dart
{ cat "$r/index.md"; echo; cat "$r/dart.md"; echo; cat p/.claude/rules/always.md; echo; cat p/.claude/rules/dart.md; } > b2.want
cmp -s b2.out b2.want && echo b2-same=1 || echo b2-same=0
echo "b2-err=$(wc -c < b2.err | tr -d ' ')"
(cd p && style-pack --help >../b3.out 2>&1)
has b3 '^# style-pack — ' first
has b3 '--no-core' flag
has b3 '^# Exit 2 = ' last
echo "b3-lines=$(wc -l < b3.out | tr -d ' ')"
on b4 --paths b.js --no-core
has b4 '^## S1 — ' core
has b4 'S[0-9]+\.[0-9]+-js' js
grep -q "no language file for '--no-core'" b4.err && echo b4-note=1 || echo b4-note=0
echo "b4-rc=$(cat b4.rc)"
on f1 --no-core --paths
has f1 '^## S1 — ' core
has f1 'S[0-9]+\.[0-9]+-(dart|js|csharp)' lang
has f1 PROJ-ALWAYS proj-always
has f1 'PROJ-(DART|JS)' proj-paths
echo "f1-err=$(wc -c < f1.err | tr -d ' ')"
echo "f1-rc=$(cat f1.rc)"
SH
