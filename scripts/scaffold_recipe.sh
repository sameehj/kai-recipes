#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 4 ]; then
  cat <<EOF
Usage: $0 <name> <repo> <ref> <license> [category]
  name     - recipe name (lower-hyphen)
  repo     - upstream git repository URL
  ref      - git tag or commit
  license  - SPDX identifier (e.g. Apache-2.0)
  category - optional comma-separated tags (default: custom)
EOF
  exit 1
fi

NAME="$1"
REPO="$2"
REF="$3"
LICENSE="$4"
CATEGORY="${5:-custom}"

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
recipe_path="${root}/recipes/recipes/${NAME}.yaml"

if [ -f "$recipe_path" ]; then
  echo "Recipe already exists: $recipe_path" >&2
  exit 1
fi

IFS=',' read -r -a tags <<<"$CATEGORY"
cat >"$recipe_path" <<EOF
apiVersion: kai.recipe/v1
name: ${NAME}
version: "0.1.0"
license: ${LICENSE}
upstream:
  repo: ${REPO}
  ref: ${REF}
category: [${CATEGORY}]
build:
  commands:
    - make
outputs:
  programs:
    - path: dist/${NAME}.bpf.o
EOF

echo "Created recipe skeleton at ${recipe_path}"
