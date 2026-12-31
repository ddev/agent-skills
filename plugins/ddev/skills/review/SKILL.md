---
name: review
description: Review a pull request, local branch or commit in a DDEV repository (a git remote under github.com/ddev, a fork of one, or a DDEV add-on), find its problems, and draft a review the user can post. Use when the user says "let's review [PR]", "review again", "review the current branch / last commit", or asks what to write as a review comment. Not for other repositories.
---

# Review a DDEV change

The goal is that one round is enough: the author learns everything they have to
change, and the user can merge after that. The review was good if nobody finds
another real problem in this diff later, and nothing in it turns out wrong.

How you get there is up to you. Run something only if its result could change
the verdict, and only once, unless it's a race.

Send the user a message in the same turn as the first download, build, VM or
run: what you will run, why, and how many minutes it takes. They wait for the
result and can't see what you are doing. Go on without waiting for an answer,
unless it needs more than about 20 minutes. If it takes much longer than you
said, stop and report what is still open. Time spent waiting for another
session's run doesn't count.

What you can't see from the code:

- CI runs the tests on Docker, rootless Docker, Podman, WSL2, Colima, Lima and
  OrbStack, so don't repeat them. Check in `gh pr checks N` that they ran on the
  last commit: with `[skip ci]` or `[only ...]` in its subject, jobs are missing,
  or pass in seconds without testing.
- An add-on's CI runs only the latest DDEV release and `HEAD`. Check that the
  oldest version its `ddev_version_constraint` allows has everything the add-on
  uses, also what DDEV's docs recommend today.
- CI never shows what a user sees, such as the messages and the result of the
  PR's manual testing steps.
- Reviewers here mostly find a value, setting or state that the PR doesn't
  mention (such as exited containers), a docs page or comment that is now wrong,
  a second place that needs the same change, or a test that passes without the
  fix.
- What the change claims is in the PR's title and description, and a claim there
  that isn't true is a problem too. Ignore the commit messages, because DDEV
  squashes and drops them.
- `gh pr view` and `gh issue view` print only the comments with `--comments`,
  and only the text without it. Comments on lines are in neither:
  `gh api --paginate repos/<owner>/<repo>/pulls/N/comments --jq '.[] | "\(.path):\(.line) \(.user.login): \(.body)"'`
- `main` can change the same code after the PR branched, and still merge
  without a conflict.
- DDEV keeps every flag, command and option it adds, so a simpler way or no
  change at all is worth suggesting.
- When the user reviewed the PR before, `gh pr view N --json reviews` has the
  commit they saw. Check their points and what changed since, and leave out new
  minor points on code they already reviewed.
- If this session wrote the change, let a fresh agent look for problems, and
  check what it reports against the code yourself. Once is enough.

Work in a git worktree under `~/tmp`, not in the user's checkout, and remove it
at the end. Run DDEV through the `try` skill (`<skill dir>/../try/SKILL.md`),
which keeps the user's DDEV config out of it.

## The verdict

1. "Ready to merge", "Not yet" or "Can't tell yet", and why, in one line.
2. Each problem, worst first: what goes wrong, who meets it, `file:line`, how
   you know, and what to change. Say which ones block the merge.
3. What you ran and what it showed, and what nobody checked.
4. The draft.

Report only problems that this change causes, or says it fixes and doesn't, and
that a real user or maintainer can meet. Finding none is a good result.

## The draft

The user posts it under their own name, and it should have soul: a person looked
at this change and has something of their own to say about it, so people enjoy
reading it. Filler and praise don't do that, and neither does a sentence that
fits any PR.

> This can go in after one small change in your rebase, no new review needed. Adding a test doesn't move the others to another shard anymore.
>
> #9476 already fixed `TestDeleteCmdRunsDeleteHooks` on `main` by adding a `ddev start`. Git merges both fixes without a conflict, so the test keeps a start that it doesn't need. Drop that start and its comment.
>
> 🤖 Reviewed with assistance from [Claude Code](https://claude.ai/code)

- The verdict first, worded differently each time, not always "Approving". Then
  what is true only of this PR: "Good to merge. Moving a project keeps the
  database now." If nothing needs to change, stop there.
- Per point, only what goes wrong and what to change, on its line in the diff if
  it has one. A blocker also gets the commands that show it.
- State what you confirmed, without "maybe", and leave out the rest. A fix you
  suggest is a claim too, so try it or call it untested.
- With comments on lines, the body points to them: "See the inline comment."
- No praise, no summary of the PR, and nothing about CI or who tested what.
- Start an optional point with "Optional:", and keep only those worth another
  push, because authors fix them all.
- End with that last line, naming the agent you are.

Post it only when the user asks, with the `pending-review` skill
(`<skill dir>/../pending-review/SKILL.md`).
