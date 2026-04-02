---
alwaysApply: true
---

# 编码规范

定义所有复杂度等级都默认生效的编码行为规则。

## 0. 适用方式

- 本文件只定义跨语言通用规范。
- 语言或框架专项规范放在 `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/` 下，按项目技术栈加载。
- 如果通用规范和专项规范冲突，优先遵循“更贴近当前代码栈”的专项规范，但不能违反 `security.md` 和 `delivery-rules.md`。

## 1. 命名与结构

- 命名必须和现有代码风格一致，不得引入无必要的新风格。
- 优先沿用已有模块边界，不因为需求小而新增抽象层。
- 新增文件应放在最贴近现有职责的位置，避免创建“杂物目录”。

## 2. 变更粒度

- 每个 task 应该是可独立提交的小变更。
- 一个 task 优先控制在 3 到 5 个文件内。
- 改动应围绕一个明确目标，避免同时夹带重构和功能变化。

## 3. 注释与文档

- 仅在逻辑不自解释时补充简短注释。
- 不写描述代码表面的噪音注释。
- 文档中的术语要与代码中的命名保持一致。

## 4. 错误处理

- 不允许吞错。
- 错误处理要保留足够上下文，便于排查。
- 新引入的异常路径必须在 Spec 或 log 中体现。

## 5. 兼容性与最小改动

- 优先做最小可验证改动，不做顺手大改。
- 涉及兼容性时，要在 Spec 中写明影响面。
- 不能确认行为是否安全时，先停下来补充 Research 或待澄清项。

## 6. 证据优先

- 任何“已完成”“已修复”“不影响”的结论都必须有证据支持。
- 证据可以是测试输出、构建输出、命令结果或明确的代码出处。
- 不得使用“理论上应该没问题”替代验证。

## 7. 专项规范入口

按技术栈选择性加载以下文件：

- `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/java-codestyle.md`
- `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/vue-codestyle.md`
- `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/react-codestyle.md`
- `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/typescript-codestyle.md`
- `/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/node-codestyle.md`

如果项目同时包含多种技术栈，应只对当前变更涉及的目录加载对应专项规范，不要把无关规范混进当前判断。
