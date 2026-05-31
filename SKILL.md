---
name: memory-sync
description: Backup, restore and sync Claude Code Memory files across devices
---

# Claude Memory Sync

Sync your Claude Code Memory files across devices. Never lose your project context again.

## Features

- 🔄 **Auto Backup** - Backup memory files before each session
- 📦 **One-Click Restore** - Restore memory from any backup
- 🌐 **GitHub Sync** - Sync memory via GitHub Gist
- 📊 **Memory Stats** - View memory usage and history
- 🧹 **Clean Up** - Remove old/unused memory files

## Usage

### Backup Memory
```
/memory-sync backup
```

### Restore Memory
```
/memory-sync restore
```

### Sync to GitHub
```
/memory-sync push
```

### Pull from GitHub
```
/memory-sync pull
```

### View Stats
```
/memory-sync stats
```

### Clean Old Backups
```
/memory-sync clean
```

## How It Works

1. Scans `~/.claude/projects/*/memory/` for all memory files
2. Creates timestamped backups in `~/.claude/memory-backups/`
3. Optionally syncs to GitHub Gist for cross-device access

## Configuration

Set your GitHub token for Gist sync:
```bash
export MEMORY_SYNC_TOKEN="your_github_token"
export MEMORY_SYNC_GIST_ID="your_gist_id"  # Optional, auto-created
```

## Why This Skill?

Claude Code Memory is powerful but fragile:
- No built-in backup mechanism
- Lost when reinstalling or switching machines
- No way to share memory across team members

This skill solves all these problems with simple commands.
