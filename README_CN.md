# claude-harness

Claude Code 的 Harness（哈内斯）工程配置。

超越提示工程，设计 AI Agent 的**整体运行环境**（工具、反馈循环、生命周期、安全门控、委托编排）。

---

## 为什么要做 Harness（哈内斯）工程？

| 阶段 | 时期 | 重点 |
|------|------|------|
| 提示工程 | 2022-2024 | 单次输入优化 |
| 上下文工程 | 2025 | 动态上下文构建 |
| **Harness 工程** | **2026~** | **系统整体运行设计** |

随着模型性能趋于同质化，差异化不在模型本身，而在**围绕模型构建的系统**。

---

## 架构

```
┌─────────────────────────────────────────────────┐
│                 Main Agent (Opus)                │
│              计划 · 判断 · 委托 · 协调            │
│                                                  │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐          │
│  │自省     │ │ 背压     │ │ 多路径   │          │
│  │ 循环    │ │ 原则     │ │ 探索     │          │
│  └────┬────┘ └────┬─────┘ └────┬─────┘          │
│       │           │            │                 │
│  ┌────▼────────────▼────────────▼─────┐           │
│  │         子代理委托编排               │           │
│  └────┬────┬────┬────┬────┬──────────┘           │
└───────┼────┼────┼────┼────┼──────────────────────┘
        │    │    │    │    │
   ┌────▼┐┌─▼──┐┌▼───┐┌▼──┐┌▼────────┐
   │auto ││code││inst││res││evaluator│
   │-dev ││-rev││all ││ear││(自省    │
   │     ││iew ││er  ││ch ││ 评估者) │
   └─────┘└────┘└────┘└───┘└─────────┘
   Sonnet  Sonnet Sonnet Sonnet Sonnet
```

---

## v2.0 主要变更

### CLAUDE.md 精简 + rules 分离

**之前 (v1)：** CLAUDE.md 205 行扁平化写入所有规则 → 越长被忽略概率越高

**之后 (v2)：** CLAUDE.md 仅保留 68 行核心 + 分离至 `rules/` 4 个文件

- Anthropic 官方建议：CLAUDE.md **200 行以内**，使用 `IMPORTANT`/`YOU MUST` 强调
- 详细规则通过 `@~/.claude/rules/文件.md` import 管理

### 通过 Hooks 强制执行规则

**之前：** CLAUDE.md 所有规则都是"请求"级别（80% 遵守率）

**之后：** 必须执行的规则通过 hooks 100% 强制

| Hook | 事件 | 作用 |
|------|------|------|
| `session-init.sh` | SessionStart | 强制注入会话启动协议 |
| `stop-verify.sh` | Stop | 阻止测试通过前退出 |
| `post-edit-lint.sh` | PostToolUse | Write/Edit 后自动运行 lint |

> Anthropic 官方原则："CLAUDE.md 是顾问性质，hooks 是确定性。必须执行的使用 hooks。"

---

## Agent 配置

| Agent | 角色 | 工具 | 特点 |
|---------|------|------|------|
| **auto-dev** | 代码实现、重构、bug 修复 | Read, Write, Edit, Bash, Glob, Grep | 内置 TDD + 自省，最多 50 轮 |
| **code-reviewer** | 代码 review、安全/质量检查 | Read, Glob, Grep（只读） | 无代码修改权限 |
| **installer** | 包安装、MCP 注册、环境设置 | Read, Write, Bash, Glob, Grep | 安装后自动验证 |
| **researcher** | 技术调研、架构分析 | Read, Glob, Grep, WebSearch, WebFetch | 可进行外部调研 |
| **evaluator** | Agent 输出评估、自省反馈 | Read, Glob, Grep（只读） | 自省评估者 |

---

## 核心机制

### 1. 自省模式（Verbal Reinforcement Learning）

通过提示基础实现类似强化学习的自我改进。

```
[执行行为] → [评估结果] → [失败时反思] → [保存记忆] → [下次尝试时应用]
     ↑__________________________________________________|
```

- 失败时：分析根本原因 → 记录到 `reflexion-log.md` → 改变策略后重试
- 成功时：如果模式不显而易见，记录到 feedback 记忆
- evaluator agent 执行多维评估（准确性/测试/代码/副作用/效率）

### 2. 背压原则

> "成功保持沉默，失败才详细"

- 成功时：变更文件列表 + 一行摘要（最多 5 行）
- 失败时：详细返回错误内容 + 反思分析 + 下一步策略
- 子代理 = 上下文防火墙：在独立上下文中处理，仅返回压缩摘要

