"""Versions that are written in more than one file are the same"""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).parents[1]


@pytest.mark.parametrize(
    "file", ["python/pyproject.toml", "rust/Cargo.toml", "rust/Cargo.lock"]
)
def test_the_packages_have_the_version_of_the_project(file):
    text = (ROOT / file).read_text()
    found = re.search(
        r'^name = "swe-process"\nversion = "([^"]+)"$', text, re.MULTILINE
    )
    assert found and found[1] == (ROOT / "VERSION").read_text().strip()


def test_the_c_library_has_the_version_of_the_project():
    found = re.search(r"version: '([^']+)'", (ROOT / "c/meson.build").read_text())
    assert found and found[1] == (ROOT / "VERSION").read_text().strip()


def test_the_host_container_and_the_guest_are_of_one_release():
    workflow = (ROOT / ".github/workflows/verify.yml").read_text()
    config = (ROOT / "cijoe/guest.toml").read_text()
    host = re.search(r"systems-devenv/host:(\S+)", workflow)
    guest = re.search(r'systems-devenv/guest-ubuntu-2610:([^"]+)"', config)
    assert host and guest and host[1] == guest[1]


def test_only_the_release_can_publish():
    """PyPI, crates.io and Pages accept uploads only from jobs with 'id-token: write'"""

    workflows = Path(__file__).parents[1] / ".github" / "workflows"
    publishing = {
        path.name
        for path in workflows.glob("*.yml")
        if re.search(
            r"id-token: write|write-all|pages: write|cargo publish|pypi-publish",
            path.read_text(),
        )
    }
    assert publishing == {"publish-release.yml"}
