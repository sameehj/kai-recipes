#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 recipes/recipes/<name>.yaml" >&2
  exit 1
fi

recipe_path="$1"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repo_root"

if [ ! -f "$recipe_path" ]; then
  echo "Recipe not found: $recipe_path" >&2
  exit 1
fi

NAME=$(yq -r '.name' "$recipe_path")
VERSION=$(yq -r '.version' "$recipe_path")
REPO=$(yq -r '.upstream.repo' "$recipe_path")
REF=$(yq -r '.upstream.ref' "$recipe_path")

WORKDIR="build/${NAME}"
DISTDIR="dist/${NAME}"
mkdir -p "$WORKDIR" "$DISTDIR"

echo "[*] Building ${NAME}@${VERSION}"
echo "[*] Upstream: ${REPO} @ ${REF}"

if [ ! -d "${WORKDIR}/src" ]; then
  git clone "$REPO" "${WORKDIR}/src"
fi

pushd "${WORKDIR}/src" >/dev/null
git fetch --tags >/dev/null
git checkout "$REF"
echo "[*] Commit $(git rev-parse --short HEAD)"

while IFS= read -r cmd; do
  [ -z "$cmd" ] && continue
  echo "[*] $cmd"
  bash -lc "$cmd"
done < <(yq -r '.build.commands[]' "$repo_root/$recipe_path")

popd >/dev/null

programs=()
while IFS= read -r artifact; do
  [ -z "$artifact" ] && continue
  src_path="${WORKDIR}/src/${artifact}"
  if [ ! -f "$src_path" ]; then
    echo "Expected artifact missing: $artifact" >&2
    exit 1
  fi
  mkdir -p "$DISTDIR/${VERSION}"
  cp "$src_path" "$DISTDIR/${VERSION}/"
  programs+=("$(basename "$artifact")")
done < <(yq -r '.outputs.programs[].path' "$recipe_path")

manifest="${DISTDIR}/${VERSION}/manifest.yaml"
license=$(yq -r '.license // ""' "$recipe_path")
{
  echo "apiVersion: kai.package/v1"
  echo "kind: Package"
  echo "metadata:"
  echo "  name: $NAME"
  echo "  version: $VERSION"
  if [ "$license" != "" ] && [ "$license" != "null" ]; then
    echo "  license: $license"
  fi
  echo "upstream:"
  echo "  repo: $REPO"
  echo "  ref: $REF"
  echo "build:"
  echo "  output:"
  for obj in "${programs[@]}"; do
    echo "    - $obj"
  done
  echo "artifacts:"
  echo "  built_at: \"$(date -u +"%Y-%m-%dT%H:%M:%SZ")\""
} >"$manifest"

cp "$recipe_path" "${DISTDIR}/${VERSION}/recipe.yaml"

echo "[✓] Artifacts available under ${DISTDIR}/${VERSION}"
