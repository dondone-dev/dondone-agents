# Dondone Organization Agent Instructions

## Scope

This repository is the organization-level entry point for work spanning repositories owned by `dondone-dev`. Keep this file limited to durable cross-repository rules. Service implementation details belong in the service repository that owns them.

## Workspace discovery

- Treat `registry/repos.yaml` as the canonical inventory of managed repositories and their default sibling paths.
- Run `ruby scripts/check-workspace.rb` before coordinated work. A missing checkout or remote mismatch is a blocker; do not invent aliases or fallbacks.
- For every target repository, read its applicable `AGENTS.md` before editing. Target-local instructions take precedence for files in that repository.
- If a target has no `AGENTS.md`, derive commands and implementation facts from tracked files such as `README.md`, `package.json`, lockfiles, and deployment configuration.
- Use the `working-across-dondone-repos` Skill whenever a task changes, reviews, migrates, or verifies two or more registered repositories.

## Sources of truth

- Each service repository owns its code, tests, runtime configuration, deployment configuration, and service contracts.
- `dondone-brand` is the designated owner for logos, favicons, palette values, and other brand assets. Consume only files tracked in that repository; do not duplicate local untracked values here.
- Cloudflare platform best practices are owned by the upstream `cloudflare/skills` Claude Code plugin marketplace (https://github.com/cloudflare/skills). Install it via `/plugin marketplace add cloudflare/skills` and `/plugin install cloudflare@cloudflare`; do not vendor its files into `.agents/skills/`.
- The registry owns repository identity and navigation only. Do not copy package scripts, environment values, permission catalogs, API schemas, or inferred dependency graphs into it.
- Resolve contradictions in favor of the owning repository and update stale central navigation in the same change.

## Change safety

- Inspect every target worktree before editing. Preserve all pre-existing staged, modified, and untracked files.
- Do not assume that a multi-repository request authorizes edits to every registered repository. Limit changes to demonstrated owners and consumers.
- Validate each changed repository using its own documented commands. Cross-repository reasoning does not replace repository-local tests.
- Repositories have independent Git histories. Stage explicit paths and create a separate coherent commit in each changed repository.
- Never commit secrets, local CLI state, `.env` files containing credentials, or generated credential material.

## External operations

Authenticated Supabase and Cloudflare CLIs may be available locally. Their availability is not authorization to mutate databases, deploy services, change secrets, or alter production configuration. Perform external or production operations only when the user explicitly requests them in the current task, and verify the resulting state.
