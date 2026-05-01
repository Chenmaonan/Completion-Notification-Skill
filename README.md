# Codex 完成通知 Skill

一个用于 Codex 的 Windows 任务完成通知 skill。它会在 Codex 准备输出 `final` 前发送系统级提醒，提醒用户当前任务已经处理完毕。

实际可安装的 skill 位于：

```text
task-complete-notifier/
```

## 功能

- 在任务完成、失败、被阻塞或准备输出最终回复前发送一次通知。
- 优先尝试 Windows Toast。
- Toast 不可用时依次回退到托盘气泡、系统弹窗、系统提示音。
- 通知失败不会阻塞 Codex 输出最终回复。
- PowerShell 脚本本体保持 ASCII，避免 Windows PowerShell 5.1 读取 UTF-8 中文脚本时出现乱码解析错误。

## 目录结构

```text
.
├── README.md
└── task-complete-notifier
    ├── SKILL.md
    ├── agents
    │   └── openai.yaml
    └── scripts
        └── notify.ps1
```

## 安装

### 1. 复制 skill

把 `task-complete-notifier` 文件夹复制到 Codex skills 目录：

```powershell
Copy-Item -Recurse -Force ".\task-complete-notifier" "$env:USERPROFILE\.codex\skills\task-complete-notifier"
```

安装后应存在：

```text
%USERPROFILE%\.codex\skills\task-complete-notifier\SKILL.md
%USERPROFILE%\.codex\skills\task-complete-notifier\scripts\notify.ps1
```

### 2. 写入 Codex 全局指令

编辑：

```text
%USERPROFILE%\.codex\AGENTS.md
```

加入以下内容：

```markdown
## Task Completion Notification

- 在每次任务完成、失败、被阻塞或准备输出任何 `final` 回复之前，必须调用 `task-complete-notifier` skill。
- 调用脚本：
  - `powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.codex\skills\task-complete-notifier\scripts\notify.ps1" -Title "Codex 任务已完成" -Message "<当前任务的一句话摘要>"`
- 每轮任务只发送一次通知；通知失败不得阻塞 `final` 输出。
- final 前自检：若本轮尚未调用该脚本，先调用脚本再输出 final；不要把通知步骤留给用户执行。
```

如果你的 Codex 环境不展开 `%USERPROFILE%`，请改成绝对路径，例如：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\你的用户名\.codex\skills\task-complete-notifier\scripts\notify.ps1" -Title "Codex 任务已完成" -Message "<当前任务的一句话摘要>"
```

## 验证

执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.codex\skills\task-complete-notifier\scripts\notify.ps1" -Title "Codex 任务已完成" -Message "通知 skill 安装验证成功。"
```

如果成功，会看到类似输出：

```text
Notification sent via toast.
```

或：

```text
Notification sent via balloon.
```

不同 Windows 环境可能使用不同回退路径，只要命令退出码为 `0` 即表示通知链路可用。

## 使用方式

安装并写入 `AGENTS.md` 后，不需要用户手动调用。Codex 在任务结束、准备输出最终回复前，应按全局指令调用：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.codex\skills\task-complete-notifier\scripts\notify.ps1" -Title "Codex 任务已完成" -Message "<当前任务的一句话摘要>"
```

## 注意事项

- 这是尽力约束：通过 Codex 可读取的 `AGENTS.md` 全局指令和 skill 描述增强触发概率，但不能从操作系统层面强制所有模型或所有客户端调用。
- 每轮任务只应通知一次，避免重复弹窗。
- 通知正文不要包含密钥、token、隐私数据或长日志。
- 本 skill 面向 Windows；非 Windows 环境通常只能跳过或自行替换脚本实现。

## License

本项目采用 MIT License，详见 [LICENSE](LICENSE)。
