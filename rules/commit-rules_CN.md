# 提交消息规则

核心: **变更的行如何连接到用户请求**，必须在消息中明确体现。
格式自然就好 — 认可用户实际的 git log 模式。

## 一般模式

| 类型 | 格式 | 示例 |
|---|---|---|
| Bug 修复 | `[auto-fix] 领域 - 修复内容` | `[auto-fix] 画廊预览 - 修复点赞计数准确性` |
| 文档/HANDOFF 更新 | `[docs] 更新内容` | `[docs] HANDOFF - 更新为 5/02 集成发布上下文` |
| Harness 变更 | `[harness] 变更要点` | `[harness] v2.1 — 修正委托策略` |
| 新功能 | `[feat] 领域 - 功能摘要` | `[feat] 画廊 - 添加评论点赞` |
| 重构 | `[refactor] 领域 - 变更要点` | `[refactor] 角色系统 - 模块拆分` |
| 测试 | `[test] 功能名 - 测试内容` | `[test] 投票系统 - 添加平局处理失败测试` |
| 环境/工具 | `[chore]` 或 `[installer]` | `[installer] 配置 vitest + @testing-library 环境` |

## 规则

- 领域/功能名中文或英文均可，保持一致即可
- 详细正文**仅在必要时**简短撰写 (原因/方式/结果)
- 附加 Co-Authored-By 行 (使用 Claude 时)
- 子代理执行的工作使用代理名称 (如 `[auto-dev]`)
- 仅对应用 TDD 的情况才将 `[test]` 提交与实现提交配对分离。**对 TDD 无价值的任务不强制配对分离**

## 推送策略

- 推送**始终在用户批准后**执行 (见 `feedback_work_style.md`)
- `git push --force` 仅在用户明确要求时使用，**绝对禁止对 main 分支使用**
- 推送前确认 `npm run build` 通过 (TS 项目，见 `feedback_build_verification.md`)
