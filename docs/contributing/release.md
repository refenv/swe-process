# Release guide

A release is a pull request that changes the version:

1. Set the new version in all files that contain it. The contributing page of the project
   lists them.
2. Describe the changes in `CHANGELOG.md`, in a section with the version as its title.
   The section becomes the text of the GitHub Release.
3. Commit this as `ver: bump to v1.2.3`. It must be the last commit of the pull request.
4. Open the pull request and mark it ready for review. Every job runs on it, also the
   gates without a label.
5. Add the pull request to the merge queue when it is approved. Without a merge queue,
   merge it.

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

The release contains the files that the pull request built and tested. Nothing is built
again for the GitHub Release.

If publishing fails after the release, run the failed job again. The job skips a version
that PyPI or crates.io already has. Do not create the tag by hand.

## Turn on publishing

A version on PyPI or crates.io cannot be replaced. Publishing is therefore off until you
turn it on. No password or token is stored in GitHub.

### PyPI

1. On PyPI, open Your account, Publishing, and add a pending publisher with the
   project name, the repository, the workflow `publish-release.yml` and the
   environment `pypi`.
2. In the repository settings, create the environment `pypi`. Allow it only for the
   branch `main`.
3. Create the repository variable `PUBLISH_PYPI` with the value `true`.

If the project is already on PyPI, add the publisher in the settings of the project on
PyPI, under Publishing, instead of adding a pending publisher. After the first release
with the new publisher, remove what the old workflow used: its publisher entry on PyPI,
its PyPI token, and the secrets in the repository settings.

### crates.io

1. Publish the first version by hand, as crates.io requires this for a new crate. Run
   `cargo publish --no-verify --manifest-path rust/Cargo.toml` on the commit of the
   release. Without `--no-verify`, cargo builds the crate first, which fails if the crate
   needs a C library that is not installed. The job `package-rust` already built it.
2. On crates.io, open the settings of the crate and add a trusted publisher with the
   repository, the workflow `publish-release.yml` and the environment `crates-io`.
3. In the repository settings, create the environment `crates-io`. Allow it only for
   the branch `main`.
4. Create the repository variable `PUBLISH_CRATES_IO` with the value `true`.

### Documentation

1. In the repository settings, open Pages and select GitHub Actions as the source. This
   creates the environment `github-pages`.
2. Create the repository variable `PUBLISH_DOCS` with the value `true`.

The next release deploys the documentation. The site always describes the latest release.
