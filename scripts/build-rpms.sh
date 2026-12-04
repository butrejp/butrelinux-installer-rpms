#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/sources/upstream.env"

SRC="$ROOT/_sources/installer"
TOPDIR="$ROOT/_rpmbuild"
SOURCE_ARCHIVE="$TOPDIR/SOURCES/installer-src.tar.gz"

if [[ ! -d "$SRC/.git" ]]; then
    echo "Run scripts/fetch-sources.sh first." >&2
    exit 1
fi

if [[ "$(git -C "$SRC" rev-parse HEAD)" != "$INSTALLER_REF" ]]; then
    echo "Installer checkout does not match the configured pin." >&2
    exit 1
fi

if [[ "$(git -C "$SRC/fisherman" rev-parse HEAD)" != "$FISHERMAN_REF" ]]; then
    echo "Fisherman checkout does not match the configured pin." >&2
    exit 1
fi

if [[ "$(uname -m)" != "$ARCH" ]]; then
    echo "Build host must be $ARCH; found $(uname -m)." >&2
    exit 1
fi

mkdir -p \
    "$TOPDIR/BUILD" \
    "$TOPDIR/BUILDROOT" \
    "$TOPDIR/RPMS" \
    "$TOPDIR/SOURCES" \
    "$TOPDIR/SPECS" \
    "$TOPDIR/SRPMS"

SOURCE_DATE_EPOCH="$(git -C "$SRC" show -s --format=%ct "$INSTALLER_REF")"

# Include the populated submodule, but not Git metadata.
tar \
    --sort=name \
    --mtime="@${SOURCE_DATE_EPOCH}" \
    --owner=0 \
    --group=0 \
    --numeric-owner \
    --exclude-vcs \
    -cf - \
    -C "$ROOT/_sources" installer \
    | gzip -n > "$SOURCE_ARCHIVE"

cp "$ROOT/packages/fisherman/fisherman.spec" \
    "$TOPDIR/SPECS/fisherman.spec"

cp "$ROOT/packages/tuna-installer-kde/tuna-installer-kde.spec" \
    "$TOPDIR/SPECS/tuna-installer-kde.spec"

rpmbuild -ba \
    --define "_topdir $TOPDIR" \
    --define "_target_cpu $ARCH" \
    "$TOPDIR/SPECS/fisherman.spec"

rpmbuild -ba \
    --define "_topdir $TOPDIR" \
    --define "_target_cpu $ARCH" \
    "$TOPDIR/SPECS/tuna-installer-kde.spec"

echo
echo "Built RPMs:"
find "$TOPDIR/RPMS" -type f -name '*.rpm' -print | sort
