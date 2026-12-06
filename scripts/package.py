#!/usr/bin/env python3
"""Gera o ZIP de entrega do trabalho (relatório, processos, slides e README)."""

from __future__ import annotations

import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "entrega_gpn.zip"


def main() -> None:
    if OUT.exists():
        OUT.unlink()
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as archive:
        archive.write(ROOT / "report" / "main.pdf", "relatorio/relatorio.pdf")
        for item in sorted((ROOT / "report" / "processos").iterdir()):
            if item.is_file():
                archive.write(item, f"processos/{item.name}")
        archive.write(ROOT / "apresentacao" / "main.pdf", "apresentacao/apresentacao.pdf")
        archive.write(ROOT / "apresentacao" / "main.typ", "apresentacao/fontes/main.typ")
        archive.write(ROOT / "apresentacao" / "template.typ", "apresentacao/fontes/template.typ")
        img_root = ROOT / "apresentacao" / "img"
        for item in sorted(img_root.rglob("*")):
            if item.is_file():
                relative = item.relative_to(img_root)
                archive.write(item, f"apresentacao/fontes/img/{relative}")
        archive.write(ROOT / "README.md", "README.md")
        archive.write(ROOT / "repositorio.txt", "repositorio.txt")
    size = OUT.stat().st_size
    print(f"Entrega gerada: {OUT} ({size / 1024 / 1024:.1f} MB)")


if __name__ == "__main__":
    main()
