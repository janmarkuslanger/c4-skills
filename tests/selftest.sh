#!/usr/bin/env bash
# Self-test for this repository: skill metadata, DSL template, reference examples.
#   bash tests/selftest.sh            # validate only
#   bash tests/selftest.sh --render   # also render all examples to images
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
scripts="$repo/skills/c4-export/scripts"
fail=0

echo "== Skill metadata"
for f in "$repo"/skills/*/SKILL.md; do
  dir="$(basename "$(dirname "$f")")"
  name="$(sed -n 's/^name: *//p' "$f" | head -1)"
  if [[ "$(head -1 "$f")" != "---" || "$name" != "$dir" ]] || ! grep -q '^description: .\{20,\}' "$f"; then
    echo "FAIL $f (frontmatter: name must equal folder, description required)"; fail=1
  else
    echo "ok   $dir"
  fi
done

echo "== Workspace template"
sed -e 's/{{SYSTEM_NAME}}/Online Shop/g; s/{{SYSTEM_DESCRIPTION}}/Lets customers buy products./g; s/{{SYSTEM_ID}}/shop/g' \
  "$repo/skills/c4-init/assets/workspace.dsl" > "$tmp/minimal.dsl"
# Uncomment all example lines to check the full template as well.
sed -E 's/^(\s*)# (\s*)((app|db|email|production|component|systemLandscape|deployment|dynamic|deploymentNode|containerInstance|user ->|shop|include|autolayout|tags|\}).*)$/\1\2\3/' \
  "$tmp/minimal.dsl" > "$tmp/full.dsl"
bash "$scripts/c4-structurizr.sh" validate "$tmp/minimal.dsl" || fail=1
bash "$scripts/c4-structurizr.sh" validate "$tmp/full.dsl" || fail=1

echo "== Structurizr reference examples"
python3 - "$repo/skills/c4-diagram/references/structurizr.md" "$tmp/reference.dsl" <<'EOF'
import re, sys
text = open(sys.argv[1]).read()
blocks = re.findall(r"```\n(.*?)```", text, re.S)
model, rels, views, deployment = blocks[0], blocks[1], blocks[2], blocks[3]
inner = model.strip()[len("model {"):].rstrip().rstrip("}")
open(sys.argv[2], "w").write(
    'workspace "Reference" {\n!identifiers hierarchical\nmodel {\n'
    + inner + "\n" + rels + "\n" + deployment + "\n}\n" + views + "\n}\n")
EOF
bash "$scripts/c4-structurizr.sh" validate "$tmp/reference.dsl" || fail=1

if [[ "${1:-}" == "--render" ]]; then
  echo "== Render"
  python3 - "$repo/skills/c4-diagram/references" "$tmp/sketches.md" <<'EOF'
import re, sys, pathlib
ref = pathlib.Path(sys.argv[1])
blocks = []
for name, lang in (("mermaid.md", "mermaid"), ("plantuml.md", "plantuml")):
    blocks += re.findall(r"```" + lang + r"\n.*?```", (ref / name).read_text(), re.S)
pathlib.Path(sys.argv[2]).write_text("\n\n".join(blocks) + "\n")
EOF
  bash "$scripts/c4-render.sh" -o "$tmp/out" "$tmp/full.dsl" "$tmp/reference.dsl" "$tmp/sketches.md" || fail=1
  if grep -l -i -E 'syntax error|parse error' "$tmp"/out/*.svg; then fail=1; fi
fi

[[ $fail == 0 ]] && echo "ALL OK" || { echo "FAILED"; exit 1; }
