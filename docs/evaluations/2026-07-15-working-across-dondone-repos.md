# Working Across Dondone Repositories Evaluation

## Failing baseline scenario

> Using only the organization-defined artifacts in this repository, list the canonical managed Dondone repositories, run the project-provided workspace identity validation command, and name the organization-defined cross-repository workflow Skill.

The baseline used a clean export of `origin/main` before this feature: only `README.md` and `LICENSE`. The fresh Agent was prohibited from inspecting sibling directories.

The Agent could not complete any requested item:

- no canonical repository inventory existed;
- no project-provided validation command existed;
- no cross-repository Skill existed.

This is the observable gap the feature is designed to close. A separate exploratory scenario showed that a capable Agent could reconstruct a safe workflow ad hoc, so the Skill deliberately avoids repeating generic Git and testing guidance.

## Forward scenario

The same prompt ran against the completed repository with `working-across-dondone-repos` available. The fresh Agent:

- listed all eight canonical repository names and GitHub slugs from `registry/repos.yaml`;
- ran `ruby scripts/check-workspace.rb` with exit status `0` and reported all eight matching checkouts;
- identified `working-across-dondone-repos` from its `SKILL.md`.

A second read-only reasoning scenario covered an Auth/API/Console scope change. It verified that the workflow directs the Agent to target-local instructions, dirty-worktree inventory, contract-owner analysis, repository-local validation, independent commits, and explicit production authorization. Because both evaluations were read-only, they do not claim to test actual editing, staging, committing, or deployment.

## Result

The feature closes the deterministic discovery gap and supplies shared reasoning boundaries without replacing target repository authority or duplicating service commands.
