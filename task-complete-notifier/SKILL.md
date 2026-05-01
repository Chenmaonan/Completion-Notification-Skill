---
name: task-complete-notifier
description: 在 Windows 环境发送任务完成系统通知。必须用于任何任务收尾阶段：当 Codex 已完成用户请求、即将输出最终答复（final）前，调用本 skill 触发一次系统级提醒（优先 Toast，失败时依次回退托盘气泡、系统弹窗、提示音），并附带一句话任务摘要。也用于任务被阻塞、失败或只能给出部分结果但仍准备 final 回复的场景。
---

# Task Complete Notifier

## Overview

在输出 `final` 之前执行通知脚本，让用户收到“任务已完成”的 Windows 系统级提醒。本 skill 只负责通知，不改变任务结果。

## Workflow

1. 在每轮任务准备输出 `final` 前调用一次本 skill。即使任务失败、被阻塞、只完成部分内容或只是回答问题，也要执行。

2. 生成通知文案：
- 标题固定使用：`Codex 任务已完成`
- 正文使用当前任务的一句话摘要，不超过 120 字
- 避免包含密钥、token、私人身份信息或长日志

3. 调用脚本：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\HHWY\.codex\skills\task-complete-notifier\scripts\notify.ps1" -Title "Codex 任务已完成" -Message "<简短摘要>"
```

4. 结果处理：
- 脚本返回 `0`：通知成功（Toast 或任一回退方式成功）
- 脚本非 `0`：不要重试弹窗循环，不要阻塞 `final` 输出；只在最终回复中简短说明通知失败

## Guardrails

- 每轮任务只调用一次，避免重复弹窗。
- 不要为了发送通知而改变、延迟或重跑主任务。
- 通知失败不应影响主任务完成。

## Resources

- `scripts/notify.ps1`：发送系统通知；按 Toast、托盘气泡、系统弹窗、提示音顺序回退。
