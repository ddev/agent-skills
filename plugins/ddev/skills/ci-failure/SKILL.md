---
name: ci-failure
description: Find out why a CI job failed in a DDEV repository (a run under github.com/ddev or buildkite.com/ddev, or a DDEV add-on), whether it will fail again, and fix the cause. Use when the user gives a failing run or a log, or says "this test fails", "is it intermittent?", "how often does this test fail?", "works locally but fails in CI", or "fix the failing test in [PR]". Not for other repositories.
---

# Diagnose a DDEV CI failure

Answer two questions with evidence from the logs: why did it fail, and will it
fail again? The same error on `main` or on an unrelated branch is enough to show
that this change didn't cause it. Fix the cause if the user asked for a fix, and
otherwise say what you would change.

## GitHub Actions

```bash
gh run view R -R ddev/ddev --log-failed               # --job J for one job
gh run view R -R ddev/ddev --attempt 1 --log-failed   # what failed before a rerun
gh run list -R ddev/ddev --workflow "<name>" --json conclusion,attempt,headBranch,createdAt,url
```

A success with `attempt` above 1 failed first.

## Buildkite

DDEV's builds are public, so these need no sign-in:

```bash
b=https://buildkite.com/ddev/<pipeline>/builds/N
curl -fsS $b.json         # state, branch, commit
curl -fsS $b/data/jobs    # jobs: passed, and retried_in_job_uuid if a retry hid the failure
curl -fsSL https://buildkite.com/organizations/ddev/pipelines/<pipeline>/builds/N/jobs/<job id>/download.txt
```

The logs say `+++ FAIL` where Go says `--- FAIL`. For a pipeline's history on
`main`, read the `buildkite/<pipeline>` status of each commit:
`gh api repos/ddev/ddev/commits/<sha>/status`.

## How often a test fails

Only when the user asks for it: search every GitHub workflow and every
Buildkite pipeline for the time they name, or else the last 7 days, also
attempts that a rerun hid. GitHub's list stops at 1000 runs, which is a few days
of ddev/ddev, so ask for one day at a time:
`gh run list -R ddev/ddev --created YYYY-MM-DD --limit 1000`. Buildkite's needs
a signed-in `bk`. Go on until a page is empty. A retried job appears only as its
replacement's `retry_source`:

```bash
bk api --org ddev "/builds?created_from=YYYY-MM-DDT00:00:00Z&per_page=100&page=1" |
  jq -r '.[] as $b | $b.jobs[]? | (select(.state == "failed") | .id), (.retry_source.job_id // empty) | "\($b.pipeline.slug) \($b.number) \(.)"'
```

Group the failures by error, not by test name, and name the Docker provider of
each. If a log can't be downloaded, say so: its page on GitHub often still
shows it.

## The fix

- Reproduce it with the `try` skill (`<skill dir>/../try/SKILL.md`), on the
  provider that failed if this machine has it. Give a race about 10 minutes. If
  it doesn't show up here, that proves nothing.
- For an intermittent failure, find what the test waits for. A longer timeout is
  a fix only if you can show that the step is slow, not stuck.
- If the log hides the cause, make the failure print it.
- If upstream will fix it, say what to wait for. A workaround is the user's
  decision.

Report the cause, the evidence, the fix, and what only CI can confirm.
