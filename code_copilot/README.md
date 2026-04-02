# code_copilot

面向终端 Agent 的渐进式 Spec 协作框架。

这套框架服务于通用代码仓，目标是把 AI 编码从“聊天式试错”收敛成“有规则、有文档、有验证证据的执行流程”。

## 设计目标

- 用 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/` 固定长期约束，避免每次对话重复说明。
- 用 `/Users/sssage/工作/git/spec-coding/code_copilot/knowledge/` 沉淀领域知识、架构背景和踩坑经验。
- 用 `/Users/sssage/工作/git/spec-coding/code_copilot/changes/` 管理单次需求的 Spec、任务、日志和审查结果。
- 用 `/Users/sssage/工作/git/spec-coding/code_copilot/checklists/` 固定复杂度分级、Reverse Sync 和审查严重级别。
- 默认采用渐进式流程，小需求轻跑，大需求完整走闭环。

## 核心原则

- `No Evidence, No Claim`：没有验证输出，不得声称完成。
- `Spec Before Code`：L2/L3 需求必须先有文档再执行。
- `Reverse Sync`：发现偏差先修文档，再修代码。
- `Rules Always Apply`：无论复杂度等级，`/Users/sssage/工作/git/spec-coding/code_copilot/rules/` 永远生效。
- `Knowledge Compounds`：稳定规律必须沉淀到 `/Users/sssage/工作/git/spec-coding/code_copilot/knowledge/`，不能只留在对话里。

## 目录结构

```text
/Users/sssage/工作/git/spec-coding/code_copilot/
├── README.md
├── adapters/
│   └── automation/
│       ├── README.md
│       ├── claude-code.md
│       └── task-queue.schema.json
├── agents/
│   ├── README.md
│   ├── copilot-prompt.md
│   ├── spec-reviewer.md
│   └── code-quality-reviewer.md
├── rules/
│   ├── project-context.md
│   ├── coding-style.md
│   ├── language-style/
│   │   ├── README.md
│   │   ├── java-codestyle.md
│   │   ├── node-codestyle.md
│   │   ├── typescript-codestyle.md
│   │   ├── vue-codestyle.md
│   │   └── react-codestyle.md
│   ├── security.md
│   └── delivery-rules.md
├── knowledge/
│   ├── index.md
│   ├── domain/
│   ├── architecture/
│   └── pitfalls/
├── changes/
│   ├── templates/
│   │   ├── automation-run.md
│   │   ├── log.md
│   │   ├── review-code-quality.md
│   │   ├── review-spec-compliance.md
│   │   ├── spec.md
│   │   ├── task-brief.md
│   │   ├── tasks.md
│   │   └── test-plan.md
│   ├── active/
│   └── archive/
├── automation-logs/
├── scripts/
│   ├── archive-change.sh
│   ├── export-task-queue.sh
│   ├── init-repo.sh
│   ├── new-change.sh
│   ├── run-automation.sh
│   └── validate-framework.sh
└── checklists/
    ├── automation-safety.md
    ├── complexity-matrix.md
    ├── reverse-sync.md
    └── review-severity.md
```

## 命令语义

这套框架不绑定具体工具，但默认面向 Codex、Claude Code、opencode 这类终端 Agent。

Agent 提示词见：

- [agents/copilot-prompt.md](/Users/sssage/工作/git/spec-coding/code_copilot/agents/copilot-prompt.md)
- [agents/spec-reviewer.md](/Users/sssage/工作/git/spec-coding/code_copilot/agents/spec-reviewer.md)
- [agents/code-quality-reviewer.md](/Users/sssage/工作/git/spec-coding/code_copilot/agents/code-quality-reviewer.md)

### `/init`

- 读取 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/` 和 `/Users/sssage/工作/git/spec-coding/code_copilot/checklists/`
- 根据项目技术栈和目录映射识别并补充 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/` 的适用项
- 补全 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/project-context.md`
- 确认仓库运行、构建、验证方式

