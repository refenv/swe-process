# Conventions

## Commit messages

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org):

```
fix: list the controllers of a machine without NVMe drives

The library returned an error if /sys/class/nvme did not exist. A machine without NVMe
drives does not have this directory, so programs could not tell "no drives" from a
failure.

Signed-off-by: Full Name <address>
```

* The first line says what the commit does, in the imperative: `add` and not `added`.
  Keep it below 72 characters if possible.
* The text after the empty line says why the change is needed. The diff already shows
  what changed.
* The last line is `Signed-off-by:` with your name and address, which `git commit -s`
  adds. With this line you certify the
  [Developer Certificate of Origin](https://developercertificate.org).
* Commit messages and source code do not refer to issues or pull requests. The history
  is also read outside GitHub, where `#12` has no meaning. Describe the behaviour, or name
  a commit by its hash and subject. Put links and `Fixes #12` in the description of the
  pull request.

One subject has a special meaning: `ver: bump to v1.2.3` as the last commit of a pull
request makes a [release](release.md).

## Coding agents

You may use a coding agent. You are responsible for the change: read it, understand it,
and be able to explain it in the review. The commit message names the agent and the
model in a line before `Signed-off-by:`:

```
Assisted-by: Claude Code:claude-opus-5
```

[assisted-development](https://github.com/xnvme/assisted-development) contains the
complete rules for commits, reviews and writing style. You can give the file `AGENTS.md`
from that repository to your agent.

## Code

`make format` formats the code, and the CI job `style` checks the result. The tools
decide the format, so it is not discussed in reviews.

A project describes its other rules, such as those for its API, on its own contributing
page.
