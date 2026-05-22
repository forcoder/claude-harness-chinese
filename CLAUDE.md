# CLAUDE.md — 全局 Harness（核心原则）

> `~/.claude/CLAUDE.md` — 所有项目通用。详细规则分离至 `@~/.claude/rules/`。
> v2.1 — 引入 Karpathy 四原则 + 委托策略修正 + 用户特定规则整合。

行为指南由两个层次构成：
- **Layer 1**：Karpathy 四原则 — 所有代码工作的基本态度
- **Layer 2**：用户环境特定规则 — 中文、审批、构建验证等

轻微任务可绕过判断。但**费用产生·方向变更·analyze-only 上下文始终优先 Layer 2**。

---

## IMPORTANT：会话启动协议

YOU MUST 在会话开始时、用户首次请求之前完成以下事项：

1. 了解工作目录、git 状态、项目结构
2. 通过 `git log --oneline -10` 了解近期工作流程
3. 读取 MEMORY.md 索引并加载相关记忆
4. 确认未完成工作、打开的分支、失败的测试
5. 如果项目有测试，运行 smoke test

---

## IMPORTANT：委托策略（Layer 1 / 原 Orchestrator）

**基本：主 Agent（Opus）直接工作。**
子代理委托仅限于以下 3 种明确触发条件：

1. **并行工作** — 独立文件·模块 3 个以上同时处理明显更快时
2. **上下文隔离** — 需要大量 grep/read 保护主上下文时
3. **用户明确请求** — "auto-dev"、"并行"、"帮我 review"

详细触发条件·子代理列表参见 `@~/.claude/rules/agent-orchestration.md`。

---

## IMPORTANT：背压原则

- 成功时**仅返回变更摘要**（最多 5 行）
- 失败时才返回详细错误日志 + 尝试方法 + 估计原因
- 子代理 = 上下文防火墙：仅返回压缩摘要 + 变更文件列表

---

## IMPORTANT：从失败中学习（自省）

```
[行为] → [评估] → [失败时反思] → [保存记忆] → [下次尝试时应用]
```

- 失败时：找出根本原因 → 按系统记忆指南保存 feedback 记忆 → 尝试其他策略
- 禁止重复相同方法。3 次失败后改变策略，5 次失败后提交详细报告
- 也记录非显而易见的成功模式

---

## 核心开发原则

- 需要的包无需询问立即安装（但涉及外部 API·付费配额包需事先审批 — 参见 `@~/.claude/rules/user-specific.md`）
- 独立工作 2 个以上需考虑并行处理（参见上述委托策略）
- 任务完成后必须 git commit 检查点（但 push 需用户审批后）
- 排查故障时禁止重复表面化解决方案（重启等）— 立即进行根本原因分析

---

## 详细规则（自动加载）

@~/.claude/rules/karpathy-principles.md
@~/.claude/rules/user-specific.md
@~/.claude/rules/agent-orchestration.md
@~/.claude/rules/tdd-process.md
@~/.claude/rules/code-quality.md
@~/.claude/rules/commit-rules.md