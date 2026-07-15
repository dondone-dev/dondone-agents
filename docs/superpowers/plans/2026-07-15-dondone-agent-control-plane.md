# Dondone Agent Control Plane Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the deterministic organization-level foundation for AI-assisted work across the `dondone-dev` repositories.

**Architecture:** Keep cross-repository identity and workflow in `dondone-agents`, while each service repository remains authoritative for implementation and commands. A strict YAML registry drives a read-only Ruby validator and one progressively disclosed cross-repository Skill.

**Tech Stack:** Markdown, YAML, Ruby standard library, shell-based test runner, Agent Skills format

## Global Constraints

- Do not add deployment, Supabase mutation, or Cloudflare production operations.
- Do not store secrets or local credential state.
- Use the canonical `dondone-dev/local-time` identity and `../local-time` path without aliases.
- Do not duplicate brand tokens; reference `dondone-brand`.
- Preserve unrelated changes in every sibling worktree.

---

### Task 1: Workspace registry and validator

**Files:**
- Create: `registry/repos.yaml`
- Create: `scripts/check-workspace.rb`
- Create: `tests/check-workspace.rb`

**Interfaces:**
- Consumes: sibling Git worktrees and their `origin` remotes
- Produces: `ruby scripts/check-workspace.rb [control-plane-root] [registry-path]`, with exit status `0` only when the strict registry schema and all repository identities match

- [x] **Step 1: Write failing validator tests**

Create temporary Git repositories and assert success for matching remotes, failure for a missing checkout, and failure for a remote mismatch. Run `ruby tests/check-workspace.rb` and verify it fails because the validator does not exist.

- [x] **Step 2: Add the registry and minimal validator**

Record only confirmed repository identity, kind, responsibility, and tracked authoritative paths. Parse it with Ruby `YAML.safe_load`, validate exact keys, field types, formats, and uniqueness, then check each sibling path, Git worktree, and normalized GitHub `origin` slug without changing state.

- [x] **Step 3: Verify the validator**

Run `ruby tests/check-workspace.rb` and expect all cases to pass. Run `ruby scripts/check-workspace.rb` from `dondone-agents` and expect all registered sibling repositories to pass.

### Task 2: Organization instructions and cross-repository Skill

**Files:**
- Create: `AGENTS.md`
- Create: `.agents/skills/working-across-dondone-repos/SKILL.md`
- Create: `.agents/skills/working-across-dondone-repos/agents/openai.yaml`

**Interfaces:**
- Consumes: `registry/repos.yaml`, the validator, target-local `AGENTS.md`, and target-owned repository documentation
- Produces: a repeatable workflow for architecture reviews, coordinated implementation, validation, and repository-local commits

- [x] **Step 1: Capture the no-Skill baseline**

Give a fresh Agent the pre-feature repository and require it to use organization-defined artifacts to list canonical repositories, run workspace identity validation, and name the cross-repository Skill. Record the unavailable artifacts and commands as the failing baseline. Use a separate read-only Auth/API/Console scenario to assess workflow reasoning without claiming that it exercises actual edits or commits.

- [x] **Step 2: Initialize and write the minimal Skill**

Use the system Skill initializer, then write only the workflow and constraints needed to close observed baseline gaps. Keep repository details in the registry rather than duplicating them in `SKILL.md`.

- [x] **Step 3: Validate and forward-test the Skill**

Run the system Skill validator. Repeat the deterministic discovery scenario and confirm the Agent reads the registry, runs the validator, and identifies the Skill. Run the read-only coordinated scenario and confirm the proposed workflow covers local instructions, worktree protection, validation, independent commits, and production authorization boundaries.

### Task 3: Contributor entry point

**Files:**
- Modify: `README.md`

**Interfaces:**
- Consumes: the root instructions, registry, validator, and cross-repository Skill
- Produces: a concise human entry point explaining scope, setup, sources of truth, and extension principles

- [x] **Step 1: Document the repository**

Explain its role, sibling checkout convention, validator command, content map, source-of-truth rules, and explicit exclusion of production automation from the first release.

- [x] **Step 2: Run final verification**

Run validator tests, validate the Skill, run the validator against the real workspace, confirm canonical `local-time` naming, and inspect the final diff.

- [ ] **Step 3: Commit and push**

Stage only files created for this foundation, commit with a Conventional Commit subject, and push `main` to `origin`.
