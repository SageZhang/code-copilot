#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODE_COPILOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REPO_ROOT="$(cd "${CODE_COPILOT_DIR}/.." && pwd)"
CONTEXT_FILE="${CODE_COPILOT_DIR}/rules/project-context.md"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

detect_languages() {
  local langs=()
  [[ -f "${REPO_ROOT}/pom.xml" || -f "${REPO_ROOT}/build.gradle" || -f "${REPO_ROOT}/build.gradle.kts" ]] && langs+=("Java")
  [[ -f "${REPO_ROOT}/tsconfig.json" || -n "$(find "${REPO_ROOT}" -maxdepth 4 \( -name '*.ts' -o -name '*.tsx' \) -print -quit 2>/dev/null)" ]] && langs+=("TypeScript")
  [[ -n "$(find "${REPO_ROOT}" -maxdepth 4 -name '*.vue' -print -quit 2>/dev/null)" ]] && langs+=("Vue")
  [[ -n "$(find "${REPO_ROOT}" -maxdepth 4 \( -name '*.jsx' -o -name '*.tsx' \) -print -quit 2>/dev/null)" ]] && langs+=("React")
  [[ -f "${REPO_ROOT}/package.json" ]] && langs+=("Node.js")
  printf '%s' "$(printf '%s\n' "${langs[@]}" | awk '!seen[$0]++' | paste -sd ', ' -)"
}

detect_frameworks() {
  local frameworks=()
  [[ -f "${REPO_ROOT}/pom.xml" ]] && grep -qi 'spring-boot' "${REPO_ROOT}/pom.xml" 2>/dev/null && frameworks+=("Spring Boot")
  [[ -f "${REPO_ROOT}/next.config.js" || -f "${REPO_ROOT}/next.config.ts" ]] && frameworks+=("Next.js")
  [[ -f "${REPO_ROOT}/package.json" ]] && grep -qi '"vue"' "${REPO_ROOT}/package.json" 2>/dev/null && frameworks+=("Vue")
  [[ -f "${REPO_ROOT}/package.json" ]] && grep -qi '"react"' "${REPO_ROOT}/package.json" 2>/dev/null && frameworks+=("React")
  printf '%s' "$(printf '%s\n' "${frameworks[@]}" | awk '!seen[$0]++' | paste -sd ', ' -)"
}

detect_build_tools() {
  local tools=()
  [[ -f "${REPO_ROOT}/pom.xml" ]] && tools+=("Maven")
  [[ -f "${REPO_ROOT}/build.gradle" || -f "${REPO_ROOT}/build.gradle.kts" ]] && tools+=("Gradle")
  [[ -f "${REPO_ROOT}/package-lock.json" ]] && tools+=("npm")
  [[ -f "${REPO_ROOT}/pnpm-lock.yaml" ]] && tools+=("pnpm")
  [[ -f "${REPO_ROOT}/yarn.lock" ]] && tools+=("yarn")
  printf '%s' "$(printf '%s\n' "${tools[@]}" | awk '!seen[$0]++' | paste -sd ', ' -)"
}

detect_runtime() {
  local runtimes=()
  [[ -f "${REPO_ROOT}/package.json" ]] && runtimes+=("Node.js")
  [[ -f "${REPO_ROOT}/pom.xml" || -f "${REPO_ROOT}/build.gradle" || -f "${REPO_ROOT}/build.gradle.kts" ]] && runtimes+=("JVM")
  printf '%s' "$(printf '%s\n' "${runtimes[@]}" | awk '!seen[$0]++' | paste -sd ', ' -)"
}

MAPPINGS=""
add_mapping() {
  local path_prefix="$1"
  local stack="$2"
  local rule_files="$3"
  local note="${4:-}"
  MAPPINGS+=$'| `'"${path_prefix}"$'` | '"${stack}"$' | '"${rule_files}"$' | '"${note}"$' |\n'
}