### 3. 多路径探索

在复杂问题上尝试多种方法而非单一路径。

- **触发条件**：同一类型连续失败 2 次 / 需要架构决策
- **方法**：在 worktree 隔离环境中并行执行 2-3 种方法
- **选择**：evaluator 评估 → 采纳最优路径，其余丢弃

### 4. TDD 必需流程

所有代码变更必须遵循此顺序：

```
编写失败测试 → 确认失败 → 提交失败测试 → 实现代码 → 测试通过 → 提交实现
```

### 5. 会话启动协议

每次会话开始时 `SessionStart` hook 强制注入：

```
环境确认 → git 历史 → 加载记忆 → 了解进展状态 → 基准测试
```

---

## 文件结构

```
claude-harness/
├── CLAUDE.md              # 全局 Harness 核心原则（约 68 行）
├── settings.json          # hooks（强制执行）+ permissions
├── agents/
│   ├── auto-dev.md        # 全栈开发 Agent（内置自省）
│   ├── code-reviewer.md   # 只读代码 review Agent
│   ├── evaluator.md       # 自省评估 Agent
│   ├── installer.md       # 环境设置/包安装 Agent
│   └── researcher.md      # 技术调研/分析 Agent
├── rules/
│   ├── tdd-process.md     # TDD 四阶段详细规则
│   ├── commit-rules.md    # 提交消息规则
│   ├── agent-orchestration.md  # 并行工作/多路径规则
│   └── code-quality.md    # 代码质量/包/MCP 规则
├── hooks/
│   ├── session-init.sh    # 强制会话启动协议
│   ├── stop-verify.sh     # 阻止测试通过前退出
│   └── post-edit-lint.sh  # 文件修改后自动 lint
└── README.md
```

### CLAUDE.md vs rules vs hooks 决策标准

| 条件 | 使用 |
|------|------|
| 每次无例外必须执行 | **hooks/** |
| 所有会话适用的核心原则 | **CLAUDE.md** |
| 按主题的详细规则 | **rules/** |
| 隔离的专门工作 | **agents/** |

---

## 安装

将文件放置在 `~/.claude/` 目录：

```bash
# 克隆
git clone https://github.com/susia101/claude-harness.git

# 复制
cp claude-harness/CLAUDE.md ~/.claude/CLAUDE.md
cp claude-harness/settings.json ~/.claude/settings.json
cp -r claude-harness/agents/ ~/.claude/agents/
cp -r claude-harness/rules/ ~/.claude/rules/
cp -r claude-harness/hooks/ ~/.claude/hooks/

# 赋予 hooks 执行权限
chmod +x ~/.claude/hooks/*.sh
```

> **注意：** 如果 `settings.json` 中有项目特定配置（MCP 服务器、插件等），请合并。覆盖会导致现有配置丢失。

---

## Token 使用量

完整 Harness 配置的静态 Token 成本：

| 组成部分 | Token |
|----------|------|
| CLAUDE.md（核心） | ~1,200 |
| rules/（4 个文件） | ~2,000 |
| auto-dev | ~2,000 |
| evaluator | ~1,100 |
| code-reviewer | ~630 |
| installer | ~750 |
| researcher | ~680 |
| **总计** | **~8,360** |

仅占用 Claude Code 1M 上下文的 **0.8%**。v2 中精简了 CLAUDE.md，但 rules 文件通过 @import 加载，总 Token 不变。自省机制减少重试次数，背压原则减少不必要的输出，实际运行时 Token 反而节省。

---

## 参考资料

- [Effective Harnesses for Long-Running Agents — Anthropic](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- [Harness Engineering — OpenAI](https://openai.com/index/harness-engineering/)
- [Claude Code Hooks Reference](https://code.claude.com/docs/en/hooks)
- [Claude Code Memory & CLAUDE.md](https://code.claude.com/docs/en/memory)
- [Claude Code Best Practices](https://code.claude.com/docs/en/best-practices)
- [Claude Code Custom Subagents](https://code.claude.com/docs/en/sub-agents)
- [Building AI Coding Agents for the Terminal (arxiv)](https://arxiv.org/html/2603.05344v1)
- [Reflexion: Language Agents with Verbal Reinforcement Learning (arxiv)](https://arxiv.org/abs/2303.11366)
- [DeepSeek-R1: Incentivizing Reasoning via RL (arxiv)](https://arxiv.org/abs/2501.12948)

---

## 许可证

MIT