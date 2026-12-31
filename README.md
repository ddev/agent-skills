# DDEV agent skills

Skills for DDEV maintainers working with coding agents.

## Skills

| Skill | What it does |
|---|---|
| [`/ddev:ci-failure`](plugins/ddev/skills/ci-failure/SKILL.md) | Finds out why a GitHub Actions or Buildkite job failed, whether it will fail again, and how often a test fails, and fixes the cause when you ask. Give it the run URL, or ask "is it intermittent?". Needs a signed-in [gh](https://cli.github.com/), and [bk](https://github.com/buildkite/cli) to search all of Buildkite. |
| [`/ddev:commit`](plugins/ddev/skills/commit/SKILL.md) | Runs the checks and commits locally, with a message that becomes the PR description. Say "commit" or "make a branch and commit". |
| [`/ddev:issue`](plugins/ddev/skills/issue/SKILL.md) | Drafts a bug report or feature request, and creates it when you say so. Say "draft an issue". |
| [`/ddev:pending-review`](plugins/ddev/skills/pending-review/SKILL.md) | Puts a finished review draft on a PR as a pending review, which only you see until you submit it. Say "post it as pending". Needs a signed-in [gh](https://cli.github.com/). |
| [`/ddev:pr`](plugins/ddev/skills/pr/SKILL.md) | Pushes the branch, opens the PR, and keeps its title and description true. Say "open a PR" or "update the PR description". |
| [`/ddev:review`](plugins/ddev/skills/review/SKILL.md) | Finds the problems in a PR, branch or commit, says what it will run and for how long, and drafts a review you can post. Say "let's review 1234". |
| [`/ddev:try`](plugins/ddev/skills/try/SKILL.md) | Runs the same steps with one or more DDEV builds, such as a PR and `main`, apart from your own DDEV config, and deletes the test projects afterwards. Say "try PR 1234" or "does it happen on main too?". Needs Docker, on Linux or macOS. On Windows, use WSL2. |

## Install in Claude Code

```bash
claude plugin install ddev --marketplace ddev/agent-skills
```

In Claude Code cloud and self-hosted sessions, `gh` passes on only `gh api` REST
requests, so the agent uses those instead of the other `gh` commands.

A plugin installed on your own machine isn't in those sessions. They get the
plugins and skills of your claude.ai account and organization instead, so add
this plugin there to use it in a cloud or self-hosted session.

## Update

Auto-update is off for this marketplace by default. To turn it on, run
`/plugin` in a session, open the **Marketplaces** tab, select
`ddev-agent-skills`, and select **Enable auto-update**. To update once
instead:

```bash
claude plugin update ddev@ddev-agent-skills
```

## Use with other agents

Each skill is a folder with a `SKILL.md`, the [Agent Skills](https://agentskills.io) format.
For Codex or another agent that reads it, symlink each folder in
`plugins/ddev/skills` from a clone of this repository into that agent's
skills directory, so `git pull` updates them. Link all of them, because the
skills run each other's scripts. Copying the folders works too, but then you
update them by hand.

## Add a skill

Create `plugins/ddev/skills/<name>/SKILL.md`. It becomes `/ddev:<name>`.
Add a row for it to the table under [Skills](#skills), the one list of skills.
[AGENTS.md](AGENTS.md) has the conventions and the checks to run before you push.
