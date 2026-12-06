#!/usr/bin/env python3
"""Gera os diagramas conceituais do relatório (SVG puro, sem dependências).

Saídas:
  report/img/navmap.svg       — mapa de navegação por perfil
  report/img/arquitetura.svg  — visão conceitual da arquitetura
"""

from __future__ import annotations

from pathlib import Path
from xml.sax.saxutils import escape

OUT = Path(__file__).resolve().parents[1] / "report" / "img"

TEAL = "#0f766e"
TEAL_DARK = "#134e4a"
TEAL_BG = "#f0fdfa"
SLATE = "#475569"
GRAY_BG = "#f8fafc"
AMBER = "#b45309"
AMBER_BG = "#fffbeb"
ROSE = "#be123c"
ROSE_BG = "#fff1f2"


def header(width: int, height: int) -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}" font-family="Liberation Sans, Arial, sans-serif">\n'
        f'<defs><marker id="arrow" markerWidth="10" markerHeight="10" refX="8" refY="3" '
        f'orient="auto" markerUnits="strokeWidth"><path d="M0,0 L0,6 L9,3 z" fill="{SLATE}"/>'
        f"</marker></defs>\n"
        f'<rect width="{width}" height="{height}" fill="white"/>\n'
    )


def box(x: int, y: int, w: int, h: int, label: str, *, fill: str = TEAL_BG, stroke: str = TEAL,
        color: str = TEAL_DARK, size: int = 13, bold: bool = False, rx: int = 10) -> str:
    weight = "bold" if bold else "normal"
    lines = wrap(label, max(8, int(w / 7.4)))
    line_height = size + 4
    first_y = y + h / 2 - (len(lines) - 1) * line_height / 2 + size * 0.35
    text = "".join(
        f'<text x="{x + w / 2:.1f}" y="{first_y + index * line_height:.1f}" text-anchor="middle" '
        f'font-size="{size}" font-weight="{weight}" fill="{color}">{escape(line)}</text>'
        for index, line in enumerate(lines)
    )
    return (
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
        f'stroke="{stroke}" stroke-width="1.4"/>\n{text}\n'
    )


def wrap(label: str, width: int) -> list[str]:
    words = label.split()
    lines: list[str] = []
    current = ""
    for word in words:
        candidate = f"{current} {word}".strip()
        if len(candidate) <= width or not current:
            current = candidate
        else:
            lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def arrow(x1: float, y1: float, x2: float, y2: float, dashed: bool = False) -> str:
    dash = ' stroke-dasharray="6 5"' if dashed else ""
    return (
        f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{SLATE}" stroke-width="1.3" '
        f'marker-end="url(#arrow)"{dash}/>\n'
    )


def section(x: int, y: int, w: int, h: int, title: str) -> str:
    return (
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="14" fill="{GRAY_BG}" '
        f'stroke="#e2e8f0" stroke-width="1"/>\n'
        f'<text x="{x + w / 2}" y="{y + 24}" text-anchor="middle" font-size="14" '
        f'font-weight="bold" fill="{SLATE}">{escape(title)}</text>\n'
    )


