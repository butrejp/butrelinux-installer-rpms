#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/sources/upstream.env"

TOPDIR="$ROOT/_rpmbuild"
RPM_ROOT="$TOPDIR/RPMS"
REPO_DIR="$ROOT/repo/$TARGET/$ARCH"

command -v createrepo_c >/dev/null || {
    echo "createrepo_c is required. Install it with DNF." >&2
    exit 1
}

mkdir -p "$REPO_DIR"

mapfile -d '' RPMS < <(
    find "$RPM_ROOT" -type f -name '*.rpm' -print0
)

if (( ${#RPMS[@]} == 0 )); then
    echo "No RPMs found. Run scripts/build-rpms.sh first." >&2
    exit 1
fi

for rpm in "${RPMS[@]}"; do
    cp -f "$rpm" "$REPO_DIR/"
done

createrepo_c --update --checksum sha256 "$REPO_DIR"

echo
echo "Repository generated at:"
echo "$REPO_DIR"
echo
echo "Metadata:"
test -s "$REPO_DIR/repodata/repomd.xml"
echo "$REPO_DIR/repodata/repomd.xml"
