#!/bin/bash
# install-hook.sh — Install guard as a git pre-commit hook
# Usage: bash install-hook.sh [project-path]

set -e

PROJECT_DIR="${1:-.}"
HOOK_FILE="$PROJECT_DIR/.git/hooks/pre-commit"

if [ ! -d "$PROJECT_DIR/.git" ]; then
  echo "Error: $PROJECT_DIR is not a git repository"
  exit 1
fi

mkdir -p "$PROJECT_DIR/.git/hooks"

cat > "$HOOK_FILE" << 'HOOK'
#!/bin/bash
# Guard - Pre-commit security scan powered by Claude Code
# Installed by claude-guard-plugin

echo "🛡️  Guard: Running pre-commit security scan..."

# Check if claude is available
if ! command -v claude &> /dev/null; then
  echo "⚠️  Claude Code not found. Skipping guard scan."
  echo "   Install: https://code.claude.com"
  exit 0
fi

# Run guard on staged files
claude -p "/guard --staged" 2>&1 | tee /tmp/guard-result.txt

# Check if scan found critical issues
if grep -q "Verdict: FAIL" /tmp/guard-result.txt; then
  echo ""
  echo "❌ Guard: CRITICAL issues found. Commit blocked."
  echo "   Run '/guard --fix' in Claude Code to auto-fix."
  echo "   Or use 'git commit --no-verify' to bypass (not recommended)."
  rm -f /tmp/guard-result.txt
  exit 1
fi

rm -f /tmp/guard-result.txt
echo "✅ Guard: All checks passed."
HOOK

chmod +x "$HOOK_FILE"

echo "✅ Guard pre-commit hook installed at: $HOOK_FILE"
echo ""
echo "How it works:"
echo "  - Every 'git commit' will trigger a security scan"
echo "  - Critical issues will block the commit"
echo "  - Use 'git commit --no-verify' to bypass (not recommended)"
echo ""
echo "To uninstall: rm $HOOK_FILE"
