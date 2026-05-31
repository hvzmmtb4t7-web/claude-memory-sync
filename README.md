# Claude Memory Sync

[English](#english) | [中文](#中文)

---

## 中文

### 🔄 Claude Code Memory 同步工具

**再也不怕丢失 Claude Code 的 Memory 了！**

#### 痛点

Claude Code 的 Memory 功能很强大，但有致命问题：
- ❌ 没有内置备份机制
- ❌ 重装系统/换电脑就丢失
- ❌ 无法跨设备同步
- ❌ 团队无法共享 Memory

#### 解决方案

`memory-sync` 是一个 Claude Code Skill，提供：

| 功能 | 命令 | 说明 |
|------|------|------|
| 📦 **备份** | `memory-sync backup` | 一键备份所有 Memory |
| 🔄 **恢复** | `memory-sync restore` | 从备份恢复 |
| ☁️ **云端同步** | `memory-sync push/pull` | 通过 GitHub Gist 同步 |
| 📊 **统计** | `memory-sync stats` | 查看 Memory 使用情况 |
| 🧹 **清理** | `memory-sync clean` | 清理旧备份 |

#### 安装

```bash
# 方式1：克隆到 skills 目录
git clone https://github.com/hvzmmtb4t7-web/claude-memory-sync.git ~/.claude/skills/memory-sync

# 方式2：下载脚本
curl -o ~/.claude/skills/memory-sync/memory-sync.sh https://raw.githubusercontent.com/hvzmmtb4t7-web/claude-memory-sync/main/memory-sync.sh
chmod +x ~/.claude/skills/memory-sync/memory-sync.sh
```

#### 配置云端同步（可选）

```bash
# 设置 GitHub Token
export MEMORY_SYNC_TOKEN="your_github_token"

# 首次 push 会自动创建 Gist
memory-sync push
```

#### 使用示例

```bash
# 备份当前 Memory
$ memory-sync backup
📦 Backing up Claude Code Memory...
✅ Backup complete!
   📁 Location: ~/.claude/memory-backups/backup_20260531_120000
   📊 Projects: 5
   📄 Files: 23

# 查看统计
$ memory-sync stats
📊 Claude Code Memory Statistics

  📁 Projects with memory: 5
  📄 Total memory files:   23
  💾 Total size:           45 KB

# 推送到云端
$ memory-sync push
☁️  Pushing memory to GitHub Gist...
✅ Created new Gist: abc123def456
✅ Push complete!

# 在另一台电脑拉取
$ memory-sync pull
⬇️  Pulling memory from GitHub Gist...
✅ Restored: project-a
✅ Restored: project-b
✅ Pull complete!
```

---

## English

### 🔄 Claude Code Memory Sync Tool

**Never lose your Claude Code Memory again!**

#### Problem

Claude Code's Memory feature is powerful but fragile:
- ❌ No built-in backup mechanism
- ❌ Lost when reinstalling OS or switching machines
- ❌ No cross-device sync
- ❌ Teams can't share Memory

#### Solution

`memory-sync` is a Claude Code Skill that provides:

| Feature | Command | Description |
|---------|---------|-------------|
| 📦 **Backup** | `memory-sync backup` | One-click backup all Memory |
| 🔄 **Restore** | `memory-sync restore` | Restore from backup |
| ☁️ **Cloud Sync** | `memory-sync push/pull` | Sync via GitHub Gist |
| 📊 **Stats** | `memory-sync stats` | View Memory usage |
| 🧹 **Clean** | `memory-sync clean` | Remove old backups |

#### Installation

```bash
# Option 1: Clone to skills directory
git clone https://github.com/hvzmmtb4t7-web/claude-memory-sync.git ~/.claude/skills/memory-sync

# Option 2: Download script
curl -o ~/.claude/skills/memory-sync/memory-sync.sh https://raw.githubusercontent.com/hvzmmtb4t7-web/claude-memory-sync/main/memory-sync.sh
chmod +x ~/.claude/skills/memory-sync/memory-sync.sh
```

#### Configure Cloud Sync (Optional)

```bash
# Set GitHub Token
export MEMORY_SYNC_TOKEN="your_github_token"

# First push will auto-create Gist
memory-sync push
```

#### Usage Examples

```bash
# Backup current Memory
$ memory-sync backup
📦 Backing up Claude Code Memory...
✅ Backup complete!

# View stats
$ memory-sync stats

# Push to cloud
$ memory-sync push

# Pull on another machine
$ memory-sync pull
```

---

## 📝 License

MIT License

## 🤝 Contributing

Contributions welcome! Please open an issue or PR.

## ⭐ Star History

If you find this useful, please give it a star!
