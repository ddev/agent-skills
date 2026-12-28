# GitHub when `gh` is limited

Read this when `gh` says it isn't signed in (it suggests `gh auth login` and
exits with status 4), or when it answers `GitHub GraphQL is not available`.

## `gh` isn't signed in

In a Claude Code self-hosted runner session, `gh` in Bash is the machine's
own CLI, with the machine's sign-in. The runner also has a REST-only `gh`,
but it isn't on the Bash `PATH`. So there, either:

- the workspace's owner signed `gh` in. Use it as usual, GraphQL included,
  unless the session's instructions limit it.
- nobody did. Every command fails, `gh api` included, and `pr-context.sh`,
  `mentions.sh` and `failed-job.sh` stop and point here. Use the GitHub MCP
  tools (`mcp__github__*`) in the table below. git itself keeps working,
  through the session's own proxy.

Don't run `gh auth login` or `gh auth switch`, or set `GH_TOKEN` or
`GITHUB_TOKEN`, on a runner: other sessions share that sign-in, so it is the
user's choice.

When a step needs `gh`, because the MCP tools have no equivalent or can't
reach the repository, tell the user what is missing and how to sign in if
they want to. Ask once, and continue with what works. Give them:

- the machine, from `hostname`, and the account, from `whoami`. They run the
  command in their own terminal there.
- that every session on that machine can then act as their GitHub account.
- where to create a classic token with the scopes that `gh` asks for:
  <https://github.com/settings/tokens/new?scopes=repo,read:org,gist>
- the command. It waits for the token: paste it, then press Enter and Ctrl-D.

  ```bash
  gh auth login --hostname github.com --with-token
  ```

They should never paste the token into the chat. Once they say it's done,
check with `gh api user --jq .login`.

The MCP tools reach only the repositories attached to the session. When one
is missing, ask the user to attach it, and otherwise work from git and from
what the user pastes.

| Step | GitHub MCP tool |
| --- | --- |
| `pr-context.sh N` | `pull_request_read` with `method` `get`, `get_commits`, `get_files`, `get_check_runs`, `get_status`, `get_comments`, `get_reviews` and `get_review_comments` (threads with resolution); closing issues from `issue_read` `get` and `get_comments` |
| `test-history.sh` | no equivalent for GitHub; its Buildkite half needs only `bk` |
| `mentions.sh N` | no equivalent; `issue_read` `get` lists up to 5 PRs that close it, in `closed_by_pull_requests` |
| `failed-job.sh` on a GitHub Actions URL | `actions_get` `get_workflow_run`, `actions_list` `list_workflow_jobs` with the run ID, `get_job_logs` with `job_id`, `return_content` and `tail_lines`, and `actions_list` `list_workflow_runs` with the workflow ID for history |
| `gh pr view`, `gh pr diff` | `pull_request_read` `get`, `get_diff` |
| `gh pr create`, `gh pr edit` | `create_pull_request`, `update_pull_request` |
| `gh issue view --comments`, `gh issue create` | `issue_read` `get` and `get_comments`, `issue_write` `create` |
| a pending review | see [Pending reviews](#pending-reviews) and [Other tools](#other-tools) |

`failed-job.sh` on a public Buildkite URL works without `gh`; it skips only
the GitHub history.

## Cloud sessions: REST only

Claude Code's cloud sessions provide a `gh` that passes on only `gh api`
REST requests, so GraphQL, and the `gh` commands built on it, don't work
there. The REST forms below work with a signed-in `gh` too.

`pr-context.sh`, `mentions.sh` and `failed-job.sh` switch to REST on their
own. Through REST, `pr-context.sh` finds closing issues from keywords in the
PR body, and shows thread resolution only where Claude Code's
`ccr/review_threads` route exists.

`{owner}/{repo}` is the repository `gh` picked for the checkout, which can be
a fork. Name the upstream repository instead when the request is about it.

| Instead of | Use |
| --- | --- |
| `gh repo view --json parent --jq .parent.owner.login` | `gh api 'repos/{owner}/{repo}' --jq .parent.owner.login` |
| `gh pr view --json number,title,body` | `gh api 'repos/<owner>/<repo>/pulls?head=<fork owner>:<branch>' --jq '.[] \| {number, title, body}'` |
| `gh pr create --title T --body-file F` | `gh api 'repos/<owner>/<repo>/pulls' -f title=T -F body=@F -f head=<fork owner>:<branch> -f base=<base>`, with `-F draft=true` for a draft |
| `gh pr edit N --title T --body-file F` | `gh api -X PATCH 'repos/<owner>/<repo>/pulls/N' -f title=T -F body=@F` |
| `gh issue view M --comments` | `gh api 'repos/<owner>/<repo>/issues/M' --jq '.title, .body'`, then `gh api 'repos/<owner>/<repo>/issues/M/comments' --jq '.[] \| "--- \(.user.login)\n\(.body)"'` |
| `gh issue create --title T --body-file F` | `gh api 'repos/<owner>/<repo>/issues' -f title=T -F body=@F` |

## Pending reviews

Creating a pending review is already REST: `POST .../pulls/N/reviews` with no
`event`. REST can't add a comment to a pending review that already exists,
which the GraphQL `addPullRequestReviewThread` step does. When
`pr-context.sh` shows a `PENDING` review, tell the user, and offer either:

- They finish or delete it in the GitHub UI, and you post the new one.
- With their OK, replace it. Read its comments, delete it, and post one
  review with its body and comments plus yours:

  ```bash
  gh api 'repos/<owner>/<repo>/pulls/N/reviews/<id>/comments' --jq '.[] | {path, line, side, body}'
  gh api -X DELETE 'repos/<owner>/<repo>/pulls/N/reviews/<id>'
  ```

To change only its body, which the GraphQL `updatePullRequestReview` step
does:

```bash
gh api -X PUT 'repos/<owner>/<repo>/pulls/N/reviews/<id>' -F body=@body.md
```

In the REST output, a review's `id` is the number these routes take.

## Other tools

An agent with GitHub MCP tools can use them for the same steps; their pending
review tools can add comments to an existing pending review.
