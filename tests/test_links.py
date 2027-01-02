"""Links between the Markdown files lead to a file and a heading that exist"""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).parents[1]
FILES = [ROOT / "README.md", *sorted((ROOT / "docs/contributing").glob("*.md"))]


def anchors(path):
    headings = re.findall(r"^#+ (.+)$", path.read_text(), re.MULTILINE)
    return {re.sub(r"[^\w -]", "", h.lower()).replace(" ", "-") for h in headings}


@pytest.mark.parametrize("file", FILES, ids=lambda path: path.name)
def test_links_lead_to_a_heading(file):
    links = re.findall(r"\]\((?!https?:)([^)#]*)#?([^)]*)\)", file.read_text())
    for target, anchor in links:
        path = file.parent / target if target else file
        assert path.is_file(), target
        assert not anchor or anchor in anchors(path), f"{target}#{anchor}"
