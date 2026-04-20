#!/bin/sh
# Prevent committing APK/AAB files
# This file is placed at repository root as githooks-pre-commit.sh.
# To enable hooks, run the included install script which will set core.hooksPath to .githooks,
# or copy this file to .git/hooks/pre-commit.
STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM)
for file in $STAGED_FILES; do
  case "$file" in
    *.apk|*.aab)
      echo "Error: Committing Android binary files (*.apk, *.aab) is forbidden. Remove $file from the commit."
      exit 1
      ;;
  esac
done
exit 0
