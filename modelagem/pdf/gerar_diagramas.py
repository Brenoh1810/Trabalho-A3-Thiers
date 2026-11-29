"""Gera os dois diagramas do PDF de modelagem (SVG):
  der_conceitual.svg  - DER em notacao de Peter Chen (estilo brModelo)
  modelo_logico.svg   - modelo logico em pe-de-galinha, com PK/FK e tipos
Uso: python gerar_diagramas.py   (grava os SVG na mesma pasta)
"""
from pathlib import Path

OUT = Path(__file__).parent
INK = "#1f2937"
MUTED = "#6b7280"
FONT = "font-family='Segoe UI, Arial, sans-serif'"


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def text(x, y, s, size=12, anchor="start", weight="normal", fill=INK, italic=False):
    st = " font-style='italic'" if italic else ""
    return (f"<text x='{x}' y='{y}' font-size='{size}' text-anchor='{anchor}' "
            f"font-weight='{weight}' fill='{fill}'{st} {FONT}>{esc(s)}</text>")


def line(x1, y1, x2, y2, w=1.4, color=INK):
    return f"<line x1='{x1}' y1='{y1}' x2='{x2}' y2='{y2}' stroke='{color}' stroke-width='{w}'/>"


# ---------------------------------------------------------------- conceitual
def conceitual():
    W, H = 1000, 600
    p = []
    ent = {  # nome: (x, y, w)  altura 40
        "PROFESSOR": (40, 170, 160),
        "TURMA": (420, 170, 160),
        "DISCIPLINA": (800, 170, 160),
        "ALUNO": (40, 380, 160),
        "MATRICULA": (400, 380, 200),
        "AVALIACAO": (800, 380, 160),
    }
    attrs = {
        "PROFESSOR": ["id_professor", "matricula_docente", "nome", "titulacao", "email", "telefone"],
        "TURMA": ["id_turma", "semestre_letivo", "turno", "sala"],
        "DISCIPLINA": ["id_disciplina", "codigo_disciplina", "nome_disciplina", "carga_horaria", "ementa"],
        "ALUNO": ["id_aluno", "ra", "nome", "cpf", "email", "data_ingresso"],
        "MATRICULA": ["id_matricula", "data_matricula", "percentual_frequencia", "status_matricula"],
        "AVALIACAO": ["id_avaliacao", "tipo_avaliacao", "nota_obtida", "data_lancamento"],
    }
    top = {"PROFESSOR", "TURMA", "DISCIPLINA"}
    H_ENT = 40

    def center(n):
        x, y, w = ent[n]
        return x + w / 2, y + H_ENT / 2

    # relacionamentos (desenhados antes, ficam atras das caixas)
    def diamond(cx, cy, label, w=96, h=48):
        pts = f"{cx},{cy - h/2} {cx + w/2},{cy} {cx},{cy + h/2} {cx - w/2},{cy}"
        return (f"<polygon points='{pts}' fill='#fff7e6' stroke='{INK}' stroke-width='1.4'/>"
                + text(cx, cy + 4, label, 12, "middle", "600"))

    # horizontais
    for a, b, lab, ca, cb in [
        ("PROFESSOR", "TURMA", "leciona", "(1,1)", "(0,N)"),
        ("DISCIPLINA", "TURMA", "é ofertada em", "(1,1)", "(0,N)"),
        ("ALUNO", "MATRICULA", "realiza", "(1,1)", "(0,N)"),
        ("MATRICULA", "AVALIACAO", "recebe", "(1,1)", "(0,N)"),
    ]:
        xa, ya, wa = ent[a]
        xb, yb, wb = ent[b]
        y = ya + H_ENT / 2
        if xa < xb:
            x1, x2 = xa + wa, xb
        else:
            x1, x2 = xa, xb + wb
        p.append(line(x1, y, x2, y))
        cx = (x1 + x2) / 2
        p.append(diamond(cx, y, lab, w=110 if len(lab) > 8 else 96))
        # cardinalidade junto de cada entidade
        off = 8 if x1 < x2 else -8
        p.append(text(x1 + off, y - 8, ca, 11, "start" if x1 < x2 else "end", fill="#b45309", weight="600"))
        p.append(text(x2 - off, y - 8, cb, 11, "end" if x1 < x2 else "start", fill="#b45309", weight="600"))

    # vertical TURMA -> MATRICULA
    tx, ty = center("TURMA")
    p.append(line(tx, ty + H_ENT / 2, tx, ent["MATRICULA"][1]))
    p.append(diamond(tx, 295, "pertence a"))
    p.append(text(tx + 8, ty + H_ENT / 2 + 16, "(1,1)", 11, fill="#b45309", weight="600"))
    p.append(text(tx + 8, ent["MATRICULA"][1] - 8, "(0,N)", 11, fill="#b45309", weight="600"))

    # entidades + atributos
    for n, (x, y, w) in ent.items():
        if n == "MATRICULA":  # entidade associativa: retangulo com losango dentro
            p.append(f"<rect x='{x}' y='{y}' width='{w}' height='{H_ENT}' fill='#eef4ff' stroke='{INK}' stroke-width='1.6'/>")
            cx, cy = x + w / 2, y + H_ENT / 2
            pts = f"{cx},{y + 3} {x + w - 6},{cy} {cx},{y + H_ENT - 3} {x + 6},{cy}"
            p.append(f"<polygon points='{pts}' fill='none' stroke='{INK}' stroke-width='1'/>")
        else:
            p.append(f"<rect x='{x}' y='{y}' width='{w}' height='{H_ENT}' fill='#eef4ff' stroke='{INK}' stroke-width='1.6'/>")
        p.append(text(x + w / 2, y + H_ENT / 2 + 5, n, 13, "middle", "700"))

        sx = x + 18
        lst = attrs[n]
        if n in top:
            ys = [y - 14 - 18 * i for i in range(len(lst))]
            p.append(line(sx, y, sx, ys[-1], 1))
        else:
            ys = [y + H_ENT + 14 + 18 * i for i in range(len(lst))]
            p.append(line(sx, y + H_ENT, sx, ys[-1], 1))
        for i, (a, ay) in enumerate(zip(lst, ys)):
            pk = i == 0
            p.append(line(sx, ay, sx + 10, ay, 1))
            fill = INK if pk else "white"
            p.append(f"<circle cx='{sx + 14}' cy='{ay}' r='4' fill='{fill}' stroke='{INK}' stroke-width='1'/>")
            p.append(text(sx + 23, ay + 4, a, 11, weight="600" if pk else "normal"))

    # legenda
    lx, ly = 640, 560
    p.append(f"<circle cx='{lx}' cy='{ly}' r='4' fill='{INK}'/>")
    p.append(text(lx + 9, ly + 4, "identificador (PK)", 11, fill=MUTED))
    p.append(f"<circle cx='{lx + 130}' cy='{ly}' r='4' fill='white' stroke='{INK}'/>")
    p.append(text(lx + 139, ly + 4, "atributo", 11, fill=MUTED))
    p.append(text(lx + 200, ly + 4, "(mín,máx)", 11, fill="#b45309", weight="600"))
    p.append(text(lx + 260, ly + 4, "cardinalidade", 11, fill=MUTED))

    svg = (f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {W} {H}' width='{W}' height='{H}'>"
           f"<rect width='{W}' height='{H}' fill='white'/>" + "".join(p) + "</svg>")
    (OUT / "der_conceitual.svg").write_text(svg, encoding="utf-8")


