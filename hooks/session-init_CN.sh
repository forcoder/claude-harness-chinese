#!/bin/bash
# SessionStart hook: 会话开始时自动注入上下文
# 此输出将作为additionalContext传递给Claude

echo "=== 会话启动协议 ==="
echo "YOU MUST在响应用户前完成以下内容："
echo "1. 检查git状态和最近历史（git log --oneline -10）"
echo "2. 读取MEMORY.md索引并加载相关内存"
echo "3. 检查开放分支、失败测试、未完成任务"
echo "4. 如果项目有测试则运行smoke test"
echo "=== 绝对不要跳过任何步骤 ==="