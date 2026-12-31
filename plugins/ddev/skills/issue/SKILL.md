---
name: issue
description: Draft an issue for a DDEV repository (a git remote under github.com/ddev, a fork of one, or a DDEV add-on), such as a bug report or a feature request, and create it when the user asks. Use when the user says "draft an issue", "open an issue for this" or "report this bug" about DDEV. Not for other repositories.
---

# Draft a DDEV issue

It is done when a maintainer who wasn't here can reproduce the bug, or decide on
the feature, without asking back.

- Search open and closed issues first. If there is one, suggest a comment on it.
- Use the field labels of the repository's form in `.github/ISSUE_TEMPLATE/` as
  headings, or the organization's
  [bug report](https://raw.githubusercontent.com/ddev/.github/main/ISSUE_TEMPLATE/bug_report.yml)
  or [feature request](https://raw.githubusercontent.com/ddev/.github/main/ISSUE_TEMPLATE/feature_request.yml).
  Drop the ones with nothing to say.
- For a bug, give the shortest steps that show it, with their real output and
  the DDEV version. The `try` skill (`<skill dir>/../try/SKILL.md`) tells you
  whether `main` has it too.
- For a feature, start with what the user can't do now. Give each alternative
  one line: what it is, and why it lost.
- Leave out the user's own project names, hosts and paths.

Write it to a file, check it with
`<skill dir>/../commit/check-message.sh <file>`, and show it. Create it only
when the user asks: `gh issue create --title "<title>" --body-file <file>`.