### `/propose <需求>`

- 先做 Research，再生成 `spec.md` 和 `tasks.md` 草案
- Research 结论必须带出处，格式固定为 `path + symbol`
- 待澄清未解决前，不进入 `/apply`
- 先判定复杂度等级，允许提升，不允许 AI 擅自降级

### `/apply <change>`

- 只按 `tasks.md` 执行
- 每个 task 完成后必须更新 `log.md`
- 每个 task 都要附验证证据

### `/fix <change>`

- 只做增量修正
- 必须同步更新 `spec.md`、`tasks.md`、`log.md`

### `/review <change>`

- 先做 `review-spec-compliance.md`
- 阶段一通过后，才进入 `review-code-quality.md`
- 阶段一失败时，不允许进入阶段二

### `/archive <change>`

- 将变更目录从 `/Users/sssage/工作/git/spec-coding/code_copilot/changes/active/` 移入 `/Users/sssage/工作/git/spec-coding/code_copilot/changes/archive/`
- 把确认沉淀的知识从 `log.md` 转移到 `/Users/sssage/工作/git/spec-coding/code_copilot/knowledge/`

### `/knowledge`

- 查询现有知识
- 新增候选知识条目
- 不直接改业务代码

## 渐进式复杂度

复杂度标准见 [checklists/complexity-matrix.md](/Users/sssage/工作/git/spec-coding/code_copilot/checklists/complexity-matrix.md)。

- `L1 简单`：允许只写 task brief，不强制完整 Spec
- `L2 中等`：需要完整 `spec.md + tasks.md + log.md`
- `L3 复杂`：必须完整走 `propose -> apply -> review -> archive`

## 推荐工作方式

1. 先运行 `/init`，补齐工程上下文。
2. 根据项目技术栈和目录映射确认需要启用的专项规范，例如 Java、Vue、React、TypeScript、Node.js。
3. 新需求先运行 `/propose`，在 `/Users/sssage/工作/git/spec-coding/code_copilot/changes/active/<YYYYMMDD>-<change-slug>/` 创建变更目录。
4. 确认 Spec 后再 `/apply`。
5. 发现偏差时先查 [reverse-sync.md](/Users/sssage/工作/git/spec-coding/code_copilot/checklists/reverse-sync.md)。
6. 进入 `/review` 前，确认每个 task 都有验证证据。
7. 完成后 `/archive`，把有效经验沉淀进 `/Users/sssage/工作/git/spec-coding/code_copilot/knowledge/`。

## Automation Mode

自动执行模式是可选执行层，不是新的主流程。

### 适合开启的场景

- 已完成 `/propose` 且任务拆分清晰
- 任务是低风险、边界清晰、验证方式明确的小步改动
- 需要循环推进多个同类型 task

### 不适合开启的场景

- 仍存在待澄清项
- 任务涉及高风险数据、权限、安全或状态流转
- 任务本身需要频繁改计划

### 最小闭环

1. 运行 [init-repo.sh](/Users/sssage/工作/git/spec-coding/code_copilot/scripts/init-repo.sh)
2. 运行 [new-change.sh](/Users/sssage/工作/git/spec-coding/code_copilot/scripts/new-change.sh)
3. 完成 `/propose`
4. 运行 [export-task-queue.sh](/Users/sssage/工作/git/spec-coding/code_copilot/scripts/export-task-queue.sh)
5. 运行 [run-automation.sh](/Users/sssage/工作/git/spec-coding/code_copilot/scripts/run-automation.sh)
6. 人工执行 `/review`
7. 运行 [archive-change.sh](/Users/sssage/工作/git/spec-coding/code_copilot/scripts/archive-change.sh)

## 框架边界

当前版本包含通用提示词层，但仍不包含以下内容：

- 特定模型绑定
- IDE 插件适配
- 语言或框架专用规则包

如果后续需要，可以在这套骨架上继续叠加语言专用子模板或工具专用适配。
