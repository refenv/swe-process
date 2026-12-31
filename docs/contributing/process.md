# Contribution process

1. Fork the repository, or create a branch if you have write access. Commit your change
   as the [conventions](conventions.md) describe.
2. Test the commit on your machine with `make ci JOBS="style smoketest"`. The
   [CI guide](ci.md#run-the-ci-on-your-machine) describes how to run the other jobs.
3. Open the pull request against `main` as a draft. No tests run on a draft, so this is
   the place to ask for early feedback.
4. Go through the [checklist](#checklist), and mark the pull request ready for review.
   The required jobs run, and labels are added that select the slow jobs your change
   needs.
5. A reviewer reads the code and checks the labels. If you push new code after the
   approval, the new code needs a new approval.
6. Add the approved pull request to the merge queue, or ask a maintainer to do it. The
   queue runs the required jobs and the selected gates on the result of merging your
   change into `main`, and merges the change if they pass.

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
* The branch is based on the current `main`.
* You have read the whole diff yourself.

## For reviewers

Review the labels together with the code. The labels decide what is tested before the
merge, and they are selected from the names of the changed files only. Add a label if
the change affects more than its files suggest. Remove a label if the change cannot
affect what the gate tests, such as a changed comment.

## Branches

All changes go to `main` through a pull request. The history of `main` is linear, and
nobody pushes to `main` directly. Each release is a tag on `main`, such as `v1.2.3`.
