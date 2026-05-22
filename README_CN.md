# claude-harness（Claude Code 适配套件）

超越提示词工程，为 AI 代理设计**完整运行系统**（工具链、反馈循环、生命周期、安全门、编排）。

---

## 为什么需要适配工程？

| 阶段 | 时期 | 关注点 |
|------|------|------|
| 提示词工程 | 2022-2024 | 单一输入优化 |
| 上下文工程 | 2025 | 动态上下文构建 |
| **适配工程** | **2026~** | **全系统运行设计** |

当模型性能趋于同质化，差异化来自**模型周围的系统**。

---

## 架构

```
┌─────────────────────────────────────────────────┐
│                 主代理（Opus）                    │
│          规划 · 判断 · 委派 · 协调               │
│                                                  │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐          │
│  │Reflexion│ │ 背压      │ │ 多路径    │          │
│  │  Loop   │ │  原则     │ │  探索     │          │
│  └────┬────┘ └─────┬────┘ └────┬─────┘          │
│       │            │           │                 │
│  ┌────▼────────────▼───────────▼─────┐           │
│  │       子代理编排层                  │           │
│  └────┬────┬────┬────┬────┬──────────┘           │
└───────┼────┼────┼────┼────┼──────────────────────┘
        │    │    │    │    │
   ┌────▼┐┌─▼──┐┌▼───┐┌▼──┐┌▼────────┐
   │auto ││code││inst││res││evaluator│
   │-dev ││-rev││all ││ear││(反思    │
   │     ││iew ││er  ││ch ││ 评估者) │
   └─────┘└────┘└────┘└───┘└─────────┘
   Sonnet  Sonnet Sonnet Sonnet Sonnet
```

---

## v2.0 主要变更

### CLAUDE.md 精简 + rules 分离

**之前（v1）：** CLAUDE.md 205行扁平化写入所有规则 → 越长越容易被忽略

**之后（v2）：** CLAUDE.md 68行核心内容 + `rules/` 4个文件分离

- Anthropic 官方推荐：CLAUDE.md 应**200行以内**，使用`IMPORTANT`/`YOU MUST`强调表达
- 详细规则通过`@~/.claude/rules/文件.md`引入管理

### Hooks 强制规则执行

**之前：** CLAUDE.md 所有规则都是"建议"级别（80%遵守率）

**之后：** 必须执行的规则通过 hooks 实现 100% 强制

| Hook | 事件 | 作用 |
|------|--------|------|
| `session-init.sh` | SessionStart | 会话启动协议强制注入 |
| `stop-verify.sh` | Stop | 代码变更时测试通过前阻止退出 |
| `post-edit-lint.sh` | PostToolUse | Write/Edit 后自动执行 lint |

> Anthropic 官方原则："CLAUDE.md 是顾问式的，hooks 是决定论的。必须执行的内容放在 hooks 中。"

---

## 代理配置

| 代理 | 角色 | 工具 | 特点 |
|---------|------|------|------|
| **auto-dev** | 代码实现、重构、bug修复 | Read, Write, Edit, Bash, Glob, Grep | 内置 TDD + Reflexion，最多50轮 |
| **code-reviewer** | 代码审查、安全/质量检查 | Read, Glob, Grep（只读） | 无代码修改权限 |
| **installer** | 包安装、MCP注册、环境配置 | Read, Write, Bash, Glob, Grep | 安装后自动验证 |
| **researcher** | 技术调研、架构分析 | Read, Glob, Grep, WebSearch, WebFetch | 可外部调研 |
| **evaluator** | 代理输出评估、反思反馈 | Read, Glob, Grep（只读） | Reflexion 评估者 |

---

## 核心机制

### 1. Reflexion 模式（自我改进循环）

通过提示词实现类似强化学习的自改进。

```
[执行动作] → [结果评估] → [失败时反思] → [记忆存储] → [下次尝试应用]
     ↑__________________________________________________|
```