# ---------------------------------------------------------------- logico
def logico():
    W, H = 1000, 470
    p = []
    HEAD, ROW = 28, 21
    tabelas = {
        "professor": (20, 20, [("PK", "id_professor", "INTEGER"), ("UK", "matricula_docente", "TEXT"),
                                ("", "nome", "TEXT"), ("", "titulacao", "TEXT"), ("UK", "email", "TEXT"),
                                ("", "telefone", "TEXT NULL")]),
        "turma": (365, 20, [("PK", "id_turma", "INTEGER"), ("FK", "id_disciplina", "INTEGER"),
                            ("FK", "id_professor", "INTEGER"), ("", "semestre_letivo", "TEXT"),
                            ("", "turno", "TEXT"), ("", "sala", "TEXT")]),
        "disciplina": (710, 20, [("PK", "id_disciplina", "INTEGER"), ("UK", "codigo_disciplina", "TEXT"),
                                 ("", "nome_disciplina", "TEXT"), ("", "carga_horaria", "INTEGER"),
                                 ("", "ementa", "TEXT NULL")]),
        "aluno": (20, 280, [("PK", "id_aluno", "INTEGER"), ("UK", "ra", "TEXT"), ("", "nome", "TEXT"),
                            ("UK", "cpf", "TEXT"), ("UK", "email", "TEXT"), ("", "data_ingresso", "TEXT")]),
        "matricula": (365, 280, [("PK", "id_matricula", "INTEGER"), ("FK", "id_aluno", "INTEGER"),
                                 ("FK", "id_turma", "INTEGER"), ("", "data_matricula", "TEXT"),
                                 ("", "percentual_frequencia", "REAL"), ("", "status_matricula", "TEXT")]),
        "avaliacao": (710, 280, [("PK", "id_avaliacao", "INTEGER"), ("FK", "id_matricula", "INTEGER"),
                                 ("", "tipo_avaliacao", "TEXT"), ("", "nota_obtida", "REAL"),
                                 ("", "data_lancamento", "TEXT")]),
    }
    TW = 270

    def row_y(t, col):
        x, y, cols = tabelas[t]
        i = [c[1] for c in cols].index(col)
        return y + HEAD + ROW * i + ROW / 2

    def one(x, y, dx, dy):
        # duas barras perpendiculares perto da borda (exatamente um)
        out = []
        for d in (9, 14):
            px, py = x + dx * d, y + dy * d
            out.append(line(px - dy * 7, py - dx * 7, px + dy * 7, py + dx * 7, 1.4))
        return "".join(out)

    def many(x, y, dx, dy):
        # pe-de-galinha com circulo (zero ou muitos); (dx,dy) aponta para fora da caixa
        bx, by = x + dx * 14, y + dy * 14
        out = []
        out.append(line(bx, by, x + dy * 8, y + dx * 8, 1.4))
        out.append(line(bx, by, x - dy * 8, y - dx * 8, 1.4))
        out.append(line(bx, by, x, y, 1.4))
        cx, cy = x + dx * 21, y + dy * 21
        out.append(f"<circle cx='{cx}' cy='{cy}' r='5' fill='white' stroke='{INK}' stroke-width='1.4'/>")
        return "".join(out)

    rels = []
    # professor (1) -> turma (N), na altura de turma.id_professor
    y = row_y("turma", "id_professor"); rels.append(((290, y), (365, y), "h"))
    # disciplina (1) -> turma (N), na altura de turma.id_disciplina
    y = row_y("turma", "id_disciplina"); rels.append(((710, y), (635, y), "h"))
    # aluno (1) -> matricula (N)
    y = row_y("matricula", "id_aluno"); rels.append(((290, y), (365, y), "h"))
    # avaliacao (N) <- matricula (1)
    y = row_y("avaliacao", "id_matricula"); rels.append(((635, y), (710, y), "h"))
    # turma (1) -> matricula (N), vertical
    tb = 20 + HEAD + ROW * 6
    rels.append(((500, tb), (500, 280), "v"))

    for (x1, y1), (x2, y2), _ in rels:
        p.append(line(x1, y1, x2, y2))
        L = ((x2 - x1) ** 2 + (y2 - y1) ** 2) ** 0.5
        dx, dy = (x2 - x1) / L, (y2 - y1) / L
        p.append(one(x1, y1, dx, dy))          # lado "um" (pai)
        p.append(many(x2, y2, -dx, -dy))       # lado "muitos" (filho)

    for nome, (x, y, cols) in tabelas.items():
        h = HEAD + ROW * len(cols)
        p.append(f"<rect x='{x}' y='{y}' width='{TW}' height='{h}' fill='white' stroke='{INK}' stroke-width='1.4' rx='3'/>")
        p.append(f"<rect x='{x}' y='{y}' width='{TW}' height='{HEAD}' fill='#1e3a8a' rx='3'/>")
        p.append(text(x + TW / 2, y + 19, nome, 13, "middle", "700", fill="white"))
        for i, (k, c, t) in enumerate(cols):
            ry = y + HEAD + ROW * i
            if i % 2:
                p.append(f"<rect x='{x + 1}' y='{ry}' width='{TW - 2}' height='{ROW}' fill='#f3f4f6'/>")
            color = {"PK": "#b45309", "FK": "#1d4ed8", "UK": "#047857"}.get(k, MUTED)
            if k:
                p.append(text(x + 8, ry + 15, k, 10, weight="700", fill=color))
            p.append(text(x + 36, ry + 15, c, 12, weight="600" if k == "PK" else "normal"))
            p.append(text(x + TW - 8, ry + 15, t, 11, "end", fill=MUTED))

    lx, ly = 20, 455
    p.append(text(lx, ly, "PK chave primária", 11, fill="#b45309", weight="600"))
    p.append(text(lx + 130, ly, "FK chave estrangeira", 11, fill="#1d4ed8", weight="600"))
    p.append(text(lx + 280, ly, "UK UNIQUE", 11, fill="#047857", weight="600"))
    p.append(line(lx + 380, ly - 4, lx + 410, ly - 4))
    p.append(one(lx + 380, ly - 4, 1, 0))
    p.append(text(lx + 418, ly, "exatamente um", 11, fill=MUTED))
    p.append(line(lx + 520, ly - 4, lx + 555, ly - 4))
    p.append(many(lx + 555, ly - 4, -1, 0))
    p.append(text(lx + 563, ly, "zero ou muitos", 11, fill=MUTED))
    p.append(text(980, ly, "Tipos do SQLite3; versão SQL Server na seção 3.4", 11, "end", fill=MUTED, italic=True))

    svg = (f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {W} {H}' width='{W}' height='{H}'>"
           f"<rect width='{W}' height='{H}' fill='white'/>" + "".join(p) + "</svg>")
    (OUT / "modelo_logico.svg").write_text(svg, encoding="utf-8")


if __name__ == "__main__":
    conceitual()
    logico()
    print("SVGs gerados em", OUT)