[[ -d "${REPO_ROOT}/src/main/java" ]] && add_mapping "src/main/java/" "Java" "\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/java-codestyle.md\`"
[[ -d "${REPO_ROOT}/src" && -f "${REPO_ROOT}/tsconfig.json" ]] && add_mapping "src/" "TypeScript" "\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/typescript-codestyle.md\`"
[[ -d "${REPO_ROOT}/src/components" && -n "$(find "${REPO_ROOT}/src/components" -maxdepth 3 -name '*.vue' -print -quit 2>/dev/null)" ]] && add_mapping "src/components/" "Vue" "\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/vue-codestyle.md\`"
[[ -d "${REPO_ROOT}/src/components" && -n "$(find "${REPO_ROOT}/src/components" -maxdepth 3 \( -name '*.tsx' -o -name '*.jsx' \) -print -quit 2>/dev/null)" ]] && add_mapping "src/components/" "React / TypeScript" "\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/react-codestyle.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/typescript-codestyle.md\`"
[[ -d "${REPO_ROOT}/app" || -d "${REPO_ROOT}/src/app" ]] && add_mapping "app/ or src/app/" "React / TypeScript" "\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/react-codestyle.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/typescript-codestyle.md\`" "适用于 Next.js App Router"
[[ -d "${REPO_ROOT}/server" ]] && add_mapping "server/" "Node.js / TypeScript" "\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/node-codestyle.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/typescript-codestyle.md\`"
[[ -d "${REPO_ROOT}/scripts" ]] && add_mapping "scripts/" "Node.js / Shell" "\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md\`<br/>\`/Users/sssage/工作/git/spec-coding/code_copilot/rules/language-style/node-codestyle.md\`" "脚本目录，按实际语言补充"

if [[ -z "${MAPPINGS}" ]]; then
  MAPPINGS='| `待补充` | Unknown | `/Users/sssage/工作/git/spec-coding/code_copilot/rules/coding-style.md` | 运行 `new-change.sh` 前请人工补全 |\n'
fi

BACKUP_FILE="${CONTEXT_FILE}.bak.$(date +%Y%m%d_%H%M%S)"
cp "${CONTEXT_FILE}" "${BACKUP_FILE}"

cat > "${CONTEXT_FILE}" <<EOF
---
alwaysApply: true
---

# 工程上下文

记录工程结构、模块边界、依赖、运行命令和验证方式。首次接入框架时，由 \`/init\` 补全本文件。

> 最近一次自动初始化：${TIMESTAMP}
> 备份文件：${BACKUP_FILE}

## 1. 仓库概况

- 仓库名称：$(basename "${REPO_ROOT}")
- 仓库类型：$( [[ -f "${REPO_ROOT}/package.json" && ( -f "${REPO_ROOT}/pom.xml" || -f "${REPO_ROOT}/build.gradle" || -f "${REPO_ROOT}/build.gradle.kts" ) ]] && printf '混合仓库' || [[ -f "${REPO_ROOT}/package.json" ]] && printf 'Node.js / Frontend 仓库' || [[ -f "${REPO_ROOT}/pom.xml" || -f "${REPO_ROOT}/build.gradle" || -f "${REPO_ROOT}/build.gradle.kts" ]] && printf 'JVM 仓库' || printf '待人工确认' )
- 主要语言：$(detect_languages)
- 主要框架：$(detect_frameworks)
- 包管理/构建工具：$(detect_build_tools)
- 运行环境：$(detect_runtime)

## 2. 目录与模块职责

| 路径 | 职责 | 备注 |
| --- | --- | --- |
| \`src/\` | 待补充 | 自动初始化不会推断业务职责 |
| \`tests/\` | 待补充 | 如不存在可删除 |

> 只记录对需求分析和实现决策有帮助的稳定结构，不记录纯临时目录。

## 3. 目录默认适用规则映射

> 这一节用于声明“哪些目录默认适用哪些规则文件”。如果一个需求跨多个技术栈，Agent 应只对命中的目录加载对应专项规范。

| 路径前缀 | 主要技术栈 | 默认规则文件 | 备注 |
| --- | --- | --- | --- |
$(printf "%b" "${MAPPINGS}")
规则填写要求：

- \`默认规则文件\` 填绝对路径
- 一个目录可以命中通用规则 + 多个专项规则
- 如果仓库有更细粒度的子目录规范，优先写更细的映射
- 如果目录暂时没有专项规则，只写通用规则，不要伪造技术栈

## 4. 运行与验证

| 场景 | 命令 | 备注 |
| --- | --- | --- |
| 安装依赖 | 待补充 | |
| 本地启动 | 待补充 | |
| 单元测试 | 待补充 | |
| 集成测试 | 待补充 | |
| 构建/编译 | 待补充 | |
| Lint/静态检查 | 待补充 | |

## 5. 模块边界

- 哪些目录或模块允许直接修改：待补充
- 哪些目录或模块需要谨慎修改：待补充
- 哪些目录或模块默认只读：待补充

## 6. 公共接口与契约

- 对外 API：待补充
- 内部共享模块：待补充
- 重要配置入口：待补充
- 数据模型或 Schema 来源：待补充

## 7. 当前已知限制

- 兼容性约束：待补充
- 发布约束：待补充
- 性能约束：待补充
- 安全约束：待补充

## 8. 事实来源要求

- 本文件中的事实必须来源于仓库当前状态。
- 每次补充重大事实时，建议写明对应路径和符号。
- 不要把推测或未来计划写成既成事实。
EOF

echo "Updated ${CONTEXT_FILE}"
