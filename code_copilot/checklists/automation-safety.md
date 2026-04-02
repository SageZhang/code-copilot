# 自动执行安全清单

自动执行模式只适用于低风险、边界清晰、验证明确的任务。

## 允许自动执行前必须满足

- change 已完成 `/propose` 并得到人工确认
- 任务有明确验收标准和验证命令
- `tasks.md` 或 `task-brief.md` 中已写明 `mode`、`status`、`risk`
- 任务不触发 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/security.md` 中的高风险项

## 应停止自动执行的情况

- 发现需求理解偏差
- 发现代码现状和 Spec 冲突
- 发现需要新增或重排任务
- 验证失败且无法在当前 task 内自洽修复
- 触发权限、资金、状态机、数据迁移等高风险改动

## 自动执行后的人工动作

- 检查 `log.md` 是否已回写
- 检查任务状态是否更新
- 执行 `/review`
- 必要时触发 `Reverse Sync`
