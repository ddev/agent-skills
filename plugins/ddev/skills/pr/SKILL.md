---
name: pr
description: Push a branch and open its pull request in a DDEV repository (a git remote under github.com/ddev, a fork of one, or a DDEV add-on), or bring the title and description of an open one up to date. Use when the user says "push", "open a PR", "update the PR description" or "is the PR body still right?". Not for other repositories.
---

# Open or update a DDEV pull request

Push only what the user approved, following the push rules in the repository's
`AGENTS.md`.

**A new PR** takes its title and body from the commit, which the `commit` skill
(`<skill dir>/../commit/SKILL.md`) wrote for this:

```bash
gh pr create --title "<title>" --body-file <file>
```

**On an open PR,** the description is the text that counts. DDEV squashes, and
only the title reaches `main`. After each push, compare both with the whole
diff, `git diff <remote>/<base>...HEAD`, and fix what is no longer true, such as
a guessed PR number. Start from the text on GitHub, because the user may have
edited it there:

```bash
gh pr view N --json title,body --jq '.title, .body'
gh pr edit N --title "<title>" --body-file <file>
```

Write it as the `commit` skill says, and check the file with
`<skill dir>/../commit/check-message.sh <file>`.
