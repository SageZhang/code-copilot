# Claude Code Automation Adapter

适用于使用 Claude Code 作为自动执行器的场景。

## 默认行为

- 执行器读取主提示词：
  - `/Users/sssage/工作/git/spec-coding/code_copilot/agents/copilot-prompt.md`
- 执行器遵守自动化适配规则：
  - `/Users/sssage/工作/git/spec-coding/code_copilot/adapters/automation/README.md`
- 执行器只消费某个 change 下导出的 `task-queue.json`

## 运行约束

- 一次只跑一个 ready task
- 不自动跨过 review gate
- 不自动归档 change
- 遇到阻塞时停止，不伪造完成状态

## 推荐环境变量

- `CODE_COPILOT_AUTOMATION_CMD`
  - 默认 `claude`
- `CODE_COPILOT_AUTOMATION_ARGS`
  - 额外透传给执行器的参数
- `CODE_COPILOT_AUTOMATION_DANGEROUS`
  - 设为 `1` 时才附加 `--dangerously-skip-permissions`

## 推荐提示要求

自动执行器的 prompt 应至少包含：

- 当前 change 名称
- 当前 task 编号和标题
- 只允许推进一个 task
- 必须回写 `log.md` 和任务状态
- 完成后停止，不继续下一个 task
