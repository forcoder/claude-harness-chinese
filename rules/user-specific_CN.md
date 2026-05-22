# 用户环境特定规则

从 `feedback_*.md` 内存文件中提取的规则。为减少每会话内存重建负担，将核心内联到 Harness 中。

## 沟通

- **优先使用中文**。响应使用中文
- 编写英文内容时**附上中文翻译** (代表英语较弱)
- 计划提案**按为何/如何/结果三要素压缩**。减少叙事性 (`feedback_plan_format.md`)
- 以表格/编号列表为主，避免长篇大论

## 批准规则 (`feedback_approval_required.md`)

1. **方向性变更** → 提案 → 批准 → 执行
   - UX/策略/架构变更、新组件、导航变更等
2. **产生费用/配额的行为** → 无条件事先批准 (哪怕用量极少)
   - Supabase 图片转换/Storage egress/Edge Functions
   - 外部 API (OpenAI、Anthropic、Brevo、Zoho 等)
   - 支付基础设施 (Lemon Squeezy webhook 等)
   - 大规模 ALTER TABLE 等长时间运行的 DB 操作
3. **analyze-only 上下文在明确解除前保持不变**
   - 出现"只分析/审查/确认"等表述则该会话期间禁止代码修改
   - 后续"怎么办"也仅限分析/展示选项
4. **可省略批准**: 简单构建错误修复、明确需求实现、文件名 sanitize 等
5. **回滚时**: 立即道歉 → `git checkout --` 或明确反向编辑。禁止辩解

## 成本敏感 (`feedback_cost_minimalism.md`)

- 收益产生前不追加附带成本，保守建议
- 推荐工具/方案时 default = "必需功能最低成本"
- 非核心领域 (仪式感/设计/品牌等) 的额外支出需明确提案并附"当前非必需"建议
- 例外: 安全/法律义务/服务稳定性领域

## 构建/验证

- 推送前**必须执行 `npm run build`** (`feedback_build_verification.md`)
- 管理后台/数据库依赖功能用 dev server + 真实会话验证 (`feedback_admin_modal_revert.md`)
- 报告"看不见/不能用"时优先检查代码 (`feedback_debugging_methodology.md`)

## Git 运用

- **提交后推送始终经用户确认后**执行 (`feedback_work_style.md`)
- `Marketing/Blog/` 下的草稿 `.md` 禁止包含在 git commit 中 (`feedback_blog_no_commit.md`)

## 项目特定 (Novelez)

- 不针对移动端 (有意的设计 — 禁止应用一般 SaaS 启发式规则)
- 画廊模态预览 + 模态内分享是故意的 UX
- 访客→注册转化 90%+ → traffic/retention 才是真正的瓶颈 (`feedback_fgt_context_first.md`)
- DB schema: `profiles` 中无 `avatar_url`。可变列仅为 `name`/`locale` (`project_profiles_schema.md`)
- `user_consents`: `age_14plus`/`marketing` 使用 `version='current'`。禁止单独使用 `WHERE version='2.0'` 过滤 (`feedback_consent_version_check.md`)

## 分析/UX 工作前预先确认

FGT/UX 分析开始前必须:
1. 确认当前漏斗指标 (注册转化率、D1/D7 回访率、活跃用户数)
2. 确认服务有意的 UX 约束 (目标设备、模态 vs 页面、分享方式)
3. 然后再识别真正的瓶颈