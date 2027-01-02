# Contribution process

1. Fork the repository, or create a branch if you have write access. Commit your change
   as the [conventions](conventions.md) describe.
2. Test the commit on your machine with `make ci JOBS="style smoketest"`. The
   [CI guide](ci.md#run-the-ci-on-your-machine) describes how to run the other jobs.
3. Open the pull request against `main` as a draft. No tests run on a draft, so this is
   the place to ask for early feedback. Only the pull requests of a [stack](#stacks)
   have another base.
4. Go through the [checklist](#checklist), and mark the pull request ready for review.
   The required jobs run, and labels are added that select the slow jobs your change
   needs.
5. A reviewer reads the code and checks the labels. If you push new code after the
   approval, the new code needs a new approval.
6. Add the approved pull request to the merge queue, or ask a maintainer to do it. The
   queue runs the required jobs and the selected gates on the result of merging your
   change into `main`, and merges the change if they pass.

If the repository has no merge queue, step 6 is different. See
[Without a merge queue](ci.md#without-a-merge-queue).

```mermaid
flowchart TD
    draft["Draft pull request<br>no tests run"] --> ready["Ready for review<br>gate labels are added"]
    ready --> smoketest["Required jobs run<br>on every push"]
    smoketest -. "/gates:now" .-> now["Selected gates run<br>on the pull request"]
    now -.-> review
    smoketest --> review{"Reviewer approves<br>this exact code?"}
    review -- "no, or new code is pushed" --> smoketest
    review -- yes --> queue["Merge queue<br>required jobs and selected gates run<br>on the merge result"]
    queue --> first{"Passed?"}
    first -- yes --> main(["Merged into main"])
    first -- no --> again["Failed jobs run<br>a second time"]
    again --> second{"Passed?"}
    second -- yes --> main
    second -- no --> out["Removed from the queue<br>not merged"]
    out --> smoketest
```

## Checklist

* The description of the pull request says what the change is for.
* The description says what CI does not test, and what you tested by hand instead.
* Each commit is one complete step, and its message follows the
  [conventions](conventions.md).
* The change has a test that fails without the change.
* The branch is based on the current `main`, or in a stack on the pull request below it.
* You have read the whole diff yourself.

## For reviewers

Review the labels together with the code. The labels decide what is tested before the
merge, and they are selected from the names of the changed files only. Add a label if
the change affects more than its files suggest. Remove a label if the change cannot
affect what the gate tests, such as a changed comment.

## Stacks

A stack is a series of pull requests that build on each other. Use one if a change is too
large to review at once and has parts that can be reviewed one by one. Changes that do
not depend on each other do not need a stack. Open a separate pull request for each.

The first pull request has `main` as its base. Each of the others has the branch of the
pull request below it as its base, so it shows only its own commits. All branches of a
stack must be in the repository itself, because GitHub does not support stacks from a
fork. You therefore need write access.

GitHub has [stacked pull requests](https://docs.github.com/en/pull-requests/get-started/about-stacked-prs)
built in, and the extension `gh stack` creates and updates them:

```
gh extension install github/gh-stack
gh stack init <login>/<topic>-1
# commit the first part
gh stack add <login>/<topic>-2
# commit the second part
gh stack submit --auto
```

`gh stack submit --auto` pushes the branches and opens the pull requests as drafts, with
generated titles. Edit the titles and descriptions on GitHub. To change a part that is
not the last one:

1. Check out its branch with `gh stack checkout <branch>`, and amend the commit that
   introduced the mistake.
2. Run `gh stack rebase --upstack`, which moves the later parts on top of the new commit.
3. Run `gh stack push`.

Mark the pull requests ready for review, and select the gates of each one. To merge the
whole stack, add its last pull request to the merge queue, and the others are added with
it. To merge a part of the stack, add the last pull request of that part.

The queue tests each pull request with its own gates, and together with the pull requests
below it. If a gate fails, the pull requests below the failed one are merged. The failed
one and those above it are removed from the queue.

After a merge, GitHub rebases the remaining pull requests, which keep their labels, and
runs the required jobs again. Run `gh stack sync --prune` before you continue to work on
the stack. It updates your local branches, but it can also push them, and the required
jobs then run once more.

The ruleset on `main` must have a merge queue with group size 1, as
[gha-gates describes](https://github.com/refenv/gha-gates#4-change-the-settings-of-the-repository).
In a larger group, gha-gates reads the labels of only one pull request, so gates of the
others could be skipped.

## Branches

Push your branches to the repository itself if you have write access, and to a fork if
you do not.

| Branch | Contains | Can be rewritten |
| --- | --- | --- |
| `main` | All merged changes | No |
| `<login>/<topic>` | One pull request | Yes, by its author |
| `<login>/<topic>-<n>` | Part `<n>` of a stack | Yes, by its author |

Base your work on `main`, or on your own branches. When you rewrite a branch that is
already on GitHub, push it with `git push --force-with-lease`. Git then rejects the push
if somebody else has changed the branch since you last fetched it. Delete the branch
after the merge.


All changes go to `main` through a pull request. The history of `main` is linear, and
nobody pushes to `main` directly. Each release is a tag on `main`, such as `v1.2.3`.
