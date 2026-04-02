---
alwaysApply: true
---

# 交付规则

定义变更执行、验证、审查和归档时必须遵守的通用规则。

## 1. Spec 与执行

- `L2/L3` 需求必须先有文档，再开始编码。
- `/apply` 和 `/fix` 只能按照 `tasks.md` 执行。
- 发现 Spec 与代码现状冲突时，先按 `Reverse Sync` 流程修文档，再修代码。

## 2. 验证证据

- 每个 task 完成后都必须记录验证证据。
- 验证证据至少覆盖该 task 的核心行为。
- 没有证据时，不得写“完成”。

## 3. Git 约束

- 推荐一个 task 对应一个 commit。
- commit 前应完成最小必要验证。
- 不自动 push，由人工决定是否发布。
- commit message 应能看出变更目标，而不是模糊描述。

## 4. 审查顺序

- `/review` 必须先做 Spec 合规审查，再做代码质量审查。
- 阶段一不通过时，阶段二不得开始。
- 审查结论必须可追溯到代码、Spec 或规则文件。

## 5. 归档与沉淀

- 只有已完成 Review 的变更才能归档。
- `log.md` 中确认有效的知识候选，应沉淀到 `/Users/sssage/工作/git/spec-coding/code_copilot/knowledge/`。
- 归档目录只保留闭环完成的变更，不把半成品混入 archive。

## 6. 自动执行规则

- 自动执行只是执行层能力，不能替代 `/propose`、`/review` 和 `Reverse Sync`。
- 只有已确认的 change 才允许导出自动执行任务队列。
- 只有 `mode=auto`、`status=ready`、`risk!=high` 的 task 才允许进入自动执行队列。
- 自动执行完成后，仍需回写 `log.md`、更新任务状态，并进入人工审查。
- 自动执行过程中如果发现计划失真、需求歧义或安全红线，必须停止并回到人工流程。
