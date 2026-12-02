
#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(dirname "$SCRIPT_DIR")

PATCH_FILE="$PROJECT_DIR/patches/freebsd/0001-freebsd-port.patch"
COMMIT_FILE="$PROJECT_DIR/config/upstream-commit"
UPSTREAM_URL="https://github.com/batocera-linux/batocera-emulationstation.git"

DESTINATION=${1:-"$PROJECT_DIR/../emulationstation"}
UPSTREAM_COMMIT=$(cat "$COMMIT_FILE")

if [ ! -f "$PATCH_FILE" ]; then
    echo "ERROR: Patch file not found: $PATCH_FILE" >&2
    exit 1
fi

if [ -d "$DESTINATION" ]; then
    echo "Using existing repository: $DESTINATION"

    if ! git -C "$DESTINATION" rev-parse --git-dir >/dev/null 2>&1; then
        echo "ERROR: Destination is not a Git repository." >&2
        exit 1
    fi

    CURRENT_COMMIT=$(git -C "$DESTINATION" rev-parse HEAD)

    if [ "$CURRENT_COMMIT" != "$UPSTREAM_COMMIT" ]; then
        echo "ERROR: Upstream commit mismatch." >&2
        echo "Expected: $UPSTREAM_COMMIT" >&2
        echo "Found:    $CURRENT_COMMIT" >&2
        exit 1
    fi

    if git -C "$DESTINATION" apply --reverse --check "$PATCH_FILE" >/dev/null 2>&1; then
        echo "Patch is already applied."
        exit 0
    fi

    STATUS=$(git -C "$DESTINATION" status --porcelain --untracked-files=all)

    if [ -n "$STATUS" ]; then
        echo "ERROR: Repository contains local modifications." >&2
        echo "$STATUS" >&2
        echo "Refusing to modify this repository." >&2
        exit 1
    fi
else
    echo "Cloning upstream repository..."

    mkdir -p "$(dirname "$DESTINATION")"

    git clone --no-checkout "$UPSTREAM_URL" "$DESTINATION"
    git -C "$DESTINATION" checkout --detach "$UPSTREAM_COMMIT"
fi

echo "Initializing submodules..."
git -C "$DESTINATION" submodule update --init --recursive

echo "Checking patch applicability..."
git -C "$DESTINATION" apply --check "$PATCH_FILE"

echo "Applying FreeBSD patches..."
git -C "$DESTINATION" apply "$PATCH_FILE"

git -C "$DESTINATION" diff --check

echo "FreeBSD port successfully applied."
echo "Source directory: $DESTINATION"
