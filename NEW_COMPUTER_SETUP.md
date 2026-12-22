# 两台电脑接续工作

## 求职简历（2026 年 12 月至 2027 年 4 月）

笔记本和家里台式机使用同一个项目分支 `codex/learning`。Git 同步项目文件和[当前求职进度](codex-handoffs/resume-2027-04.md)。每台电脑都可以保留各自的 Codex 聊天，聊天列表和逐字记录不会随 Git 复制。

**台式机首次接入**　如果已有这个项目，打开项目后把下面一段发给 Codex 即可。操作一次后，开一个新的项目会话以加载根目录的 [AGENTS.md](AGENTS.md)。

> 请检查当前目录是不是 LastSongz/java-learning-notes 仓库。保留我的本地修改，获取 origin 最新信息，切到 codex/learning 分支，只允许快进更新。若分支已经分叉，先告诉我差异，不要丢弃任一端的工作。读取根目录 AGENTS.md 和 codex-handoffs/resume-2027-04.md，按“下次从这里接”继续简历。

如果台式机尚未下载项目，可在选定的父目录执行一次下面的命令，再在 Codex 中打开下载好的 `java-learning-notes` 文件夹。

```powershell
git clone --branch codex/learning https://github.com/LastSongz/java-learning-notes.git
```

**日常使用**　每次换到另一台电脑，说“继续简历”。本轮回答产生新进度时，Codex 按项目约定保存摘要。离开前也可以说“同步简历，准备换电脑”。看到远端校验成功再切换，避免两台机器同时写同一个进度文件。台式机首次推送可能需要登录有写权限的 GitHub 账号。

**手动检查**　在项目根目录用 PowerShell 执行以下命令。每条命令独立使用。

```powershell
# 读取另一台电脑已推送的进度，只接受快进更新
./codex-handoffs/Sync-Resume.ps1 Start
# 查看当前进度，不改变文件
Get-Content -LiteralPath './codex-handoffs/resume-2027-04.md' -Encoding utf8
# 审阅改动后，只提交进度文件并推送
./codex-handoffs/Sync-Resume.ps1 Save
```

分支默认页可能显示 `master`，简历交接使用 `codex/learning`。如果同步提示有冲突，保留两边文件和提交，让 Codex 对照合并。仓库公开，不要粘贴账号凭据和私人聊天截图。

---

## 旧版模拟面试迁移说明（2026 年 9 月）

This project is prepared for migration through Git plus a Codex handoff file.

### Clone The Project

On the new computer, run:

```powershell
git clone https://github.com/LastSongz/java-learning-notes.git
cd java-learning-notes
git checkout codex/learning
```

### Resume The Codex Interview Session

Open this project folder in Codex on the new computer, then read:

```text
codex-handoffs/session-019ebbce-4627-7b72-865c-e8330f34da33.md
```

Start a new Codex thread with:

```text
请从 codex-handoffs/session-019ebbce-4627-7b72-865c-e8330f34da33.md 继续这个会话。先继续点评我最后关于“工单上传为什么不能放进工单聚合”的回答，然后继续模拟面试追问。
```

### Notes

- The original Codex thread id is `019ebbce-4627-7b72-865c-e8330f34da33`.
- The original source-machine workspace was `C:\Users\G7679\Documents\obsidian-java-learning`.
- The full Codex local thread database is not migrated; the handoff file carries the useful conversation state.
