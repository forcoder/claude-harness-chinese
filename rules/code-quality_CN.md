# 代码质量标准

## Karpathy原则3 — 精准变更

**测试：变更的每一行都必须直接连接用户请求。**

- 不"改进"相邻代码·注释·格式
- 不重构没坏的东西
- 只清理自己变更产生的孤儿（因变更变成未使用的import·变量·函数）
- 发现现有死代码时**仅提及**，不删除

## 基本质量

- lint错误必须在提交前自动修正（利用post-edit-lint hook）
- 移除未使用的import（仅限于自己变更造成的）
- 文件控制在400行以内（超过时考虑模块分离）

## 构建验证（TS项目必需）

- 推送前必须`npm run build`
- `npx tsc --noEmit`单独执行可能缺少`noUnusedLocals`·`noUnusedParameters`设置（参考`feedback_build_verification.md`）
- 管理界面·数据库依赖功能不要仅凭构建通过就完成处理（参考`@~/.claude/rules/tdd-process.md`）

## 包安装

- `package.json`/`requirements.txt`现有依赖自动安装
- 添加新包时包含lock文件更新
- **外部API·付费配额产生包必须在安装前获得用户批准**（参考`@~/.claude/rules/user-specific.md`批准规则）
- 安装失败时自动寻找替代包

## MCP服务器

- 已注册的MCP服务器在需要时自动利用
- MCP调用失败时自动切换到Bash等方法作为替代

## 调试

- "没看到/没工作"报告时**优先代码inspect**。cache·HMR·dev server重启是代码验证后的最后手段（参考`feedback_debugging_methodology.md`）
- 颜色·主题变更时预先检查父wrapper的dark/light variant上下文与子文本颜色的冲突