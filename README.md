# swe-process

This repository shows how we develop, test, integrate and release software. It
contains a small C library, bindings of the library for Python and Rust, a command-line
tool in Rust, a notebook in Python, and everything around them that a real project needs.
Copy the parts that your project needs.

| Step | What you do | Guide |
| --- | --- | --- |
| Develop | Change the code, and commit it | [Contribution process](docs/contributing/process.md), [Conventions](docs/contributing/conventions.md) |
| Test locally | `make ci` | [CI guide](docs/contributing/ci.md#run-the-ci-on-your-machine) |
| Test in CI | Open a pull request | [CI guide](docs/contributing/ci.md#select-the-gates-of-a-pull-request) |
| Integrate | Add the pull request to the merge queue | [Contribution process](docs/contributing/process.md) |
| Release | Merge a version bump | [Release guide](docs/contributing/release.md) |

To work this way in another project, read
[Use the process in your project](docs/contributing/adopt.md).

## The example

The C library `libswe_process` lists the NVMe controllers, GPUs or RDMA devices of a
Linux machine. The tool `swe-process` prints them:

```
$ swe-process list nvme
nvme0
nvme1
```

This is a small program, but it can only be tested properly on a machine with the
hardware. Most of our projects have that problem.

[This project](docs/contributing/project.md) describes the code, what each CI job tests,
and how to write the documentation. `make help` lists the commands.
