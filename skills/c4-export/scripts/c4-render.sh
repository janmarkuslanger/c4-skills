#!/usr/bin/env bash
# Render C4 diagrams to SVG or PNG.
#
# Usage:
#   c4-render.sh [-f svg|png] [-o outdir] <input>...
#
# Inputs:
#   *.dsl         Structurizr workspace: every view is exported (C4-PlantUML) and rendered
#   *.puml        PlantUML file
#   *.mmd         Mermaid file
#   *.md          Markdown: every ```mermaid and ```plantuml block is rendered
#                 (<name>-1.svg, <name>-2.svg, ...)
#
# Tools used (first one found wins):
#   PlantUML: `plantuml` on PATH, else Java + plantuml.jar (downloaded once into a cache)
#   Mermaid:  `mmdc` on PATH, else `npx @mermaid-js/mermaid-cli`
set -euo pipefail

PLANTUML_VERSION="${C4_PLANTUML_VERSION:-1.2026.10}"
MERMAID_CLI_VERSION="${C4_MERMAID_CLI_VERSION:-11}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/c4-skills"

format=svg
outdir=""
usage() { sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }

while getopts "f:o:h" opt; do
  case "$opt" in
    f) format="$OPTARG" ;;
    o) outdir="$OPTARG" ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -ge 1 ]] || usage
[[ "$format" == svg || "$format" == png ]] || { echo "error: format must be svg or png" >&2; exit 2; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

PLANTUML=()
ensure_plantuml() {
  [[ ${#PLANTUML[@]} -gt 0 ]] && return
  if command -v plantuml >/dev/null 2>&1; then
    PLANTUML=(plantuml)
    return
  fi
  command -v java >/dev/null 2>&1 || { echo "error: PlantUML needs Java (or a plantuml binary)" >&2; exit 3; }
  local jar="$CACHE_DIR/plantuml-$PLANTUML_VERSION.jar"
  if [[ ! -f "$jar" ]]; then
    echo "Downloading PlantUML $PLANTUML_VERSION into $CACHE_DIR (one time)..." >&2
    mkdir -p "$CACHE_DIR"
    curl -fsSL -o "$jar.tmp" \
      "https://repo1.maven.org/maven2/net/sourceforge/plantuml/plantuml/$PLANTUML_VERSION/plantuml-$PLANTUML_VERSION.jar"
    mv "$jar.tmp" "$jar"
  fi
  PLANTUML=(java -Djava.awt.headless=true -jar "$jar")
}

render_puml() { # <file.puml> <outdir>
  local src="$1" dest="$2" input="$1"
  if ! command -v dot >/dev/null 2>&1; then
    # No Graphviz: use PlantUML's built-in layout engine.
    mkdir -p "$work/smetana"
    input="$work/smetana/$(basename "$src")"
    sed 's/^@startuml.*/&\n!pragma layout smetana/' "$src" > "$input"
  fi
  ensure_plantuml
  "${PLANTUML[@]}" -charset UTF-8 "-t$format" -o "$dest" "$input" 2> >(grep -v -E '^(Picked up)' >&2)
}

render_mmd() { # <file.mmd> <out-file>
  local args=(-i "$1" -o "$2" -b white)
  if [[ -n "${PUPPETEER_EXECUTABLE_PATH:-}" ]]; then
    # Containers often need --no-sandbox.
    printf '{"args":["--no-sandbox"]}' > "$work/puppeteer.json"
    args+=(-p "$work/puppeteer.json")
  fi
  if command -v mmdc >/dev/null 2>&1; then
    mmdc "${args[@]}" >/dev/null
  else
    npx -y "@mermaid-js/mermaid-cli@$MERMAID_CLI_VERSION" "${args[@]}" >/dev/null
  fi
  echo "$2"
}

extract_blocks() { # <file.md> <lang> <prefix>  -> writes <prefix>-N.<ext>, prints paths
  awk -v lang="$2" -v prefix="$3" '
    $0 ~ "^```[ ]*" lang "[ ]*$" { n++; inside=1; file=sprintf("%s-%d.%s", prefix, n, (lang=="mermaid" ? "mmd" : "puml")); next }
    inside && /^```/ { inside=0; close(file); print file; next }
    inside { print > file }
  ' "$1"
}

for input in "$@"; do
  [[ -f "$input" ]] || { echo "error: not found: $input" >&2; exit 2; }
  dest="${outdir:-$(dirname "$input")}"
  mkdir -p "$dest"
  dest="$(cd "$dest" && pwd)"
  base="$(basename "${input%.*}")"

  case "$input" in
    *.dsl)
      mkdir -p "$work/$base"
      bash "$SCRIPT_DIR/c4-structurizr.sh" export "$input" plantuml "$work/$base" >/dev/null
      for f in "$work/$base"/*.puml; do
        render_puml "$f" "$dest"
        echo "$dest/$(basename "${f%.puml}").$format"
      done
      ;;
    *.puml|*.plantuml|*.pu)
      render_puml "$input" "$dest"
      echo "$dest/$base.$format"
      ;;
    *.mmd|*.mermaid)
      render_mmd "$input" "$dest/$base.$format"
      ;;
    *.md|*.markdown)
      found=0
      while IFS= read -r f; do
        found=1; render_mmd "$f" "$dest/$(basename "${f%.mmd}").$format"
      done < <(extract_blocks "$input" mermaid "$work/$base")
      while IFS= read -r f; do
        found=1; render_puml "$f" "$dest"; echo "$dest/$(basename "${f%.puml}").$format"
      done < <(extract_blocks "$input" plantuml "$work/$base-puml")
      [[ $found == 1 ]] || echo "warning: no mermaid/plantuml blocks in $input" >&2
      ;;
    *)
      echo "error: unsupported input: $input" >&2; exit 2 ;;
  esac
done
