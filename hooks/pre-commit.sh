#!/bin/sh

RED='\033[0;31m'
NC='\033[0m' # No Color

echo "Running pre-commit checks..."

# Get list of staged .dart files (excluding deleted files)
STAGED_FILES=$(git diff --cached --name-only --diff-filter=d | grep '^language-translator/lib/.*\.dart$' | grep -v '\.g\.dart$')

# Check comment spacing
echo "Checking comment spacing..."
if [ -z "$STAGED_FILES" ]; then
  echo "No Dart files to check."
else
  # Only check on files that are actually changed in this commit
  # Added -H to force printing the filename even if only one file is checked
  violations=$(echo "$STAGED_FILES" | xargs grep -HnE '//[^ /]' | grep -v 'https://' 2>/dev/null)

  if [ -n "$violations" ]; then
    echo "${RED}Found comments without a space after '//':${NC}"
    echo "${RED}$violations${NC}"
    echo "${RED}Commit rejected. Please fix comment spacing.${NC}"
    exit 1
  fi
fi

# Format check
echo "Checking formatting..."
# Note: dart format should run on the entire lib directory to ensure consistency
dart format --output=none --set-exit-if-changed language-translator/lib
if [ $? -ne 0 ]; then
  echo "${RED}Formatting issues detected. Run: dart format .${NC}"
  exit 1
fi

# Analyze
echo "Analyzing..."
dart analyze language-translator > /dev/null
if [ $? -ne 0 ]; then
  echo "${RED}Analysis issues detected.${NC}"
  echo "${RED}Run 'dart analyze' to see details.${NC}"
  exit 1
fi

# Empty line check
echo "Checking for 2 or more consecutive empty lines..."
error_found=0

# Use STAGED_FILES filtered above to avoid errors reading deleted files
for file in $STAGED_FILES; do
  if ! awk 'BEGIN { blank=0 } /^\s*$/ { blank++; if (blank >= 2) { exit 1 } } !/^\s*$/ { blank=0 }' "$file"; then
    echo "${RED}$file contains 2 or more consecutive empty lines.${NC}"
    error_found=1
  fi
done

if [ $error_found -eq 1 ]; then
  echo "${RED}Commit blocked due to empty line violations.${NC}"
  exit 1
fi

# Done
echo "All checks passed!"
exit 0