- 失败时：根本原因分析 → 记录到`reflexion-log.md` → 调整策略后重试
- 成功时：非平凡模式则记录到 feedback 内存
- evaluator 代理进行多维评估（正确性/测试/代码/副作用/效率）

### 2. 背压原则

> "成功是沉默的，失败才详细"

- 成功时：仅返回变更摘要（最多5行）
- 失败时才返回详细错误日志+尝试方法+预估原因
- 子代理 = 上下文防火墙：独立处理，只返回压缩摘要

### 3. 多路径探索

对复杂问题采用多种方法而非单一路径。

- **触发条件**：连续2次同类失败 / 需要架构决策
- **方法**：在隔离 worktree 环境中并行执行2-3种方法
- **选择**：evaluator 评估 → 采纳最优路径，其余废弃

### 4. TDD 必需流程

所有代码变更必须遵循此顺序：

```
编写失败测试 → 确认失败 → 提交失败测试 → 代码实现 → 测试通过 → 提交实现
```

### 5. 会话启动协议

每个会话开始时`SessionStart` hook 强制注入：

```
环境检查 → git历史 → 内存加载 → 进度状态掌握 → 基线测试
```

---

## 文件结构

```
claude-harness/
├── CLAUDE.md              # 全局适配核心原则 (~68行)
├── settings.json          # hooks（强制执行）+ 权限设置
├── agents/
│   ├── auto-dev.md        # 全栈开发代理（内置Reflexion）
│   ├── code-reviewer.md   # 只读代码审查代理
│   ├── evaluator.md       # Reflexion 评估代理
│   ├── installer.md       # 环境配置/包安装代理
│   └── researcher.md      # 技术调研/分析代理
├── rules/
│   ├── tdd-process.md     # TDD 4阶段详细规则
│   ├── commit-rules.md    # 提交消息规则
│   ├── agent-orchestration.md  # 并行工作/多路径规则
│   └── code-quality.md    # 代码质量/包/MCP规则
├── hooks/
│   ├── session-init.sh    # 会话启动协议强制
│   ├── stop-verify.sh     # 测试通过前阻止退出
│   └── post-edit-lint.sh  # 文件修改后自动lint
└── README.md
```

### CLAUDE.md vs rules vs hooks 决策标准

| 条件 | 使用位置 |
|------|----------|
| 每次都必须无条件执行 | **hooks/** |
| 所有会话适用的核心原则 | **CLAUDE.md** |
| 主题性详细规则 | **rules/** |
| 隔离的特殊化任务 | **agents/** |

---

## 安装

将文件放置到 `~/.claude/` 目录：

```bash
# 克隆
git clone https://github.com/susia101/claude-harness.git

# 复制
cp claude-harness/CLAUDE.md ~/.claude/CLAUDE.md
cp claude-harness/settings.json ~/.claude/settings.json
cp -r claude-harness/agents/ ~/.claude/agents/
cp -r claude-harness/rules/ ~/.claude/rules/
cp -r claude-harness/hooks/ ~/.claude/hooks/

# 授权hooks可执行
chmod +x ~/.claude/hooks/*.sh
```

> **注意：** `settings.json` 中如有项目特定设置（MCP服务器、插件等）请合并，覆盖会丢失原有设置。

---

## 令牌使用量

整个适配设置的静态令牌成本：

| 组件 | 令牌数 |
|----------|------|
| CLAUDE.md (核心) | ~1,200 |
| rules/ (4个文件) | ~2,000 |
| auto-dev | ~2,000 |
| evaluator | ~1,100 |
| code-reviewer | ~630 |
| installer | ~750 |
| researcher | ~680 |
| **总计** | **~8,360** |

Claude Code 1M 上下文的**0.8%**。虽然v2精简了CLAUDE.md，但rules文件通过@import加载，总令牌数相同。通过Reflexion减少重试和背压消除不必要输出来节省实际运行令牌。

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