#!/bin/sh

RED='\033[0;31m'
NC='\033[0m' # No Color

echo "Setting up Git pre-commit hook..."

# Find the Git root directory
GIT_ROOT=$(git rev-parse --show-toplevel 2>/dev/null)

if [ -z "$GIT_ROOT" ]; then
  echo "Not inside a git repository!"
  exit 1
fi

HOOKS_DIR="$GIT_ROOT/.git/hooks"
# Allow running from anywhere by finding the script's directory
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
SOURCE_HOOK="$SCRIPT_DIR/pre-commit.sh"
TARGET_HOOK="$HOOKS_DIR/pre-commit"

# Check if source hook exists
if [ ! -f "$SOURCE_HOOK" ]; then
  echo "File $SOURCE_HOOK not found!"
  exit 1
fi

# Create hooks dir if it doesn't exist
mkdir -p "$HOOKS_DIR"

# Copy hook file
rm -f "$TARGET_HOOK"
if cp "$SOURCE_HOOK" "$TARGET_HOOK"; then
  echo "Hook copied to $TARGET_HOOK"
else
  echo "${RED}Failed to copy hook to $TARGET_HOOK${NC}"
  exit 1
fi

# Set execute permission
if chmod +x "$TARGET_HOOK"; then
  echo "Executable permission set on $TARGET_HOOK"
else
  echo "${RED}Failed to set execute permission on $TARGET_HOOK${NC}"
  exit 1
fi

echo "Git pre-commit hook has been installed!"
