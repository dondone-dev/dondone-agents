# dondone-agents

[中文文档](./README.zh.md)

The organization-level AI engineering control plane for `dondone-dev`. It provides stable repository discovery, shared safety boundaries, and reusable workflows for cross-repository work while keeping code, contracts, commands, and deployment configuration in their owning repositories.

## Workspace layout

Check out the repositories under the same parent directory by default:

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

Validate local paths and GitHub remotes before coordinated work:

```bash
ruby scripts/check-workspace.rb
```

The validator only reads local directories and Git remotes. It does not fetch, check out branches, modify files, or access production systems.

## Contents

- [`AGENTS.md`](./AGENTS.md): durable organization-level instructions and safety boundaries.
- [`registry/repos.yaml`](./registry/repos.yaml): machine-readable repository identities and default paths.
- [`.agents/skills/working-across-dondone-repos/`](./.agents/skills/working-across-dondone-repos/): workflow for cross-repository analysis, implementation, and verification.
- [`scripts/check-workspace.rb`](./scripts/check-workspace.rb): read-only workspace validator.
- [`tests/check-workspace.rb`](./tests/check-workspace.rb): isolated validator tests.

## Sources of truth

This repository owns cross-repository navigation and workflows. It does not copy implementation information that can drift:

- Service code, tests, and deployment configuration remain authoritative in the owning service repository.
- [`dondone-brand`](https://github.com/dondone-dev/dondone-brand) is the designated owner for logos, favicons, and palettes. Consume only files tracked in that repository.
- Cloudflare platform best practices (Workers, D1, Durable Objects, Agents SDK, Wrangler) are owned by the upstream [`cloudflare/skills`](https://github.com/cloudflare/skills) Claude Code plugin marketplace. Install it with `/plugin marketplace add cloudflare/skills` and `/plugin install cloudflare@cloudflare` instead of vendoring its files into `.agents/skills/`.
- A target repository's own `AGENTS.md` takes precedence for changes within that repository.
- `registry/repos.yaml` does not duplicate package scripts, environment values, permission catalogs, or inferred service dependencies.

## First-release boundary

The first release does not include Skills for Supabase data mutations or Cloudflare deployments. Locally authenticated CLIs do not imply authorization for production operations. An Agent may change external state only when the user explicitly requests it in the current task, followed by verification of the resulting state.

Additional Skills—such as Dondone application scaffolding, capability-manifest coordination, and production release orchestration—can be added individually after their real requirements and failure cases are understood.
