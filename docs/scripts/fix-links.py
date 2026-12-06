#!/usr/bin/env python3
"""Tukar pautan markdown relatif `.md` -> `.html` untuk laman GitHub Pages.

URL penuh (https://github.com/...blob/...md, http://, mailto:) dibiarkan —
hanya pautan relatif dalam repo yang ditulis semula, kerana hanya fail itu
yang dibina menjadi halaman HTML oleh workflow Pages.

Guna: python3 docs/scripts/fix-links.py README.md > out.md
"""
import re
import sys

ABS = re.compile(r"^[a-zA-Z][a-zA-Z0-9+.-]*://")
LINK = re.compile(r"\]\(([^)\s]+?)(#[^)]*)?\)")


def fix(text: str) -> str:
    def repl(m):
        target, anchor = m.group(1), m.group(2) or ""
        if ABS.match(target) or not target.endswith(".md"):
            return m.group(0)
        return "](" + target[:-3] + ".html" + anchor + ")"

    return LINK.sub(repl, text)


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else "README.md"
    with open(path, encoding="utf-8") as fh:
        sys.stdout.write(fix(fh.read()))
