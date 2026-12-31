---
name: pending-review
description: Put a finished review draft on a pull request in a DDEV repository as a pending review, which only the user sees until they submit it on GitHub. Use when the user says "post it as pending", "add the pending review" or "put these comments on the PR". Not for writing the review, which /ddev:review does, or for other repositories.
---

# Post a pending review

1. Check that the PR's head is still the commit that was reviewed. If not, check
   the points against the new head first, and tell the user what changed.

2. Write `review.json`. `gh pr review` submits right away, and GitHub's MCP tool
   loses the body, so use neither.

   ```json
   {
     "commit_id": "<head sha>",
     "body": "<the draft>",
     "comments": [{"path": "cmd/ddev/cmd/start.go", "line": 123, "side": "RIGHT", "body": "..."}]
   }
   ```

   Each `line` has to be part of the PR's diff.

3. Post it without `event`, which would submit it. The answer has to say
   `PENDING` and show the whole body:

   ```bash
   jq 'del(.event)' review.json | gh api repos/<owner>/<repo>/pulls/N/reviews --input - --jq '.state, .body'
   ```

4. Give the user the link to submit it: `https://github.com/<owner>/<repo>/pull/N/files`.
   Name the reviews that block a merge first, and say that nobody else sees them
   yet, so the PR can be merged without the fix.

GitHub allows one pending review per person on a PR. If the user already has
one, never delete it, because it holds their own words. Add to it through
GraphQL, and tell the user: `addPullRequestReviewThread` adds a comment, and
`updatePullRequestReview` replaces the body, so send their text with yours after
it.
