# Claude Harness 中文翻译版

这是 [claude-harness](https://github.com/forcoder/claude-harness) 项目的完整中文翻译版本。

## 项目概述

Claude Harness是一个为Claude Code设计的工程化设置，它超越了传统的提示词工程，为AI代理构建了**完整的运行环境**（工具链、反馈循环、生命周期管理、安全门控和编排系统）。

## 主要特色

- **Reflexion模式**：内置自我改进循环，从失败中学习
- **背压原则**：成功时只返回摘要，失败时才详细报告
- **多路径探索**：对复杂问题采用多种解决方案
- **TDD必需流程**：测试驱动开发作为标准实践
- **Hooks强制执行**：关键规则通过hooks确保100%执行

## 文件结构

```
claude-harness-chinese/
├── README_CN.md                    # 英文README的中文翻译
├── CLAUDE_CN.md                    # 全局适配核心原则（中文）
├── settings_CN.json                # 配置文件（中文注释）
├── apply_CN.sh                     # 安装脚本（中文）
│
├── agents/                         # 代理配置文件
│   ├── auto-dev_CN.md              # 全栈开发代理
│   ├── code-reviewer_CN.md         # 代码审查代理
│   ├── evaluator_CN.md             # 评估代理
│   ├── installer_CN.md             # 环境安装代理
│   └── researcher_CN.md            # 技术研究代理
│
├── rules/                          # 详细规则
│   ├── tdd-process_CN.md           # TDD流程规则
│   ├── commit-rules_CN.md          # 提交规则
│   ├── agent-orchestration_CN.md   # 代理编排规则
│   └── code-quality_CN.md          # 代码质量标准
│
└── hooks/                          # 强制执行的hook脚本
    ├── session-init_CN.sh          # 会话启动协议
    ├── stop-verify_CN.sh           # 停止验证
    └── post-edit-lint_CN.sh        # 编辑后lint检查
```

## 安装方法

将中文版本应用到你的Claude Code环境中：

```bash
# 克隆本项目
git clone <your-fork-url> claude-harness-chinese

# 运行安装脚本
cd claude-harness-chinese
chmod +x apply_CN.sh
./apply_CN.sh
```

## 与原版区别

- 所有文档和配置都翻译成中文
- 保留了原始的技术术语和架构设计
- 适合中文开发者理解和使用的表述方式
- 保持与原版完全的功能对等

## 许可证

MIT License