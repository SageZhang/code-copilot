# Automation Adapter

这一层用于把“自动跑任务”的能力接进 `code_copilot`，而不破坏渐进式 Spec 主流程。

## 设计原则

- 自动执行不是新的事实源
- `spec.md`、`tasks.md`、`log.md` 仍是主事实源
- `task-queue.json` 只是执行层派生物
- 自动执行只能消费已经确认的 task

## 集成来源

这一层吸收的是 `auto-coding-agent-demo` 一类仓库的执行思想：

- 启动前初始化环境
- 读取任务队列
- 一次只推进一个 task
- 记录执行日志
- 遇到阻塞就停止

## 目录说明

- [claude-code.md](/Users/sssage/工作/git/spec-coding/code_copilot/adapters/automation/claude-code.md)
  - Claude Code 适配说明
- [task-queue.schema.json](/Users/sssage/工作/git/spec-coding/code_copilot/adapters/automation/task-queue.schema.json)
  - 自动执行任务队列结构

## 工作流

1. `new-change.sh` 创建变更
2. `/propose` 写出文档
3. `export-task-queue.sh` 生成 `task-queue.json`
4. `run-automation.sh` 消费一个 ready task
5. 人工 `/review`
6. `archive-change.sh` 归档
