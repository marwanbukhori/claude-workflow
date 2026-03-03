#!/bin/bash
# setup.sh — Install CLAUDECLI Workflow into your project
# Usage: bash setup.sh [target-directory]
#
# If no target is specified, installs into the current directory.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-.}"

echo "🔥 CLAUDECLI Workflow v3.2 — Setup"
echo "Installing into: $(cd "$TARGET" && pwd)"
echo ""

# Copy .claude directory
if [ -d "$TARGET/.claude" ]; then
  echo "⚠️  .claude/ already exists. Merging (won't overwrite existing files)..."
  cp -rn "$SCRIPT_DIR/.claude" "$TARGET/"
else
  cp -r "$SCRIPT_DIR/.claude" "$TARGET/"
fi

# Copy CLAUDE.md template (don't overwrite if exists)
if [ ! -f "$TARGET/CLAUDE.md" ]; then
  cp "$SCRIPT_DIR/CLAUDE.md.template" "$TARGET/CLAUDE.md"
  echo "✅ Created CLAUDE.md (edit with your project details)"
else
  echo "⚠️  CLAUDE.md already exists, skipping (template saved as CLAUDE.md.template)"
  cp "$SCRIPT_DIR/CLAUDE.md.template" "$TARGET/CLAUDE.md.template"
fi

# Create workflow directories
for dir in research study rfc rfc-review jira mr-review audit decisions; do
  mkdir -p "$TARGET/$dir"
done

# Create decisions log if not exists
if [ ! -f "$TARGET/decisions/architecture-decisions.md" ]; then
  cat > "$TARGET/decisions/architecture-decisions.md" << 'EOF'
# Architecture Decisions

<!-- Append entries using /save-decision command -->
<!-- Format: .claude/templates/decision.md -->
EOF
fi

# Add .gitkeep to empty directories
for dir in research study rfc rfc-review jira mr-review audit; do
  if [ -z "$(ls -A "$TARGET/$dir" 2>/dev/null)" ]; then
    touch "$TARGET/$dir/.gitkeep"
  fi
done

# Update .gitignore
if [ -f "$TARGET/.gitignore" ]; then
  grep -qxF "CLAUDE.local.md" "$TARGET/.gitignore" || echo "CLAUDE.local.md" >> "$TARGET/.gitignore"
  grep -qxF "SESSION_CONTEXT.backup.md" "$TARGET/.gitignore" || echo "SESSION_CONTEXT.backup.md" >> "$TARGET/.gitignore"
else
  cat > "$TARGET/.gitignore" << 'EOF'
CLAUDE.local.md
SESSION_CONTEXT.backup.md
EOF
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "Project structure:"
echo "  ├── CLAUDE.md                 ← Edit with your project details"
echo "  ├── .claude/"
echo "  │   ├── rules/workflow.md     ← Command definitions"
echo "  │   ├── agents/               ← 7 specialist agents"
echo "  │   ├── skills/               ← 6 domain skills"
echo "  │   └── templates/            ← 10 document templates"
echo "  ├── research/"
echo "  ├── study/"
echo "  ├── rfc/"
echo "  ├── rfc-review/"
echo "  ├── jira/"
echo "  ├── mr-review/"
echo "  ├── audit/"
echo "  └── decisions/"
echo ""
echo "Next steps:"
echo "  1. Edit CLAUDE.md with your project details"
echo "  2. Create CLAUDE.local.md with your personal preferences"
echo "  3. Start Claude Code → /resume or /clarify"
echo ""
