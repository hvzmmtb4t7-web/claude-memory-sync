#!/bin/bash
# Claude Memory Sync - Backup and restore Claude Code Memory files
# https://github.com/hvzmmtb4t7-web/claude-memory-sync

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Paths
CLAUDE_DIR="$HOME/.claude"
MEMORY_DIR="$CLAUDE_DIR/projects"
BACKUP_DIR="$CLAUDE_DIR/memory-backups"
CONFIG_FILE="$CLAUDE_DIR/memory-sync.conf"

# Load config
load_config() {
    if [ -f "$CONFIG_FILE" ]; then
        source "$CONFIG_FILE"
    fi
}

# Ensure directories exist
init_dirs() {
    mkdir -p "$BACKUP_DIR"
}

# Get all memory directories
get_memory_dirs() {
    find "$MEMORY_DIR" -type d -name "memory" 2>/dev/null
}

# Count memory files
count_memory_files() {
    local count=0
    for dir in $(get_memory_dirs); do
        count=$((count + $(find "$dir" -name "*.md" -type f 2>/dev/null | wc -l)))
    done
    echo "$count"
}

# Get total size
get_memory_size() {
    local size=0
    for dir in $(get_memory_dirs); do
        if [ -d "$dir" ]; then
            size=$((size + $(du -sb "$dir" 2>/dev/null | cut -f1)))
        fi
    done
    echo $((size / 1024))  # KB
}