def navmap() -> str:
    width, height = 1240, 800
    parts = [header(width, height)]
    parts.append('<text x="620" y="34" text-anchor="middle" font-size="18" font-weight="bold" fill="#0f172a">Mapa de navegação do protótipo</text>')
    parts.append(section(20, 56, 560, 720, "Cidadão"))
    parts.append(section(600, 56, 300, 720, "Curadoria"))
    parts.append(section(920, 56, 300, 720, "UBS"))

    # Cidadão (coluna esquerda)
    parts.append(box(200, 92, 200, 44, "Login", bold=True))
    parts.append(arrow(300, 136, 300, 176))
    parts.append(box(200, 176, 200, 44, "Início (painel)", bold=True))
    # ramificações
    targets = [
        ("Mapa de unidades", 232),
        ("Carteira vacinal", 372),
        ("Campanhas", 512),
        ("Alertas", 652),
    ]
    for label, y in targets:
        parts.append(arrow(300, 220, 300, y))
        parts.append(box(180, y, 240, 44, label))
    # subfluxo mapa
    parts.append(arrow(420, 254, 470, 254))
    parts.append(box(470, 232, 100, 44, "Detalhe"))
    parts.append(arrow(520, 276, 520, 316))
    parts.append(box(452, 316, 136, 40, "Reportar inconsistência", fill=ROSE_BG, stroke=ROSE, color="#881337", size=11))
    # subfluxo carteira
    parts.append(arrow(420, 394, 470, 394))
    parts.append(box(470, 372, 100, 44, "Solicitar agendamento"))
    parts.append(arrow(520, 416, 520, 456))
    parts.append(box(470, 456, 100, 44, "Agenda"))
    parts.append(arrow(520, 500, 520, 616))
    parts.append(box(452, 616, 136, 44, "Alertas de desfecho", fill=TEAL_BG))

    # Curadoria
    parts.append(box(650, 92, 200, 44, "Login", bold=True))
    parts.append(arrow(750, 136, 750, 176))
    parts.append(box(650, 176, 200, 44, "Painel da curadoria", bold=True))
    parts.append(arrow(750, 220, 750, 280))
    parts.append(box(636, 280, 228, 52, "Fila de curadoria"))
    parts.append(arrow(750, 332, 750, 400))
    parts.append(box(650, 400, 200, 44, "Resolver com nota"))
    parts.append(arrow(750, 444, 750, 520))
    parts.append(box(636, 520, 228, 52, "Publicar / despublicar unidade"))
    parts.append(arrow(750, 572, 750, 636))
    parts.append(box(636, 636, 228, 44, "Consultar execuções (P1)"))

    # UBS
    parts.append(box(970, 92, 200, 44, "Login", bold=True))
    parts.append(arrow(1070, 136, 1070, 176))
    parts.append(box(970, 176, 200, 44, "Fila da UBS", bold=True))
    parts.append(arrow(1070, 220, 1070, 280))
    parts.append(box(986, 280, 168, 44, "Confirmar data/hora"))
    parts.append(arrow(1070, 324, 1070, 372))
    parts.append(box(986, 372, 168, 44, "Recusar com motivo"))
    parts.append(arrow(1070, 416, 1070, 476))
    parts.append(box(986, 476, 168, 44, "Desfecho ao cidadão"))

    parts.append(
        f'<text x="620" y="792" text-anchor="middle" font-size="11" fill="{SLATE}">'
        "Setas indicam a navegação entre as telas de cada perfil.</text>"
    )
    parts.append("</svg>")
    return "".join(parts)


def arquitetura() -> str:
    width, height = 1200, 760
    parts = [header(width, height)]
    parts.append('<text x="600" y="34" text-anchor="middle" font-size="18" font-weight="bold" fill="#0f172a">Visão conceitual da arquitetura — módulo Saúde</text>')

    parts.append(section(30, 60, 1140, 150, "Cliente"))
    parts.append(box(120, 96, 300, 76, "Navegador — SPA React 19 + Tailwind + Leaflet", bold=True))
    parts.append(box(560, 96, 260, 76, "Usuário cidadão"))
    parts.append(box(860, 96, 240, 76, "Usuário curadoria e UBS", fill=AMBER_BG, stroke=AMBER, color="#78350f"))

    parts.append(section(30, 230, 1140, 150, "Borda"))
    parts.append(box(420, 266, 360, 76, "nginx (container web) — SPA + proxy /api", bold=True))
    parts.append(arrow(270, 172, 420, 300))
    parts.append(arrow(690, 172, 600, 266))

    parts.append(section(30, 400, 1140, 190, "Aplicação"))
    parts.append(box(120, 442, 340, 96, "API FastAPI — autenticação, consultas, agendamentos, curadoria", bold=True))
    parts.append(box(520, 442, 260, 96, "Worker — rota diária (P2)", fill=AMBER_BG, stroke=AMBER, color="#78350f"))
    parts.append(box(840, 442, 260, 96, "Domínio e regras de negócio", fill=TEAL_BG))
    parts.append(arrow(480, 490, 520, 490))
    parts.append(arrow(780, 490, 840, 490))
    parts.append(arrow(600, 342, 600, 442))

    parts.append(section(30, 610, 1140, 120, "Dados e integrações"))
    parts.append(box(120, 638, 280, 64, "PostgreSQL 17 (rede interna, sem porta no host)", bold=True))
    parts.append(box(440, 638, 300, 64, "SESA-ES — campanhas (API simulada)", fill=ROSE_BG, stroke=ROSE, color="#881337"))
    parts.append(box(780, 638, 300, 64, "OpenStreetMap — unidades (GeoJSON)", fill=ROSE_BG, stroke=ROSE, color="#881337"))
    parts.append(arrow(300, 538, 300, 638))
    parts.append(arrow(640, 538, 590, 638, dashed=True))
    parts.append(arrow(900, 538, 900, 638, dashed=True))

    parts.append(
        f'<text x="600" y="748" text-anchor="middle" font-size="11" fill="{SLATE}">'
        "Linhas tracejadas: integrações externas (simuladas por fixtures no protótipo).</text>"
    )
    parts.append("</svg>")
    return "".join(parts)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "navmap.svg").write_text(navmap(), encoding="utf-8")
    (OUT / "arquitetura.svg").write_text(arquitetura(), encoding="utf-8")
    print("gerados:", OUT / "navmap.svg", OUT / "arquitetura.svg")


if __name__ == "__main__":
    main()
