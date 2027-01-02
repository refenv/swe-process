# Use the process in your project

The process works with and without a merge queue. GitHub offers merge queues for public
repositories only if an organization owns the repository, and not a personal account.

| | With a merge queue | Without a merge queue |
| --- | --- | --- |
| When the gates run | In the queue | When somebody comments `/gates:now` |
| `main` has changed | The queue tests the merge result | You update the branch and run the gates again |
| A job fails | The failed jobs run a second time automatically | You select "Re-run failed jobs" |

Use a merge queue if an organization owns the repository. The workflow files are the same
in both cases, and gha-gates detects if `main` has a merge queue. The settings of the
repository differ, as
[gha-gates describes](https://github.com/refenv/gha-gates#without-a-merge-queue).

Copy the files that your project needs from
[swe-process](https://github.com/refenv/swe-process), and change them:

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

## Write the contributing page

Do not copy the pages about the process, the conventions, the CI and the release. Link to
them, so that a correction has to be made only once. Your own page contains only what
is different in your project:

* What is in each directory, and which files are generated.
* The jobs you have, what each one tests, and what no job tests.
* The hardware that a gate needs, if it is not emulated.
* The files that contain the version, and the extra steps of a release.
* Rules for the code, such as those for the API.

The page [This project](project.md) is an example.

## If your project is different

Describe each difference on your contributing page. These are common:

| Your project | What to do |
| --- | --- |
| Has only one person who can approve | Set the required approvals to 0, as [gha-gates describes](https://github.com/refenv/gha-gates#4-change-the-settings-of-the-repository) |
| Does not use cijoe | A job can run any command. Let GitHub and `make ci-<job>` call the same make target, so that a failed job can be repeated on your machine |
| Needs another container or virtual machine | Change the image in `verify.yml`. `make ci` reads the image from that file |
| Tests on macOS or Windows | `make ci` cannot run these jobs. List them on your page |
| Contains git submodules or downloaded sources | `git archive` leaves these out. Create the source archive with a tool that includes them, such as `meson dist --include-subprojects` |
| Tests against a branch of another project | The same commit can give another result later. Use a fixed commit or version of the other project |
| Has no `CHANGELOG.md`, or uses titles other than `## 1.2.3` | Set `changelog: ''` for the action `gha-project-auto-release/check`. GitHub then writes the release notes from the merged pull requests |
| Has the version in several files | Add a test that fails if the files differ, such as `tests/test_versions.py` |
| Publishes container or disk images | The process has no job for this yet. Images are usually too large to pass from the pull request to the release as artifacts |
| Deploys its documentation on every push to `main` | With this process, the site shows the latest release. Keep your own workflow if the site must show `main` |
