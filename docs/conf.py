"""Configuration of Sphinx, which docs/tooling runs"""

import sys
from pathlib import Path

ROOT = Path(__file__).parents[1]
sys.path.insert(0, str(ROOT / "python/src"))

project = "swe-process"
author = "Simon A. F. Lund"
copyright = "2026, Simon A. F. Lund"
release = (ROOT / "VERSION").read_text().strip()
html_title = f"{project} {release}"

extensions = [
    "breathe",
    "myst_nb",
    "sphinx.ext.autodoc",
    "sphinx.ext.extlinks",
    "sphinx.ext.napoleon",
    "sphinx_copybutton",
    "sphinx_design",
    "sphinxcontrib.mermaid",
]
exclude_patterns = ["builddir", "tooling"]
# The job docs runs the notebooks in a guest, so the pages show the output in the files
nb_execution_mode = "off"
myst_heading_anchors = 3
# GitHub shows ```mermaid as a diagram, and so does Sphinx with this
myst_fence_as_directive = ["mermaid"]
extlinks = {"refenv": ("https://github.com/refenv/%s", "%s")}

breathe_projects = {project: str(ROOT / "docs/builddir/doxy/xml")}
breathe_default_project = project
breathe_domain_by_extension = {"h": "c"}

html_theme = "pydata_sphinx_theme"
html_theme_options = {
    "navigation_with_keys": False,
    "show_prev_next": False,
    "icon_links": [
        {
            "name": "GitHub",
            "url": "https://github.com/refenv/swe-process",
            "icon": "fa-brands fa-square-github",
        }
    ],
}
html_sidebars = {"getting_started/index": [], "material/index": []}
html_show_sourcelink = False
