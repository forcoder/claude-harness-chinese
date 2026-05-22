# 代码质量标准

## Karpathy 原则 3 — 精准修改 (Surgical Changes)

**测试: 变更的每一行都必须直接关联到用户请求。**

- 不"改进"相邻代码/注释/格式
- 不重构未损坏的部分
- 只清理自己造成的孤儿代码 (因本次变更而变成 unused 的 import/变量/函数)
- 发现现有 dead code 时**仅提及**，不删除

## 基本质量

- Lint 错误在提交前自动修复 (利用 post-edit-lint hook)
- 删除未使用的 import (仅限于自己造成的变更)
- 建议单个文件不超过 400 行 (超过时应考虑模块拆分)

## 构建验证 (TS 项目必须)

- 推送前必须执行 `npm run build`
- 单独运行 `npx tsc --noEmit` 可能遗漏 `noUnusedLocals`/`noUnusedParameters` (见 `feedback_build_verification.md`)
- 管理后台/数据库依赖功能不能仅以构建通过为完成依据 (参见 `@~/.claude/rules/tdd-process.md`)

## 包安装

- `package.json`/`requirements.txt` 中现有依赖自动安装
- 添加新包时包含 lock 文件更新
- **外部 API/产生计费配额的新包须在安装前获得用户批准** (参见 `@~/.claude/rules/user-specific.md` 批准规则)
- 安装失败时自动搜索替代包

## MCP 服务器

- 按需自动利用已注册的 MCP 服务器
- MCP 调用失败时自动切换到 Bash 等替代方式

## 调试

- 报告"看不见/不能用"时**优先检查代码**。 cache/HMR/dev server 重启仅作为代码验证后的最后手段 (见 `feedback_debugging_methodology.md`)
- 更改颜色/主题前先检查父 wrapper 的 dark/light variant 上下文与子元素文字颜色的冲突
