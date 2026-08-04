# dondone-agents

[English](./README.md)

`dondone-dev` 的组织级 AI 工程控制面。它为跨仓库工作提供稳定的仓库导航、统一安全边界和可复用工作流，同时让每个服务仓库继续拥有自己的代码、契约、命令和部署配置。

## Workspace 布局

默认将仓库检出到同一父目录：

```text
CodeHub/
├── dondone-agents/
├── dondone-api/
├── dondone-auth/
├── dondone-brand/
├── dondone-console/
├── dondone-name-risk-data/
├── dondone-tools/
├── goatcounter-lite/
└── local-time/
```

在开始跨仓库工作前验证本地路径和 GitHub remote：

```bash
ruby scripts/check-workspace.rb
```

校验器只读取本地目录和 Git remote，不会 fetch、切换分支、修改文件或访问生产环境。

## 内容

- [`AGENTS.md`](./AGENTS.md)：组织级持久规则和安全边界。
- [`registry/repos.yaml`](./registry/repos.yaml)：机器可读的仓库身份与默认路径。
- [`.agents/skills/working-across-dondone-repos/`](./.agents/skills/working-across-dondone-repos/)：跨仓库分析、实现和验收工作流。
- [`scripts/check-workspace.rb`](./scripts/check-workspace.rb)：只读 workspace 校验器。
- [`tests/check-workspace.rb`](./tests/check-workspace.rb)：校验器的隔离测试。

## 事实源

本仓库只维护跨仓库导航和工作方式，不复制容易漂移的实现信息：

- 服务代码、测试和部署配置以对应服务仓库为准。
- Logo、favicon 和色板的职责归属 [`dondone-brand`](https://github.com/dondone-dev/dondone-brand)；只消费该仓库已经跟踪的文件。
- Cloudflare 平台最佳实践（Workers、D1、Durable Objects、Agents SDK、Wrangler）由上游 [`cloudflare/skills`](https://github.com/cloudflare/skills) 这个 Claude Code 插件市场维护。请通过 `/plugin marketplace add cloudflare/skills` 和 `/plugin install cloudflare@cloudflare` 安装，不要把它的文件复制进 `.agents/skills/`。
- 每个目标仓库自己的 `AGENTS.md` 对该仓库内的修改具有优先级。
- `registry/repos.yaml` 不记录 package scripts、环境变量值、权限目录或推测的服务依赖。

## 首版边界

首版不包含 Supabase 数据变更或 Cloudflare 部署 Skill。本机 CLI 已登录不等于生产操作授权；只有用户在当前任务中明确要求时，Agent 才能执行外部状态变更并完成结果验证。

后续可在真实需求和失败案例明确后，逐个增加经过验证的 Skills，例如创建 Dondone 应用、能力清单联动和生产发布编排。
