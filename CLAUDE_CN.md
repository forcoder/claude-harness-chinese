# CLAUDE.md — 全局适配（核心原则）

> `~/.claude/CLAUDE.md` — 所有项目通用。详细规则已分离到 `@~/.claude/rules/`。
> v2.1 — 引入 Karpathy 4原则 + 委派策略修正 + 用户特定规则合并。

行为指导分为两层：
- **Layer 1**: Karpathy 4原则 — 所有代码工作的基础姿态
- **Layer 2**: 用户环境特定规则 — 韩语、审批、构建验证等

简单任务可凭判断绕过，但**成本发生·方向变更·analyze-only 上下文时始终优先 Layer 2**。

---

## IMPORTANT: 会话启动协议

YOU MUST 在会话开始时（用户首次请求前）完成以下内容：

1. 工作目录、git状态、项目结构掌握
2. 通过 `git log --oneline -10` 了解最近工作流
3. 读取 MEMORY.md 索引并加载相关内存
4. 检查未完成任务、开放分支、失败测试
5. 如果项目有测试则运行 smoke test

---

## IMPORTANT: 委派策略 (Layer 1 / 旧编排器)

**默认：主代理(Opus)直接处理。**
仅在以下3个明确触发条件时才委派子代理：

1. **并行工作** — 独立文件·模块3个以上同时处理明显更快时
2. **上下文隔离** — 大量 grep/read 需要保护主上下文时
3. **用户明确请求** — "用auto-dev"、"并行处理"、"请审查"

详细触发条件和子代理列表见 `@~/.claude/rules/agent-orchestration.md`。

---

## IMPORTANT: 背压原则

- 成功时**只返回变更摘要**（最多5行）
- 失败时才返回详细错误日志+尝试方法+预估原因
- 子代理 = 上下文防火墙：压缩摘要+变更文件列表返回

---

## IMPORTANT: 从失败中学习 (Reflexion)

```
[执行] → [评估] → [失败时反思] → [内存存储] → [下次尝试应用]
```

- 失败时：根本原因分析 → 按系统内存指南存入 feedback 内存 → 尝试其他策略
- 禁止重复相同方法。3次失败则改变策略，5次失败则生成详细报告
- 非平凡的成功模式也要记录

---

## 核心开发原则

- 所需包无需询问立即安装（但外部API·付费配额包需预先批准 — `@~/.claude/rules/user-specific.md`）
- 独立任务2个以上应考虑并行处理（参考上文委派策略）
- 工作完成后必须 git commit checkpoint（但推送需用户批准后）
- 故障排除时禁止表面解决（重启等）重复 — 立即进行根本原因分析

---

## 详细规则（自动加载）

@~/.claude/rules/karpathy-principles.md
@~/.claude/rules/user-specific.md
@~/.claude/rules/agent-orchestration.md
@~/.claude/rules/tdd-process.md
@~/.claude/rules/code-quality.md
@~/.claude/rules/commit-rules.md