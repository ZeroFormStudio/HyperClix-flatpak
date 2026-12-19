#!/usr/bin/env bash
# Regenerate offline Cargo & pnpm Flatpak sources for a given HyperClix ref (tag or commit).
# Usage: ./generate-sources.sh <git-ref e.g. v0.2.2 or commit-sha>
set -euo pipefail

REF="${1:?Usage: $0 <tag-or-commit-sha>}"
REPO="https://github.com/ZeroFormStudio/HyperClix"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

echo "==> Cloning ${REPO} at ${REF}"
git clone --depth 1 "$REPO" "$WORKDIR/src"
git -C "$WORKDIR/src" fetch --depth 1 origin "$REF"
git -C "$WORKDIR/src" checkout FETCH_HEAD
COMMIT="$(git -C "$WORKDIR/src" rev-parse HEAD)"
echo "Resolved commit: ${COMMIT}"

echo "==> Generating cargo-sources.json"
curl -fsSL \
  https://raw.githubusercontent.com/flatpak/flatpak-builder-tools/master/cargo/flatpak-cargo-generator.py \
  -o "$WORKDIR/flatpak-cargo-generator.py"
uv run --with aiohttp --with tomlkit python3 \
  "$WORKDIR/flatpak-cargo-generator.py" \
  "$WORKDIR/src/Cargo.lock" \
  -o cargo-sources.json

echo "==> Generating pnpm-sources.json"
uvx --from "git+https://github.com/flatpak/flatpak-builder-tools.git#subdirectory=node" \
  flatpak-node-generator pnpm "$WORKDIR/src/ui/pnpm-lock.yaml" \
  -o pnpm-sources.json

echo "==> Done! Update commit/tag in xyz.zeroform.HyperClix.yml to ${COMMIT}"
