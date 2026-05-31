#!/bin/bash
# Claude Memory Sync - Installer
# https://github.com/hvzmmtb4t7-web/claude-memory-sync

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SKILLS_DIR="$HOME/.claude/skills"
INSTALL_DIR="$SKILLS_DIR/memory-sync"

echo -e "${BLUE}📦 Installing Claude Memory Sync...${NC}"
echo ""

# Create directories
mkdir -p "$INSTALL_DIR"

# Download files
echo -e "${YELLOW}Downloading files...${NC}"

curl -sL "https://raw.githubusercontent.com/hvzmmtb4t7-web/claude-memory-sync/main/SKILL.md" -o "$INSTALL_DIR/SKILL.md"
curl -sL "https://raw.githubusercontent.com/hvzmmtb4t7-web/claude-memory-sync/main/memory-sync.sh" -o "$INSTALL_DIR/memory-sync.sh"

# Make executable
chmod +x "$INSTALL_DIR/memory-sync.sh"

# Create symlink for easy access
if [ -d "/usr/local/bin" ]; then
    ln -sf "$INSTALL_DIR/memory-sync.sh" "/usr/local/bin/memory-sync" 2>/dev/null || true
fi

echo -e "${GREEN}✅ Installation complete!${NC}"
echo ""
echo -e "📁 Installed to: ${BLUE}$INSTALL_DIR${NC}"
echo ""
echo -e "Usage:"
echo -e "  ${GREEN}memory-sync backup${NC}    - Backup all memory files"
echo -e "  ${GREEN}memory-sync restore${NC}   - Restore from backup"
echo -e "  ${GREEN}memory-sync push${NC}      - Sync to GitHub Gist"
echo -e "  ${GREEN}memory-sync pull${NC}      - Pull from GitHub Gist"
echo -e "  ${GREEN}memory-sync stats${NC}     - View statistics"
echo ""
echo -e "Optional: Set GitHub token for cloud sync:"
echo -e "  ${YELLOW}export MEMORY_SYNC_TOKEN=\"your_token\"${NC}"
echo ""
echo -e "${BLUE}Happy coding! 🚀${NC}"
