# Dondone Agent Control Plane Design

## Purpose

`dondone-agents` is the organization-level entry point for AI-assisted work across repositories owned by `dondone-dev`. It provides stable navigation, shared operating rules, and reusable workflows without copying implementation details from service repositories.

## Boundaries

The first release contains only the deterministic foundation:

- organization-level `AGENTS.md` instructions;
- a machine-readable repository registry;
- one cross-repository workflow Skill;
- a read-only workspace validation script;
- concise contributor documentation.

It does not deploy services, mutate Supabase, invoke Cloudflare production operations, store secrets, or define service-owned contracts.

## Source-of-truth model

Central information is limited to stable repository identity and ownership. Each target repository remains authoritative for its implementation, local instructions, commands, deployment configuration, and tests.

- `dondone-brand` is the designated owner for logos, favicons, palette values, and other brand assets; only tracked assets may be consumed.
- Service repositories own their runtime and deployment configuration.
- A target repository's nearest `AGENTS.md` overrides organization-level guidance for files within that repository.
- The registry records the default sibling checkout location, but workflows verify the actual Git remote before relying on it.

The `local-time` checkout uses the canonical `dondone-dev/local-time` repository name and sibling path, following the same rules as every other registry entry.

## Components

### Root instructions

`AGENTS.md` defines the discovery order for cross-repository work, protection of unrelated changes, validation expectations, commit scope, brand ownership, and production-operation boundaries. It stays concise so it is loaded cheaply at the beginning of each run.

### Repository registry

`registry/repos.yaml` contains one record per confirmed repository. Each record has:

- canonical repository name;
- GitHub slug;
- default path relative to `dondone-agents`;
- repository kind;
- short, source-backed responsibility;
- authoritative files that an agent can inspect when relevant.

The registry does not encode inferred service dependencies or duplicate package scripts.

### Cross-repository Skill

`.agents/skills/working-across-dondone-repos/` is activated for coordinated changes, architecture reviews, and multi-service verification. Its workflow is:

1. read the registry and identify repositories in scope;
2. run the read-only workspace validator;
3. inspect each target worktree and its local `AGENTS.md` before editing;
4. identify contract owners and consumers from repository evidence;
5. plan and implement changes without overwriting unrelated work;
6. run target-owned verification commands;
7. report and commit each repository independently.

It must not infer permission to deploy or perform production data changes.

### Workspace validator

`scripts/check-workspace.rb` parses the registry using Ruby's standard YAML library. It validates exact keys, field types, formats, and unique identities, then verifies that every registered sibling path exists, is a Git worktree, and has the registered `origin` GitHub slug. It is read-only and exits non-zero with actionable diagnostics when the workspace differs from the registry.

## Error handling

- A missing repository is reported with its expected sibling path and clone source.
- A remote mismatch is reported as an error; it is never silently accepted as an alias.
- Missing local `AGENTS.md` is allowed because not every existing repository has one; the Skill falls back to repository documentation and configuration.
- A dirty worktree is not an error, but the workflow must inventory and protect its existing changes.
- Production credentials or CLI login state are outside validator scope.

## Verification

- Automated tests exercise a complete workspace, a missing checkout, and a mismatched remote in temporary directories.
- The validator is run against the real sibling workspace.
- The Skill passes structural validation and a forward scenario verifies that an agent discovers repositories, reads target-local instructions, protects dirty worktrees, validates each repository, and avoids unauthorized production operations.
- A final scan confirms that `local-time` uses its canonical name consistently.
