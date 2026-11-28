#!/usr/bin/env python3
"""Gera branding/superstats-logo.svg. Mesma geometria dos mostradores: 270°, 0 embaixo à esquerda."""
import math, pathlib

CX, CY, R = 512, 540, 350

def point(value, radius):
    angle = math.radians(-135 + 2.7 * value)
    return f"{CX + radius * math.sin(angle):.1f} {CY - radius * math.cos(angle):.1f}"

def arc(a, b, color, width=76):
    large = 1 if (b - a) * 2.7 > 180 else 0
    return (f'<path d="M {point(a, R)} A {R} {R} 0 {large} 1 {point(b, R)}" fill="none" '
            f'stroke="{color}" stroke-width="{width}"/>')

def tick(value):
    color = "#ff5964" if value >= 80 else "#eff0f1"
    x1, y1 = point(value, R - 72).split(); x2, y2 = point(value, R - 128).split()
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="22" stroke-linecap="round"/>'

VALUE = 72  # posição do ponteiro
parts = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">',
    '<defs><linearGradient id="fundo" x1="0" y1="0" x2="0" y2="1">'
    '<stop offset="0" stop-color="#31363b"/><stop offset="1" stop-color="#15171a"/></linearGradient></defs>',
    '<rect width="1024" height="1024" rx="224" fill="url(#fundo)"/>',
    # Faixas com as cores da página: normal, atenção e limite.
    arc(0, 49.4, "#3daee9"), arc(50.6, 79.4, "#f6a723"), arc(80.6, 100, "#ff5964"),
    *[tick(v) for v in range(0, 101, 20)],
    f'<g transform="translate({CX} {CY}) rotate({-135 + 2.7 * VALUE:.1f})">'
    '<path d="M -34 0 L -7 -318 Q 0 -332 7 -318 L 34 0 L 24 78 Q 0 92 -24 78 Z" fill="#ff5964"/></g>',
    f'<circle cx="{CX}" cy="{CY}" r="58" fill="#1b1e21" stroke="#eff0f1" stroke-width="24"/>',
    # Barras: as "estatísticas" do nome, na abertura inferior do mostrador.
    *[f'<rect x="{x}" y="{868 - h}" width="48" height="{h}" rx="14" fill="{c}"/>'
      for x, h, c in [(412, 62, "#3ecf8e"), (488, 112, "#3daee9"), (564, 84, "#b48cf2")]],
    '</svg>',
]
pathlib.Path(__file__).with_name("superstats-logo.svg").write_text("\n".join(parts) + "\n")
