#!/bin/bash
set -euo pipefail

# Only run in Claude Code remote (web) sessions
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

echo "ScreenTime iOS project — no external dependencies to install."
echo "This project requires Xcode on macOS to build and test."
echo "Ensure you have Xcode 15+ and iOS 17+ SDK installed locally."
