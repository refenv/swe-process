# This project

This page contains what is specific to swe-process. Another project that uses the process
writes a page with the same sections.

## The code

| Directory | Content |
| --- | --- |
| `c/` | The library, built with Meson |
| `python/` | The Python package with the bindings, and a Jupyter notebook that uses them |
| `rust/` | The Rust crate with the bindings, and the tool `swe-process` that uses them |
| `docs/` | This documentation |

[yace](https://github.com/safl/yace) generates the bindings from
`c/include/swe_process.h`. If you change the header, run `make bindings` and commit the
result. The job `style` fails if the bindings do not match the header.

The Python package and the Rust crate do not contain the C library. Install the library
first: `meson setup build c && sudo meson install -C build`.

## The jobs

swe-process has all jobs of the [CI guide](ci.md#the-jobs). This is what they do here:

| Job | Here |
| --- | --- |
| `package-python` | Builds the sdist and the wheel, and checks them for PyPI |
| `package-rust` | Builds the crate, and checks it for crates.io |
| `style` | Checks formatting, linters, licenses, and that the bindings match the C header |
| `smoketest` | Runs the unit tests |
| `docs` | Builds these pages, with the output of commands that run in a virtual machine |
| `builds` | Builds and installs on six Linux distributions, with their own Python and Rust packages |
| `verify` | Runs all tests in a virtual machine |
| `verify-nvme` | Checks that the packages find 11 emulated NVMe controllers |
| `verify-gpu` | Checks that the packages find an emulated GPU |
| `verify-rdma` | Checks that the packages find an emulated RDMA NIC |

No job uses real hardware, macOS or Windows.

## Release

The version is in `VERSION`, `c/meson.build`, `python/pyproject.toml`, `rust/Cargo.toml`
and `rust/Cargo.lock`. The job `smoketest` fails if they differ. The
[release guide](release.md) describes the rest.

## Write documentation

| Part | How it is made |
| --- | --- |
| C API | Doxygen reads the header, and Breathe shows the result. `docs/tooling` writes the pages |
| Python and Rust API | Sphinx reads the Python bindings, and shows how the tool uses the Rust bindings |
| Tools | [kmdo](https://github.com/safl/kmdo) runs each `.cmd` file and writes the output to an `.out` file |
| Notebooks | Jupyter runs the notebooks in `python/notebooks/`, and Sphinx shows them with their output |
| Contributing | Markdown files, which GitHub also shows |
| Material | Cards with links |

`make docs` builds the pages with the output that is in the repository, and
`make docs-serve` updates them while you write. Both need Doxygen. The job `docs` runs
the commands and the notebooks again in a virtual machine with 11 emulated NVMe drives,
so a release always publishes the output of the released version.