# Backup command
cmd_backup() {
    echo -e "${BLUE}📦 Backing up Claude Code Memory...${NC}"

    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_path="$BACKUP_DIR/backup_$timestamp"

    mkdir -p "$backup_path"

    local count=0
    for dir in $(get_memory_dirs); do
        if [ -d "$dir" ]; then
            # Get project name from path
            local project=$(echo "$dir" | sed "s|$MEMORY_DIR/||" | sed "s|/memory||")
            local dest="$backup_path/$project"
            mkdir -p "$dest"
            cp -r "$dir"/* "$dest/" 2>/dev/null || true
            count=$((count + 1))
        fi
    done

    # Create manifest
    cat > "$backup_path/manifest.json" << EOF
{
    "timestamp": "$timestamp",
    "date": "$(date -Iseconds)",
    "project_count": $count,
    "file_count": $(count_memory_files),
    "hostname": "$(hostname)",
    "user": "$(whoami)"
}
EOF

    echo -e "${GREEN}✅ Backup complete!${NC}"
    echo -e "   📁 Location: $backup_path"
    echo -e "   📊 Projects: $count"
    echo -e "   📄 Files: $(count_memory_files)"
}

# List backups
cmd_list() {
    echo -e "${BLUE}📋 Available Backups:${NC}"
    echo ""

    if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]; then
        echo -e "${YELLOW}No backups found.${NC}"
        return
    fi

    local i=1
    for backup in $(ls -dt "$BACKUP_DIR"/backup_* 2>/dev/null); do
        local name=$(basename "$backup")
        local manifest="$backup/manifest.json"

        if [ -f "$manifest" ]; then
            local date=$(grep '"date"' "$manifest" | cut -d'"' -f4)
            local projects=$(grep '"project_count"' "$manifest" | grep -o '[0-9]*')
            local files=$(grep '"file_count"' "$manifest" | grep -o '[0-9]*')
            echo -e "  ${GREEN}$i.${NC} $name"
            echo -e "     📅 $date"
            echo -e "     📊 $projects projects, $files files"
        else
            echo -e "  ${GREEN}$i.${NC} $name"
        fi
        echo ""
        i=$((i + 1))
    done
}

# Restore command
cmd_restore() {
    local backup_name="$1"

    if [ -z "$backup_name" ]; then
        echo -e "${YELLOW}Available backups:${NC}"
        cmd_list
        echo ""
        echo -e "Usage: memory-sync restore <backup_name>"
        echo -e "Example: memory-sync restore backup_20260531_120000"
        return 1
    fi

    local backup_path="$BACKUP_DIR/$backup_name"

    if [ ! -d "$backup_path" ]; then
        echo -e "${RED}❌ Backup not found: $backup_name${NC}"
        return 1
    fi

    echo -e "${BLUE}🔄 Restoring from: $backup_name${NC}"

    # Backup current before restore
    echo -e "${YELLOW}Creating safety backup of current state...${NC}"
    cmd_backup

    # Restore
    for project_dir in "$backup_path"/*/; do
        if [ -d "$project_dir" ]; then
            local project=$(basename "$project_dir")
            local dest="$MEMORY_DIR/$project/memory"
            mkdir -p "$dest"
            cp -r "$project_dir"/* "$dest/" 2>/dev/null || true
            echo -e "  ✅ Restored: $project"
        fi
    done

    echo -e "${GREEN}✅ Restore complete!${NC}"
}

# Push to GitHub Gist
cmd_push() {
    load_config

    if [ -z "$MEMORY_SYNC_TOKEN" ]; then
        echo -e "${RED}❌ GitHub token not configured.${NC}"
        echo -e "Set it with: export MEMORY_SYNC_TOKEN='your_token'"
        return 1
    fi

    echo -e "${BLUE}☁️  Pushing memory to GitHub Gist...${NC}"

    # Create backup first
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local temp_dir=$(mktemp -d)

    # Collect all memory files
    for dir in $(get_memory_dirs); do
        if [ -d "$dir" ]; then
            local project=$(echo "$dir" | sed "s|$MEMORY_DIR/||" | sed "s|/memory||")
            cp -r "$dir" "$temp_dir/$project" 2>/dev/null || true
        fi
    done

    # Create tar.gz
    local archive="$temp_dir/memory-sync.tar.gz"
    tar -czf "$archive" -C "$temp_dir" --exclude='memory-sync.tar.gz' .

    # Upload to Gist
    local content=$(base64 -w 0 "$archive")

    if [ -z "$MEMORY_SYNC_GIST_ID" ]; then
        # Create new gist
        local response=$(curl -s -X POST \
            -H "Authorization: token $MEMORY_SYNC_TOKEN" \
            -H "Content-Type: application/json" \
            -d "{
                \"description\": \"Claude Code Memory Sync - $timestamp\",
                \"public\": false,
                \"files\": {
                    \"memory-sync.tar.gz\": {
                        \"content\": \"$content\"
                    }
                }
            }" \
            "https://api.github.com/gists")

        MEMORY_SYNC_GIST_ID=$(echo "$response" | grep '"id"' | head -1 | cut -d'"' -f4)

        # Save config
        echo "MEMORY_SYNC_TOKEN=\"$MEMORY_SYNC_TOKEN\"" > "$CONFIG_FILE"
        echo "MEMORY_SYNC_GIST_ID=\"$MEMORY_SYNC_GIST_ID\"" >> "$CONFIG_FILE"

        echo -e "${GREEN}✅ Created new Gist: $MEMORY_SYNC_GIST_ID${NC}"
    else
        # Update existing gist
        curl -s -X PATCH \
            -H "Authorization: token $MEMORY_SYNC_TOKEN" \
            -H "Content-Type: application/json" \
            -d "{
                \"files\": {
                    \"memory-sync.tar.gz\": {
                        \"content\": \"$content\"
                    }
                }
            }" \
            "https://api.github.com/gists/$MEMORY_SYNC_GIST_ID" > /dev/null

        echo -e "${GREEN}✅ Updated Gist: $MEMORY_SYNC_GIST_ID${NC}"
    fi

    rm -rf "$temp_dir"
    echo -e "${GREEN}✅ Push complete!${NC}"
}

# Pull from GitHub Gist
cmd_pull() {
    load_config

    if [ -z "$MEMORY_SYNC_TOKEN" ] || [ -z "$MEMORY_SYNC_GIST_ID" ]; then
        echo -e "${RED}❌ Not configured. Run 'memory-sync push' first.${NC}"
        return 1
    fi

    echo -e "${BLUE}⬇️  Pulling memory from GitHub Gist...${NC}"

    local temp_dir=$(mktemp -d)
    local archive="$temp_dir/memory-sync.tar.gz"

    # Download gist
    curl -s -L \
        -H "Authorization: token $MEMORY_SYNC_TOKEN" \
        "https://gist.githubusercontent.com/raw/$MEMORY_SYNC_GIST_ID/memory-sync.tar.gz" \
        -o "$archive"

    if [ ! -f "$archive" ]; then
        echo -e "${RED}❌ Failed to download Gist.${NC}"
        rm -rf "$temp_dir"
        return 1
    fi

    # Backup current
    cmd_backup

    # Extract
    tar -xzf "$archive" -C "$temp_dir"

    # Restore
    for project_dir in "$temp_dir"/*/; do
        if [ -d "$project_dir" ] && [ "$(basename "$project_dir")" != "memory-sync.tar.gz" ]; then
            local project=$(basename "$project_dir")
            local dest="$MEMORY_DIR/$project/memory"
            mkdir -p "$dest"
            cp -r "$project_dir"/* "$dest/" 2>/dev/null || true
            echo -e "  ✅ Restored: $project"
        fi
    done

    rm -rf "$temp_dir"
    echo -e "${GREEN}✅ Pull complete!${NC}"
}

# Stats command
cmd_stats() {
    echo -e "${BLUE}📊 Claude Code Memory Statistics${NC}"
    echo ""

    local project_count=0
    local file_count=0
    local total_size=0

    for dir in $(get_memory_dirs); do
        if [ -d "$dir" ]; then
            project_count=$((project_count + 1))
            local files=$(find "$dir" -name "*.md" -type f 2>/dev/null | wc -l)
            file_count=$((file_count + files))
            total_size=$((total_size + $(du -sb "$dir" 2>/dev/null | cut -f1)))
        fi
    done

    echo -e "  📁 Projects with memory: ${GREEN}$project_count${NC}"
    echo -e "  📄 Total memory files:   ${GREEN}$file_count${NC}"
    echo -e "  💾 Total size:           ${GREEN}$((total_size / 1024)) KB${NC}"
    echo ""

    # Backup stats
    if [ -d "$BACKUP_DIR" ]; then
        local backup_count=$(ls -d "$BACKUP_DIR"/backup_* 2>/dev/null | wc -l)
        local backup_size=$(du -sb "$BACKUP_DIR" 2>/dev/null | cut -f1)
        echo -e "  📦 Backups:              ${GREEN}$backup_count${NC}"
        echo -e "  💾 Backup size:          ${GREEN}$((backup_size / 1024)) KB${NC}"
    fi

    echo ""
    echo -e "${BLUE}📁 Memory Locations:${NC}"
    for dir in $(get_memory_dirs); do
        local project=$(echo "$dir" | sed "s|$MEMORY_DIR/||" | sed "s|/memory||")
        local files=$(find "$dir" -name "*.md" -type f 2>/dev/null | wc -l)
        echo -e "  • $project ($files files)"
    done
}

# Clean old backups
cmd_clean() {
    echo -e "${BLUE}🧹 Cleaning old backups...${NC}"

    if [ ! -d "$BACKUP_DIR" ]; then
        echo -e "${YELLOW}No backups to clean.${NC}"
        return
    fi

    local keep=${1:-5}  # Default keep 5 backups
    local backups=($(ls -dt "$BACKUP_DIR"/backup_* 2>/dev/null))
    local total=${#backups[@]}

    if [ $total -le $keep ]; then
        echo -e "${GREEN}Only $total backups. Nothing to clean.${NC}"
        return
    fi

    local removed=0
    for ((i=keep; i<total; i++)); do
        rm -rf "${backups[$i]}"
        removed=$((removed + 1))
        echo -e "  🗑️  Removed: $(basename "${backups[$i]}")"
    done

    echo -e "${GREEN}✅ Removed $removed old backups. Kept $keep.${NC}"
}

# Show help
cmd_help() {
    echo -e "${BLUE}Claude Memory Sync${NC}"
    echo -e "Backup, restore and sync Claude Code Memory files"
    echo ""
    echo -e "Usage: memory-sync <command> [options]"
    echo ""
    echo -e "Commands:"
    echo -e "  ${GREEN}backup${NC}          Backup all memory files"
    echo -e "  ${GREEN}restore${NC} <name>  Restore from backup"
    echo -e "  ${GREEN}list${NC}            List available backups"
    echo -e "  ${GREEN}push${NC}            Push to GitHub Gist"
    echo -e "  ${GREEN}pull${NC}            Pull from GitHub Gist"
    echo -e "  ${GREEN}stats${NC}           Show memory statistics"
    echo -e "  ${GREEN}clean${NC} [n]       Keep only n backups (default: 5)"
    echo -e "  ${GREEN}help${NC}            Show this help"
    echo ""
    echo -e "Examples:"
    echo -e "  memory-sync backup"
    echo -e "  memory-sync restore backup_20260531_120000"
    echo -e "  memory-sync push"
    echo -e "  memory-sync clean 3"
}

# Main
init_dirs

case "${1:-help}" in
    backup)     cmd_backup ;;
    restore)    cmd_restore "$2" ;;
    list)       cmd_list ;;
    push)       cmd_push ;;
    pull)       cmd_pull ;;
    stats)      cmd_stats ;;
    clean)      cmd_clean "$2" ;;
    help|*)     cmd_help ;;
esac
