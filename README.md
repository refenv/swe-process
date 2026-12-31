# swe-process

This repository shows how we develop, test, integrate and release software. It
contains a small C library, bindings of the library for Python and Rust, a command-line
tool in Rust, a notebook in Python, and everything around them that a real project needs.
Copy the parts that your project needs.

| Step | What you do | What does the work |
| --- | --- | --- |
| [Develop](#develop) | Change the code | `c/`, and [yace](https://github.com/safl/yace) for the bindings |
| [Test locally](#test-locally) | `make ci` | [cijoe](https://github.com/refenv/cijoe), [systems-devenv](https://github.com/refenv/systems-devenv) |
| [Test in CI](#test-in-ci) | Open a pull request | The same cijoe tasks, [gha-gates](https://github.com/refenv/gha-gates), [gha-trim-runner](https://github.com/refenv/gha-trim-runner) |
| [Integrate](#integrate) | Add the pull request to the merge queue | gha-gates |
| [Release](#release) | Merge a version bump | [gha-project-auto-release](https://github.com/refenv/gha-project-auto-release) |

## Develop

The C library `libswe_process` lists the NVMe controllers, GPUs or RDMA devices of a
Linux machine. The tool `swe-process` prints them:

```
$ swe-process list nvme
nvme0
nvme1
```

This is a small program, but it can only be tested properly on a machine with the
hardware. Most of our projects have that problem.

| Directory | Content |
| --- | --- |
| `c/` | The library, built with Meson |
| `python/` | The Python package with the bindings, and a Jupyter notebook that uses them |
| `rust/` | The Rust crate with the bindings, and the tool `swe-process` that uses them |

yace generates the bindings from `c/include/swe_process.h`. If you change the header, run
`make bindings` and commit the result. The job `style` fails if you forget it.

The Python package and the Rust crate do not contain the C library. Install the library
first: `meson setup build c && sudo meson install -C build`.

## Test locally

Commit your change, and run the CI on your own machine:

```
make ci                           # everything
make ci JOBS="style smoketest"    # some of the jobs
make ci-verify-nvme               # one job
make ci REF=1a2b3c4               # another commit
```

`make ci` tests the commit and not your uncommitted files. The results are in
`ci-runs/<commit>/`.

`src-archive` runs first. It packs the files of the commit into one archive, and all
other jobs use that archive. The next four jobs are required. They run on every push
and must always pass. The other jobs are gates. They are slow, so they run only when
they are selected.

| Job | Question it answers | Here |
| --- | --- | --- |
| `src-archive` | What are we testing? | The source archive |
| `package-python` | Does the Python package build? | The sdist and the wheel, checked for PyPI |
| `package-rust` | Does the Rust package build? | The crate, checked for crates.io |
| `style` | Does the code follow our rules? | Formatting, linters, licenses, and bindings that match the C header |
| `smoketest` | Is something obviously broken? | Unit tests |
| `docs` | Does the documentation build? | The pages in `docs/`, with the output of commands that run in a virtual machine |
| `builds` | Does it build and install on the platforms we support? | Six Linux distributions, with their own Python and Rust packages |
| `verify` | Does everything work that needs no special hardware? | All tests, in a virtual machine |
| `verify-nvme` | Does it work with NVMe drives? | The packages find 11 emulated NVMe controllers |
| `verify-gpu` | Does it work with a GPU? | The packages find an emulated GPU |
| `verify-rdma` | Does it work with an RDMA NIC? | The packages find an emulated NIC |

CI builds the packages on every push, and the documentation when the gate `docs` is
selected. A change that breaks them therefore fails before it is merged. CI never
publishes them. Only a release does, in `publish-release.yml`.

Use these names in your project too. Then everyone knows what a job does before they
open the repository. Leave out the gates that you do not need, and add others as
`verify-<something>`.

The `docs` and `verify` jobs start a virtual machine from systems-devenv, which also emulates the
hardware. You do not need the hardware. You need Docker or Podman, `/dev/kvm` and about
40 GB of disk space. The first run downloads the images. The other jobs need
cijoe, pipx, Docker or Podman, and Rust.

If `style` fails because of the formatting, run `make format`.

### Write documentation

`docs/` has the same parts as the documentation of xNVMe, and notebooks:

| Part | How it is made |
| --- | --- |
| C API | Doxygen reads the header, and Breathe shows the result. `docs/tooling` writes the pages |
| Python and Rust API | Sphinx reads the Python bindings, and shows how the tool uses the Rust bindings |
| Tools | [kmdo](https://github.com/safl/kmdo) runs each `.cmd` file and writes the output to an `.out` file |
| Notebooks | Jupyter runs the notebooks in `python/notebooks/`, and Sphinx shows them with their output |
| Material | Cards with links |

`make docs` builds the pages with the output that is in the repository, and `make
docs-serve` updates them while you write. Both need Doxygen. The job `docs` runs the
commands and the notebooks again in a virtual machine with 11 emulated NVMe drives, so a release always
publishes the output of the released version.

### A job failed on GitHub

Run the same job on the same commit:

```
git fetch origin pull/12/head
make ci-verify-nvme REF=FETCH_HEAD
```

This works because each job is a cijoe task in `cijoe/tasks/`. GitHub and `make ci`
start the same task, on the same source archive, in the same container:

```mermaid
flowchart LR
    local["Your machine<br>make ci-verify-nvme"] --> run["make run-verify-nvme<br>in the systems-devenv container"]
    github["GitHub<br>gate:verify-nvme"] --> run
    run --> task["cijoe task<br>cijoe/tasks/verify-nvme.yaml"]
    task --> guest["Virtual machine<br>with emulated NVMe drives"]
```

GitHub tests your branch merged into main. If the job passes on your machine and fails
on GitHub, rebase your branch on main and try again.

## Test in CI

`src-archive`, the two `package` jobs, `style` and `smoketest` run on every push.
No label can turn them off. You choose the gates:

1. Open the pull request as a draft. No tests run on a draft.
2. Mark it ready for review. Gate labels such as `gate:builds` and
   `gate:verify-nvme` are added for you, based on the files you changed.
3. Add or remove gate labels if you need other tests. This does not start any tests.
4. Comment `/gates:now` if you want to run the selected gates immediately.

`.github/gates.yml` says which files select which gate. gha-gates describes the
details.

## Integrate

All code is reviewed before it reaches main. If you push new code after the approval,
it needs a new approval. When the pull request is approved, add it to the merge queue.
The merge queue runs the required jobs and the selected gates on the result of merging
it into main.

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

## Release

1. Set the new version in `VERSION`, `c/meson.build`, `python/pyproject.toml`,
   `rust/Cargo.toml` and `rust/Cargo.lock`, and describe the changes in `CHANGELOG.md`.
2. Commit this as `ver: bump to v1.2.3`, open a pull request, and add it to the merge
   queue when it is approved.

Everything after that is automatic:

```mermaid
flowchart TD
    bump["Pull request with the last commit<br>ver: bump to v1.2.3"] --> archive["src-archive:<br>create the source archive"]
    archive --> python["package-python:<br>build the sdist and the wheel"]
    archive --> rust["package-rust:<br>build the crate"]
    python --> gates["Run style, smoketest and all gates<br>on the archive and the packages"]
    rust --> gates
    gates --> queue{"Merge queue:<br>has main changed since?"}
    queue -- yes --> update["Update the branch"] --> bump
    queue -- no --> main(["Merged into main"])
    main --> release["Tag v1.2.3 and create the GitHub Release<br>with the files that were tested"]
    release -. "PUBLISH_PYPI = true" .-> pypi["Publish to PyPI"]
    release -. "PUBLISH_CRATES_IO = true" .-> crates["Publish to crates.io"]
    release -. "PUBLISH_DOCS = true" .-> docs["Deploy the documentation<br>to GitHub Pages"]
```

All tests use the source archive and not a git checkout. If a file is missing in the
archive, the tests fail before the release and not after it.

A version on PyPI or crates.io cannot be replaced. Publishing is therefore off until you
turn it on. No password or token is stored in GitHub.

### Turn on PyPI

1. On PyPI, open Your account, Publishing, and add a pending publisher with the
   project name, the repository, the workflow `publish-release.yml` and the
   environment `pypi`.
2. In the repository settings, create the environment `pypi`. Allow it only for the
   branch main.
3. Create the repository variable `PUBLISH_PYPI` with the value `true`.

### Turn on crates.io

1. Publish the first version by hand with `cargo publish`. crates.io requires this for
   a new crate.
2. On crates.io, open the settings of the crate and add a trusted publisher with the
   repository, the workflow `publish-release.yml` and the environment `crates-io`.
3. In the repository settings, create the environment `crates-io`. Allow it only for
   the branch main.
4. Create the repository variable `PUBLISH_CRATES_IO` with the value `true`.

### Turn on the documentation

1. In the repository settings, open Pages and select GitHub Actions as the source. This
   creates the environment `github-pages`.
2. Create the repository variable `PUBLISH_DOCS` with the value `true`.

The next release deploys the documentation.

If publishing fails after the release, run the failed job again. It skips a version
that PyPI or crates.io already has.

## Use this in your project

| Copy | Change |
| --- | --- |
| `.github/workflows/gates.yml` | Nothing |
| `.github/gates.yml` | Your gates, and the files that select them |
| `.github/workflows/ci.yml` | One job for each of your gates |
| `.github/workflows/builds.yml` and `builds.sh` | The platforms, and how your project is built on them |
| `.github/workflows/verify.yml` | Nothing, if your gates use systems-devenv |
| `.github/workflows/publish-release.yml` | The package names, and the jobs `pypi`, `crates-io` and `docs` if you do not need them |
| `docs/` | Your documentation. The job `docs` needs `make docs` to write the pages to `docs/builddir/html` |
| `c/`, `bindings.sh`, `install.sh`, `tests/devices.sh` | Your library. Leave out `bindings.sh` if you do not generate bindings |
| `Makefile` | `JOBS`, `GUEST`, the rig of each gate, and the name of the source archive |
| `package-python.sh`, `package-rust.sh` | Nothing, if your packages are in `python/` and `rust/`, except the package name. Leave out the one that you do not need |
| `cijoe/guest.toml` | Nothing, if your gates use systems-devenv |
| `cijoe/tasks/` | Your tests |

Then change the repository settings that
[gha-gates lists](https://github.com/refenv/gha-gates#4-change-the-settings-of-the-repository),
and create a label `gate:<name>` for each gate.
