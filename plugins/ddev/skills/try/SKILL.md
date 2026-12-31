---
name: try
description: Run a DDEV build from a PR, main, a release or a checkout on this machine, apart from the user's own DDEV, and compare builds with the same steps. Use when the user says "try PR 1234", "test this build", "reproduce this issue" or "does it happen on main too?" about DDEV or a DDEV add-on, or when a review or a failing CI job needs something run locally. Not for other software.
---

# Try a DDEV build

The result is the answer to one question, such as "does `main` do this too?",
shown by the same steps on each build. One run per build is enough, unless it's
a race.

Start with a message to the user, in the same turn as your first command: what
you will run, why, and how many minutes it takes. They wait for the result and
can't see what you are doing. "I'll run `ddev start` with a stopped project on
`main` and on the PR, to see which message it prints. About 5 minutes."

1. Get the build, and the one to compare it with, if the old behavior matters:

   ```bash
   ddev utility download-ddev --pr N --output ~/tmp/try-N/pr
   ddev utility download-ddev --head --output ~/tmp/try-N/main   # or --stable, or --tag v1.25.6
   make -C <checkout>                                            # writes .gotmp/bin/<os>_<arch>
   ```

   `ddev --version` ends in the commit. A download can be older than the PR's
   last push, and then `make` is the way.

2. Write the steps as one script. It starts in an empty directory whose name
   becomes the project's name, so don't pass `--project-name`. Name any other
   project `try-<something>`.

3. Run the same script with each build:

   ```bash
   <skill dir>/try.sh ~/tmp/try-N/main steps.sh
   <skill dir>/try.sh ~/tmp/try-N/pr steps.sh
   ```

   `try.sh` keeps `~/.ddev` out of it and deletes the projects at the end. If
   the user wants to use the build themselves, give them
   `export PATH="$HOME/tmp/try-N/pr:$PATH"` instead.

   Runs from all sessions take turns, because each build brings its own
   `ddev-router`. The user often has several reviews going, so start it in the
   background and go on reading while it waits. A `timeout` around `try.sh`
   counts the waiting too, so put it around the slow command in the script.

4. Delete `~/tmp/try-N`.

Good to know:

- `ddev-router` and `ddev-ssh-agent` are shared, and a run can replace them. The
  user's running projects then drop out for a moment, and keys from
  `ddev auth ssh` are gone.
- `ddev poweroff` stops every project on this Docker, also the user's. So do
  some Go tests in `cmd/` and `pkg/ddevapp`. If `ddev list -A` shows running
  projects, ask before you run those. Run them through `try.sh` too, so that
  they wait their turn.
- For another Docker provider, set `DOCKER_CONTEXT` and unset `DOCKER_HOST`. For
  another system or a clean one, use the user's VM skill, if there is one.
- A run that was killed hard leaves its project. Delete it with
  `DDEV_XDG_CONFIG_HOME=~/tmp/try-XXXXXX ddev delete -Oy <project>`, then the
  directory.
- When the code comes from someone outside the DDEV team, first read what it
  changes in the Makefile, scripts, Dockerfiles and tests, because this runs
  it on the user's machine.
