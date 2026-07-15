---
name: working-across-dondone-repos
description: Use when a change, architecture review, migration, incident investigation, or verification spans two or more repositories registered in dondone-agents.
---

# Working Across Dondone Repositories

## Overview

Use the central registry for deterministic discovery while treating each target repository as the authority for its own implementation. Coordinate the work; do not create a second source of truth.

## Workflow

1. Read `registry/repos.yaml` from the `dondone-agents` root. Select only repositories supported by the request or by evidence from owning contracts and consumers.
2. Run `ruby scripts/check-workspace.rb`. Stop on missing checkouts or remote mismatches; report the validator's clone hint instead of guessing another path.
3. In every selected repository:
   - inspect `git status --short --branch` before editing;
   - read its applicable `AGENTS.md` if present;
   - read tracked repository-owned documentation and configuration needed to discover current commands and contracts.
4. Identify the contract owner before editing consumers. Trace actual definitions and usage from source; do not encode an inferred dependency graph in the central registry.
5. State the repositories in scope and the reason each one must change. Preserve all pre-existing work and avoid unrelated cleanup.
6. Implement and test within each repository according to its local instructions. Run focused tests during development and the repository's complete relevant verification before completion.
7. Recheck cross-repository invariants at the contract boundary. Examples include published versus consumed scopes, schemas, URLs, generated artifacts, and rollout ordering.
8. Inspect each diff and staged diff independently. Stage explicit paths and create one coherent commit per changed Git repository. Report commit and verification status per repository.

## External state

Treat deploys, database mutations, secret changes, capability approvals, and production configuration as separate operations. Local Supabase or Cloudflare authentication does not grant permission. Execute them only when the user's current request explicitly authorizes them, then verify the resulting external state.

## Quick reference

| Need | Authority |
|---|---|
| Repository path and GitHub identity | `registry/repos.yaml` |
| Workspace integrity | `ruby scripts/check-workspace.rb` |
| Local editing rules | Target repository `AGENTS.md` |
| Build, test, and deploy commands | Target repository tracked files |
| Brand asset ownership | `dondone-brand`; consume tracked files only |
| Production mutation permission | Current user request |

## Common mistakes

- Do not assume every `dondone-*` repository is in scope.
- Do not copy service commands, permissions, schemas, or theme values into this Skill.
- Do not hide a missing repository behind an alternate directory name.
- Do not combine independent repositories into a fictional single commit.
- Do not treat a clean test in one repository as verification of the coordinated contract.
