"""Build the documentation: Doxygen, the pages of the C API, the notebooks, then Sphinx"""

import argparse
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ElementTree
from pathlib import Path

# How Breathe names the kinds of things that a header declares, and their headings
KINDS = {
    "enum": "Enums",
    "struct": "Structs",
    "union": "Unions",
    "function": "Functions",
}


def find_docs() -> Path:
    for path in (Path.cwd(), *Path.cwd().parents):
        if (path / "docs/conf.py").exists():
            return path / "docs"
    sys.exit("run this in the repository, no docs/conf.py found")


def heading(text: str, char: str) -> list[str]:
    return [text, char * len(text), ""]


def apigen(docs: Path) -> None:
    """Write a page for each header, with everything that the header declares"""

    out = docs / "api/c/generated"
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir()
    xml = docs / "builddir/doxy/xml"
    for path in xml.glob("*_8h.xml"):
        header = ElementTree.parse(path).getroot().find("compounddef")
        names = {kind: [] for kind in KINDS}
        for inner in header.findall("innerclass"):
            kind = "union" if inner.get("refid").startswith("union") else "struct"
            names[kind].append(inner.text)
        for member in header.iter("memberdef"):
            if member.get("kind") in names:
                names[member.get("kind")].append(member.findtext("name"))
        file = header.findtext("compoundname")
        lines = heading(file, "=")
        for kind, title in KINDS.items():
            lines += heading(title, "-") if names[kind] else []
            for name in names[kind]:
                lines += [*heading(name, "~"), f".. doxygen{kind}:: {name}"]
                lines += ["   :members:"] if kind in ("struct", "union") else []
                lines += [""]
        (out / f"{file}.rst").write_text("\n".join(lines))


def notebooks(docs: Path) -> None:
    """Copy the notebooks, as Sphinx reads only files below docs/"""

    shutil.copytree(docs.parent / "python/notebooks", docs / "notebooks/generated")


def clean(docs: Path) -> None:
    shutil.rmtree(docs / "builddir", ignore_errors=True)
    shutil.rmtree(docs / "api/c/generated", ignore_errors=True)
    shutil.rmtree(docs / "notebooks/generated", ignore_errors=True)


def main() -> None:
    parser = argparse.ArgumentParser(prog="swe-process-docs", description=__doc__)
    parser.add_argument("command", choices=["build", "serve", "clean"])
    command = parser.parse_args().command

    docs = find_docs()
    clean(docs)
    if command == "clean":
        return
    (docs / "builddir").mkdir()
    subprocess.run(["doxygen", "tooling/doxy.cfg"], cwd=docs, check=True)
    apigen(docs)
    notebooks(docs)
    if command == "serve":
        tool = ["sphinx_autobuild", "--ignore", "*/builddir/*"]
    else:
        tool = ["sphinx", "--fail-on-warning", "--keep-going"]
    result = subprocess.run(
        [sys.executable, "-m", *tool, ".", "builddir/html"], cwd=docs
    )
    sys.exit(result.returncode)
