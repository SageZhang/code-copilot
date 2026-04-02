# agents

这里存放供终端 Agent 使用的提示词层。

## 文件说明

- `copilot-prompt.md`
  - 主 Agent 提示词，负责 `/init`、`/propose`、`/apply`、`/fix`、`/review`、`/archive`、`/knowledge`
- `spec-reviewer.md`
  - 第一阶段审查角色，只检查实现是否符合 Spec
- `code-quality-reviewer.md`
  - 第二阶段审查角色，只检查代码质量、安全性和可维护性

## 使用建议

- 主 Agent 在每次会话开始时，应先读取 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/` 和 `/Users/sssage/工作/git/spec-coding/code_copilot/checklists/`
- 如果仓库技术栈明确，应结合 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/project-context.md` 的目录映射加载匹配的 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/*.md`
- 审查 Agent 应尽量使用与实现者隔离的上下文
- Reviewer 默认只读，不直接修改业务代码

## 适配边界

- 提示词按通用终端 Agent 设计，不绑定某个厂商
- 默认假设 Agent 具备读文件、写文件、搜索和运行终端命令的能力
- 若工具支持子 Agent，应优先让两个 reviewer 以独立上下文运行
