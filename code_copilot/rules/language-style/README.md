---
alwaysApply: false
---

# 语言专项规范

这里存放按技术栈选择性加载的代码规范文件。

## 使用规则

- 只加载和当前变更相关的专项规范。
- 通用规则仍由 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md` 统一提供。
- 如果一个仓库同时存在 Java、Vue、React、TypeScript、Node.js，不代表每次变更都要同时加载所有规范。
- 变更只涉及后端时，不要用前端规范约束后端实现；反之亦然。

## 当前专项规范

- `java-codestyle.md`
- `vue-codestyle.md`
- `react-codestyle.md`
- `typescript-codestyle.md`
- `node-codestyle.md`

## 冲突处理

- 通用规范和专项规范冲突时，优先采用更贴近当前技术栈的专项规范。
- 若专项规范和项目既有风格冲突，以“现有仓库事实”为准，但应在 Spec 或 log 中说明。
- 目录命中规则映射时，优先参考 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/project-context.md` 中声明的默认适用规则。
