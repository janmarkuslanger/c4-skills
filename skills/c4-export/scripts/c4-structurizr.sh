#!/usr/bin/env bash
# Validate or export a Structurizr DSL workspace with whatever is available:
#   1. Structurizr CLI on PATH (structurizr-cli)
#   2. Docker (structurizr/cli image)
#   3. Java 17+ and Maven (downloads the Structurizr DSL library once into a cache)
#
# Usage:
#   c4-structurizr.sh validate <workspace.dsl>
#   c4-structurizr.sh export   <workspace.dsl> <plantuml|mermaid|dot> <outdir>
#
# Set C4_STRUCTURIZR_BACKEND=cli|docker|java to force a backend.
set -euo pipefail

STRUCTURIZR_VERSION="${C4_STRUCTURIZR_VERSION:-6.2.4}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/c4-skills/structurizr-$STRUCTURIZR_VERSION"

usage() {
  sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

[[ $# -ge 2 ]] || usage
cmd="$1"; dsl="$2"
[[ -f "$dsl" ]] || { echo "error: workspace not found: $dsl" >&2; exit 2; }
dsl_abs="$(cd "$(dirname "$dsl")" && pwd)/$(basename "$dsl")"
dsl_dir="$(dirname "$dsl_abs")"

format=""; outdir=""
if [[ "$cmd" == "export" ]]; then
  [[ $# -ge 4 ]] || usage
  format="$3"; outdir="$4"
  mkdir -p "$outdir"
  outdir="$(cd "$outdir" && pwd)"
elif [[ "$cmd" != "validate" ]]; then
  usage
fi

cli_format() {
  case "$1" in
    plantuml|c4plantuml) echo "plantuml/c4plantuml" ;;
    *) echo "$1" ;;
  esac
}

pick_backend() {
  if [[ -n "${C4_STRUCTURIZR_BACKEND:-}" ]]; then echo "$C4_STRUCTURIZR_BACKEND"; return; fi
  if command -v structurizr-cli >/dev/null 2>&1; then echo cli; return; fi
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then echo docker; return; fi
  if command -v java >/dev/null 2>&1 && command -v mvn >/dev/null 2>&1; then echo java; return; fi
  if command -v java >/dev/null 2>&1 && [[ -d "$CACHE_DIR/lib" ]]; then echo java; return; fi
  echo none
}

ensure_java_libs() {
  if [[ -d "$CACHE_DIR/lib" ]] && compgen -G "$CACHE_DIR/lib/structurizr-dsl-*.jar" >/dev/null; then
    return
  fi
  echo "Downloading Structurizr DSL $STRUCTURIZR_VERSION into $CACHE_DIR (one time)..." >&2
  mkdir -p "$CACHE_DIR"
  cat > "$CACHE_DIR/pom.xml" <<EOF
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>c4skills</groupId><artifactId>structurizr-deps</artifactId><version>1</version>
  <dependencies>
    <dependency>
      <groupId>com.structurizr</groupId>
      <artifactId>structurizr-dsl</artifactId>
      <version>$STRUCTURIZR_VERSION</version>
    </dependency>
  </dependencies>
</project>
EOF
  mvn -q -f "$CACHE_DIR/pom.xml" dependency:copy-dependencies -DoutputDirectory="$CACHE_DIR/lib" >&2
}

backend="$(pick_backend)"
case "$backend" in
  cli)
    if [[ "$cmd" == validate ]]; then
      structurizr-cli validate -workspace "$dsl_abs"
    else
      structurizr-cli export -workspace "$dsl_abs" -format "$(cli_format "$format")" -output "$outdir"
    fi
    ;;
  docker)
    mounts=(-v "$dsl_dir:/usr/local/structurizr")
    if [[ "$cmd" == validate ]]; then
      docker run --rm "${mounts[@]}" structurizr/cli validate -workspace "/usr/local/structurizr/$(basename "$dsl_abs")"
    else
      docker run --rm "${mounts[@]}" -v "$outdir:/out" structurizr/cli \
        export -workspace "/usr/local/structurizr/$(basename "$dsl_abs")" -format "$(cli_format "$format")" -output /out
    fi
    ;;
  java)
    ensure_java_libs
    if [[ "$cmd" == validate ]]; then
      java -cp "$CACHE_DIR/lib/*" "$SCRIPT_DIR/StructurizrTool.java" validate "$dsl_abs" 2> >(grep -v -E '^(SLF4J|Picked up)' >&2)
    else
      java -cp "$CACHE_DIR/lib/*" "$SCRIPT_DIR/StructurizrTool.java" export "$dsl_abs" "$format" "$outdir" 2> >(grep -v -E '^(SLF4J|Picked up)' >&2)
    fi
    ;;
  *)
    cat >&2 <<'EOF'
error: no way to run Structurizr found. Install one of:
  - Structurizr CLI   https://docs.structurizr.com/cli (e.g. `brew install structurizr-cli`)
  - Docker            then the structurizr/cli image is used
  - Java 17+ and Maven
EOF
    exit 3
    ;;
esac
