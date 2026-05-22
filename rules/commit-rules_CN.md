# 提交消息规则

核心：**变更的每一行如何连接用户请求**必须在消息中明确显示。
形式自然 — 承认使用用户的实际git log模式。

## 通用模式

| 类型 | 格式 | 示例 |
|---|---|---|
| Bug修复 | `[auto-fix] 领域 - 修复内容` | `[auto-fix] 画廊预览 - 喜欢数准确性修复` |
| 文档/HANDOFF更新 | `[docs] 更新内容` | `[docs] HANDOFF - 5/02 集成启动上下文更新` |
| 适配变更 | `[harness] 变更概要` | `[harness] v2.1 — 委派策略修正` |
| 功能添加 | `[feat] 领域 - 功能摘要` | `[feat] 画廊 - 评论喜欢添加` |
| 重构 | `[refactor] 领域 - 变更概要` | `[refactor] 角色系统 - 模块分离` |
| 测试 | `[test] 功能名 - 测试内容` | `[test] 投票系统 - 平局处理失败测试添加` |
| 环境/工具 | `[chore]`或`[installer]` | `[installer] vitest + @testing-library环境配置` |

## 规则

- 领域·功能名使用韩语或英语，保持一致性
- 详细正文仅在需要时，简短（为什么·怎么做·结果）
- 附加Co-Authored-By行（使用Claude时）
- 子代理执行的工作使用代理名称（例如：`[auto-dev]`）
- 仅当应用TDD时才将`[test]`提交与实现提交配对分离。**对没有价值的TDD工作不强制配对分离**

## 推送政策

- 推送始终在**用户批准后**执行（`feedback_work_style.md`）
- `git push --force`仅在用户明确要求时，**main分支绝对禁止**
- 推送前确认`npm run build`通过（TS项目，`feedback_build_verification.md`）