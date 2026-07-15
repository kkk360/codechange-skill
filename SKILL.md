---
name: codechange
description: Evidence-based Git change review and delivery verification. Use when reviewing staged, unstaged, or uncommitted changes; confirming that a fix, merge, or release is complete; comparing a branch with a base; assessing readiness for commit/MR/release; or when the user says not to guess or not to modify. Separate the Git index, worktree, untracked files, branch baseline, and runtime evidence before drawing conclusions.
---

# Change Evidence Gate

Produce a defensible delivery verdict, not merely a diff summary. State the selected evidence scope and distinguish verified facts from unverified claims.

## Choose the operating mode

Classify the request before running commands:

- **Review / audit / diagnose:** remain read-only. Do not stage, edit, commit, push, open an MR, or deploy.
- **Implement:** inspect first, then make only the requested change. Preserve unrelated user changes.
- **Publish / merge / release:** validate before each external write, then verify the resulting remote or artifact state.

Treat these user phrases as scope constraints:

- `暂存区` / staged: the Git index is the source of truth.
- `未提交的更改`: inspect staged, unstaged, and untracked files separately.
- `当前分支和 main`: compare the branch diff separately from local staged/worktree edits.
- `不要修改` / `只做审计`: remain read-only even if a repair is obvious.

## Capture the correct evidence plane

Start with the relevant Git surface. Use `scripts/git-state-snapshot.sh` for a read-only overview; pass `--base <ref>` only when the user named or approved the comparison baseline.

| Request scope | Required evidence |
| --- | --- |
| Staged changes | `git diff --cached`, `git diff --cached --check`, and `git show :<path>` for critical files |
| Uncommitted changes | Staged diff, unstaged diff, and untracked-file list, each reported separately |
| Branch comparison | Confirm the base ref, then inspect `<base>...HEAD`; do not mix it with local edits |
| Fix is complete | Relevant diff plus a focused compile/test/runtime check matching the reported failure |
| Ready to publish | Package/build inputs, generated artifact contents, version/collision checks, and post-publish resolution |

Never infer that a worktree fix is staged, a local branch is pushed, a pushed branch has an MR, or a local build reached users.

## Trace the business path

Do not stop at the changed line. Follow the smallest path that proves the contract:

1. Identify the concrete input: URL, action, API response, stored value, or branch state.
2. Trace callers and state transitions through the changed code.
3. Confirm the authority for each rule: user requirement, current API schema, existing sibling implementation, or runtime result.
4. Search for equivalent call sites only when the bug pattern is shared; do not widen scope merely because a nearby cleanup is possible.
5. Prefer a direct counterexample or focused test over a broad theoretical claim.

For runtime symptoms, report an exact input and the observed result: request URL/action, status or response, and user-visible behavior. If live data cannot exercise the failure, say so and use a minimal reproduction or focused test instead.

## Validate proportionately

Run the narrowest meaningful validation first:

- Always run the applicable `git diff --check`.
- Use the repository-pinned runtime and its focused build, typecheck, lint, or test command when available.
- Use real HTTP/browser/API probes for redirects, SSR, API contracts, and user-visible loading states.
- For packages, verify registry state before publishing and resolve the exact version/artifact after publishing.

Separate a product defect from an environment/toolchain failure. Do not call a change broken merely because an unrelated repository-wide test suite is already noisy; record that limitation clearly.

## Deliver the verdict

Use this shape in the final report:

1. **Verdict:** complete, incomplete, risky, or unable to prove.
2. **Scope examined:** exact Git plane, paths, base ref, and runtime/artifact target.
3. **Verified evidence:** observations that directly support the verdict.
4. **Gaps or risks:** unverified claims, unrelated failures, or required next checks.
5. **Next action:** one concrete action, only if it is needed.

Use explicit labels such as `Verified`, `Not verified`, and `Blocked`. Do not turn “not observed” into “does not exist.”

## Preserve user control

- Re-read live Git state immediately before reporting completion; the user may have edited files during the work.
- Keep staged and unstaged changes isolated. Do not use whole-file staging when it would capture unrelated work.
- Before a commit, push, MR, release, email, or deployment, state what will change externally and obtain the required user authorization.
- When a user corrects a business rule or backend contract, re-baseline the findings and validation against that rule immediately.
