---
name: commit
description: Commit in a DDEV repository (a git remote under github.com/ddev, a fork of one, or a DDEV add-on), with its checks run and a message that becomes the PR description. Use when the user says "commit", "make a branch and commit", "amend", "squash into one commit" or "reword the commit message". Not for other repositories.
---

# Commit in a DDEV repository

The repository's `AGENTS.md` has the rules for branches, checks, titles and
attribution. Without one, use the
[organization's](https://raw.githubusercontent.com/ddev/.github/main/AGENTS.md).
For the PR itself use the `pr` skill, and for an issue the `issue` skill. The
rules leave this out:

- Bring the branch up to date with its base first, so that the checks run once.
  Fetch only the base, `git fetch <remote> <base>`: after a plain fetch,
  `--force-with-lease` overwrites what others pushed to the branch.
- Before the first push, amend, so the branch keeps one commit per change. After
  someone reviewed it, or on someone else's branch, add a commit on top, so they
  see what changed.
- Write the message to a file, check it with `<skill dir>/check-message.sh <file>`,
  and commit with `-F <file>`.
- Don't push. Tell the user what you committed and what you didn't test.

## The title

It becomes a line in DDEV's changelog. Name the change as users see it, in about
60 characters, not counting `, fixes #N`.

## The body

The first commit's body becomes the PR's description, in the sections of
`.github/PULL_REQUEST_TEMPLATE.md` or the
[organization's template](https://raw.githubusercontent.com/ddev/.github/main/PULL_REQUEST_TEMPLATE.md).
A later commit on an open PR needs only a title, because DDEV squashes.

Write for someone who knows neither the code nor this session, and only what
they need to judge the change and test it, which rarely takes 300 words:

- Compare with `main`, not with what you tried along the way.
- Show different behavior in a table with real values:

  | Case | Before | After |
  | --- | --- | --- |
  | `ddev start` with nothing to change | `.env` is rewritten | `.env` is not touched |

- **Manual Testing Instructions** are commands a reviewer can paste, with the
  output that proves the change. They start with how to get it:

  ```bash
  ddev utility download-ddev --pr N
  export PATH="$HOME/tmp/ddev-download-ddev/pr-N:$PATH"
  ```

  For an add-on, that is `ddev add-on get <owner>/<repo> --pr N`. For docs, link
  the changed page under `https://ddev--N.org.readthedocs.build/en/N/`. Before
  the PR exists, N is the next number:
  `gh api 'repos/<owner>/<repo>/issues?state=all&per_page=1' --jq '.[0].number + 1'`.
- **Automated Testing Overview** names the tests you added. CI shows what
  passed, so mention a run only if CI can't repeat it, and say who ran it.
- Leave out the user's own project names, hosts and paths.
