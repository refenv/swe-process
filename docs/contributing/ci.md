# CI guide

Each job is a [cijoe](https://github.com/refenv/cijoe) task in `cijoe/tasks/`. GitHub and
your machine run the same task, on the same source archive. Jobs that need a virtual
machine also run in the same container, from
[systems-devenv](https://github.com/refenv/systems-devenv), which emulates the hardware.

```mermaid
flowchart LR
    local["Your machine<br>make ci-verify-nvme"] --> run["make run-verify-nvme<br>in the systems-devenv container"]
    github["GitHub<br>gate:verify-nvme"] --> run
    run --> task["cijoe task<br>cijoe/tasks/verify-nvme.yaml"]
    task --> guest["Virtual machine<br>with emulated NVMe drives"]
```

## The jobs

The required jobs run on every push to a pull request that is not a draft, and must
always pass. The gates are slow, so they run only when a label selects them.

The projects use the same names, so that you know what a job does before you open the
repository. A project leaves out the gates that it does not need, and can add others as
`verify-<something>`.

| Job | Type | Question it answers |
| --- | --- | --- |
| `src-archive` | Required | What are we testing? |
| `package-python` | Required | Does the Python package build? |
| `package-rust` | Required | Does the Rust package build? |
| `style` | Required | Does the code follow our rules? |
| `smoketest` | Required | Is something obviously broken? |
| `docs` | Gate | Does the documentation build? |
| `builds` | Gate | Does it build and install on the platforms we support? |
| `verify` | Gate | Does everything work that needs no special hardware? |
| `verify-nvme` | Gate | Does it work with NVMe drives? |
| `verify-gpu` | Gate | Does it work with a GPU? |
| `verify-rdma` | Gate | Does it work with an RDMA NIC? |

`src-archive` runs first. It packs the files of the commit into one archive, and all
other jobs use that archive and not a git checkout. If a file is missing in the archive,
a test fails before the release and not after it.

CI builds the packages and the documentation to test them, and never publishes them.
Only a [release](release.md) does.

## Run the CI on your machine

Commit your change first. `make ci` tests a commit and not your uncommitted files.

```
make ci                           # everything
make ci JOBS="style smoketest"    # some of the jobs
make ci-verify-nvme               # one job
make ci REF=1a2b3c4               # another commit
```

The results are in `ci-runs/<commit>/`. If `style` fails because of the formatting, run
`make format`.

You need cijoe, pipx, and Docker or Podman, and the compilers of the project. The jobs
that start a virtual machine also need `/dev/kvm` and about 40 GB of disk space. You do
not need the hardware, because it is emulated. The first run downloads the images.

## Select the gates of a pull request

When you mark a pull request ready for review, the workflow `gates` adds a label such as
`gate:verify-nvme` for each gate that your changed files need. The file
`.github/gates.yml` on `main` lists the files of each gate.

* Add or remove a label to select other gates. This does not start any tests.
* Comment `/gates:now` to run the selected gates on the pull request immediately. This is
  useful when you want the result before the review.
* If your pull request adds a new gate to `.github/gates.yml`, add its label by hand.

The selected gates run in the merge queue. A comment on the pull request shows the
result of each job, and which gates still have to run.

## A job failed

Open the run from the comment on the pull request. Then run the same job on your machine:

```
git fetch origin pull/12/head
make ci-verify-nvme REF=FETCH_HEAD
```

GitHub tests your branch merged into `main`. If the job passes on your machine and fails
on GitHub, rebase your branch on `main` and try again. The cijoe report of the job is an
artifact of the run on GitHub, and is in `ci-runs/<commit>/` on your machine.

If a job fails in the merge queue, the failed jobs run a second time automatically. A
slow network or a full disk therefore does not remove your pull request from the queue.
If a job fails twice, the pull request leaves the queue. Correct the problem and add it
again.

If a job on a pull request failed for a reason outside your change, select "Re-run failed
jobs" on the run in the Actions tab.

## Follow the merge queue

The page `https://github.com/<owner>/<repository>/queue/main` shows the queue. The runs of
the queue are in the Actions tab, with the filter `event:merge_group`. The comment on the
pull request is updated when the run finishes.

A gate that already passed on exactly the same files is not run again in the queue.

## Without a merge queue

GitHub has no merge queue for a public repository that a personal account owns. In such a
repository, the gates run on the pull request:

1. `ci-result` fails until the selected gates have passed. The comment on the pull request
   then says "waiting for the selected gates".
2. When the pull request is approved, comment `/gates:now`. If the gates pass, merge the
   pull request.
3. If GitHub says that the branch is out of date, select "Update branch" and comment
   `/gates:now` again. The gates have to pass on the code that `main` gets.

If you add or remove a gate label, `ci-result` is evaluated again. A failed job does not
run a second time automatically. Select "Re-run failed jobs" on the run in the Actions
tab.

## What does the work

| Repository | Used for |
| --- | --- |
| [cijoe](https://github.com/refenv/cijoe) | Runs the commands of a job, and writes the report |
| [systems-devenv](https://github.com/refenv/systems-devenv) | The container, the virtual machine and the emulated hardware |
| [gha-gates](https://github.com/refenv/gha-gates) | The labels, `/gates:now`, the comment, and the second attempt in the merge queue |
| [gha-trim-runner](https://github.com/refenv/gha-trim-runner) | Frees disk space on the machines of GitHub |
| [gha-project-auto-release](https://github.com/refenv/gha-project-auto-release) | Checks a version bump, and creates the release |
