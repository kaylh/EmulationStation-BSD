
#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(dirname "$SCRIPT_DIR")

PATCH_FILE="$PROJECT_DIR/patches/freebsd/0001-freebsd-port.patch"
COMMIT_FILE="$PROJECT_DIR/config/upstream-commit"

DESTINATION=${1:-"$PROJECT_DIR/../emulationstation"}
UPSTREAM_COMMIT=$(cat "$COMMIT_FILE")

if [ ! -f "$PATCH_FILE" ]; then
    echo "ERROR: Patch file not found." >&2
    exit 1
fi

if ! git -C "$DESTINATION" rev-parse --git-dir >/dev/null 2>&1; then
    echo "ERROR: Git repository not found: $DESTINATION" >&2
    exit 1
fi

CURRENT_COMMIT=$(git -C "$DESTINATION" rev-parse HEAD)

if [ "$CURRENT_COMMIT" != "$UPSTREAM_COMMIT" ]; then
    echo "ERROR: Upstream commit mismatch." >&2
    exit 1
fi

if git -C "$DESTINATION" apply --check "$PATCH_FILE" >/dev/null 2>&1; then
    echo "OK: Patch can be applied."
elif git -C "$DESTINATION" apply --reverse --check "$PATCH_FILE" >/dev/null 2>&1; then
    echo "OK: Patch is already applied."
else
    echo "ERROR: Patch cannot be applied in the current repository state." >&2
    exit 1
fi

echo "Upstream commit: $CURRENT_COMMIT"
echo "Patch verification completed."
