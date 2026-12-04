#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/sources/upstream.env"

SOURCE_ROOT="$ROOT/_sources"
SRC="$SOURCE_ROOT/installer"

mkdir -p "$SOURCE_ROOT"

if [[ ! -d "$SRC/.git" ]]; then
    git clone --no-checkout "$INSTALLER_REPO" "$SRC"
fi

git -C "$SRC" fetch origin "$INSTALLER_REF"
git -C "$SRC" checkout --detach FETCH_HEAD

git -C "$SRC" submodule sync --recursive
git -C "$SRC" submodule update --init --recursive

ACTUAL_INSTALLER="$(git -C "$SRC" rev-parse HEAD)"
ACTUAL_FISHERMAN="$(git -C "$SRC/fisherman" rev-parse HEAD)"

if [[ "$ACTUAL_INSTALLER" != "$INSTALLER_REF" ]]; then
    echo "Installer revision mismatch." >&2
    exit 1
fi

if [[ "$ACTUAL_FISHERMAN" != "$FISHERMAN_REF" ]]; then
    echo "Fisherman submodule revision mismatch." >&2
    echo "Expected: $FISHERMAN_REF" >&2
    echo "Actual:   $ACTUAL_FISHERMAN" >&2
    exit 1
fi

test -s "$SRC/fisherman/fisherman/go.mod"
test -s "$SRC/fisherman/data/images.json"
test -s "$SRC/frontends/kde/CMakeLists.txt"
test -d "$SRC/shared"

printf 'Installer: %s\n' "$ACTUAL_INSTALLER"
printf 'Fisherman: %s\n' "$ACTUAL_FISHERMAN"
