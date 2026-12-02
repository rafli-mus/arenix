"""Generator desain ARENIX (layar 02 & 03) sebagai SVG.

SVG ini bisa di-drag & drop ke Figma: tiap kotak, teks, dan ikon menjadi
layer yang bisa diedit (teks tetap teks, font Inter).

Jalankan:  python generate_svg.py
"""
from pathlib import Path
from xml.sax.saxutils import escape

OUT = Path(__file__).parent

# ---------------------------------------------------------------- token
BG = "#0A0E17"
SURFACE = "#121826"
SURFACE_HIGH = "#1A2233"
SURFACE_HIGHEST = "#222B3F"
OUTLINE = "#252F42"
ON = "#E8ECF5"
MUTED = "#8A94A8"
LIME = "#C8F53B"
LIME_CONT = "#2B3A0B"
CORAL = "#FF5370"
GOLD = "#FFC53D"
SILVER = "#B8C2D6"
BRONZE = "#E08A4F"
SUCCESS = "#34D399"
MLBB = "#3B82F6"
FONT = "Inter"

TEAM = {
    "Garuda Nusantara": ("GN", "#EF4444"),
    "Jaguar Borneo": ("JB", "#EC4899"),
    "Samudra Kraken": ("SK", "#22C55E"),
    "Kopi Senja Esports": ("KSE", "#14B8A6"),
    "Rimba Wolves": ("RW", "#F97316"),
    "Lentera Phoenix": ("LP", "#8B5CF6"),
    "Merapi Blaze": ("MB", "#EAB308"),
    "Bayu Thunder": ("BT", "#3B82F6"),
}

# Ikon Material (viewBox 24) — path disederhanakan.
ICON = {
    "back": "M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z",
    "share": "M16 5l-1.42 1.42-1.59-1.59V16h-1.98V4.83L9.42 6.42 8 5l4-4 4 4zm4 5v11c0 1.1-.9 2-2 2H6a2 2 0 0 1-2-2V10c0-1.11.89-2 2-2h3v2H6v11h12V10h-3V8h3a2 2 0 0 1 2 2z",
    "more": "M12 8a2 2 0 1 0 0-4 2 2 0 0 0 0 4zm0 2a2 2 0 1 0 0 4 2 2 0 0 0 0-4zm0 6a2 2 0 1 0 0 4 2 2 0 0 0 0-4z",
    "shield": "M12 2 4 5v6.09c0 5.05 3.41 9.76 8 10.91 4.59-1.15 8-5.86 8-10.91V5l-8-3z",
    "bolt": "M11 21h-1l1-7H7.5c-.88 0-.33-.75-.31-.78C8.48 10.94 10.42 7.54 13.01 3h1l-1 7h3.51c.4 0 .62.19.4.66C12.97 17.55 11 21 11 21z",
    "calendar": "M19 4h-1V2h-2v2H8V2H6v2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2zm0 16H5V10h14v10zm0-12H5V6h14v2zm-7 5h5v5h-5z",
    "groups": "M12 12.75c1.63 0 3.07.39 4.24.9 1.08.48 1.76 1.56 1.76 2.73V18H6v-1.61c0-1.18.68-2.26 1.76-2.73 1.17-.52 2.61-.91 4.24-.91zM4 13a2 2 0 1 0 0-4 2 2 0 0 0 0 4zm1.13 1.1A6.98 6.98 0 0 0 4 14c-.99 0-1.93.21-2.78.58A2.01 2.01 0 0 0 0 16.43V18h4.5v-1.61c0-.83.23-1.61.63-2.29zM20 13a2 2 0 1 0 0-4 2 2 0 0 0 0 4zm4 3.43c0-.81-.48-1.53-1.22-1.85A6.95 6.95 0 0 0 20 14c-.39 0-.76.04-1.13.1.4.68.63 1.46.63 2.29V18H24v-1.57zM12 6a3 3 0 1 1 0 6 3 3 0 0 1 0-6z",
    "medal": "M12 7a7 7 0 1 0 0 14 7 7 0 0 0 0-14zm0 12a5 5 0 1 1 0-10 5 5 0 0 1 0 10zm1.9-4.9.6 2.6-2.5-1.4-2.5 1.4.6-2.6-2-1.8 2.7-.2L12 9.6l1.1 2.5 2.7.2-1.9 1.8zM8 2h8l-2 4h-4z",
    "tree": "M22 11V3h-7v3H9V3H2v8h7V8h2v10h4v3h7v-8h-7v3h-2V8h2v3z",
    "gamepad": "M21.58 16.09l-1.09-7.66A3.996 3.996 0 0 0 16.53 5H7.47C5.48 5 3.79 6.46 3.51 8.43l-1.09 7.66a2.545 2.545 0 0 0 4.32 2.17L9 16h6l2.25 2.25a2.545 2.545 0 0 0 4.33-2.16zM11 11H9v2H8v-2H6v-1h2V8h1v2h2v1zm4-1a1 1 0 1 1 0-2 1 1 0 0 1 0 2zm2 3a1 1 0 1 1 0-2 1 1 0 0 1 0 2z",
    "trophy": "M19 5h-2V3H7v2H5c-1.1 0-2 .9-2 2v1c0 2.55 1.92 4.63 4.39 4.94A5.01 5.01 0 0 0 11 15.9V19H7v2h10v-2h-4v-3.1a5.01 5.01 0 0 0 3.61-2.96C19.08 12.63 21 10.55 21 8V7c0-1.1-.9-2-2-2zM5 8V7h2v3.82C5.84 10.4 5 9.3 5 8zm14 0c0 1.3-.84 2.4-2 2.82V7h2v1z",
    "replay": "M12 5V1L7 6l5 5V7c3.31 0 6 2.69 6 6s-2.69 6-6 6-6-2.69-6-6H4c0 4.42 3.58 8 8 8s8-3.58 8-8-3.58-8-8-8z",
    "notes": "M3 18h12v-2H3v2zM3 6v2h18V6H3zm0 7h18v-2H3v2z",
}


class Svg:
    def __init__(self, w, h, name):
        self.w, self.h, self.name = w, h, name
        self.parts = []

    def add(self, s):
        self.parts.append(s)

    def group(self, name, inner):
        self.add(f'<g id="{escape(name)}">{inner}</g>')

    def save(self, file):
        body = "\n".join(self.parts)
        svg = (
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" '
            f'viewBox="0 0 {self.w} {self.h}" font-family="{FONT}, sans-serif">\n'
            f'<defs>{DEFS}</defs>\n'
            f'<g id="{escape(self.name)}">\n'
            f'<rect id="background" width="{self.w}" height="{self.h}" fill="{BG}"/>\n'
            f"{body}\n</g>\n</svg>\n"
        )
        (OUT / file).write_text(svg, encoding="utf-8")
        print("ditulis", OUT / file)


DEFS = (
    '<linearGradient id="heroGrad" x1="0" y1="0" x2="1" y2="1">'
    '<stop offset="0" stop-color="#1E3A6E"/><stop offset="1" stop-color="#151E33"/></linearGradient>'
    '<clipPath id="phoneClip"><rect width="412" height="915"/></clipPath>'
)


# ---------------------------------------------------------------- helper
def rect(x, y, w, h, r=0, fill="none", stroke=None, sw=1, op=None, id=None):
    a = f' id="{escape(id)}"' if id else ""
    s = f' stroke="{stroke}" stroke-width="{sw}"' if stroke else ""
    o = f' fill-opacity="{op}"' if op is not None else ""
    return f'<rect{a} x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"{o}{s}/>'


def text(x, y, s, size=14, weight=400, fill=ON, anchor="start", ls=0, op=None, italic=False):
    extra = f' letter-spacing="{ls}"' if ls else ""
    if anchor != "start":
        extra += f' text-anchor="{anchor}"'
    if op is not None:
        extra += f' fill-opacity="{op}"'
    if italic:
        extra += ' font-style="italic"'
    return (f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" '
            f'fill="{fill}"{extra}>{escape(s)}</text>')


def icon(name, x, y, size=24, fill=ON, op=None):
    k = size / 24
    o = f' fill-opacity="{op}"' if op is not None else ""
    return (f'<g id="icon/{name}" transform="translate({x} {y}) scale({k})">'
            f'<path d="{ICON[name]}" fill="{fill}"{o}/></g>')


def tw(s, size, weight=600):
    """Perkiraan lebar teks Inter."""
    f = 0.6 if weight >= 600 else 0.56
    return len(s) * size * f


def app_bar(svg, active):
    p = [icon("back", 16, 16, 24, ON)]
    p.append(rect(56, 17, 62, 22, 8, MLBB, op=0.18))
    p.append(icon("shield", 63, 21, 14, MLBB))
    p.append(text(81, 33, "MLBB", 11, 700, MLBB))
    p.append(text(129, 34, "Piala Nusantara MLBB S…", 17, 600, ON))
    p.append(icon("share", 340, 16, 24, ON, 0.8))
    p.append(icon("more", 380, 16, 24, ON, 0.8))
    svg.group("App Bar", "".join(p))

    tabs = [("Ringkasan", 16), ("Bagan", 120), ("Jadwal", 195), ("Tim", 276)]
    widths = {"Ringkasan": 71, "Bagan": 42, "Jadwal": 49, "Tim": 25}
    t = [rect(0, 56, 412, 48, 0, BG)]
    for label, x in tabs:
        on = label == active
        if on and label != "Ringkasan":
            t.append(rect(x - 16, 56, widths[label] + 32, 47, 0, LIME, op=0.05))
        t.append(text(x, 85, label, 15, 600 if on else 500, ON if on else MUTED))
        if on:
            t.append(rect(x, 101, widths[label], 3, 1.5, LIME))
    t.append(rect(0, 103, 412, 1, 0, OUTLINE))
    svg.group("Tabs", "".join(t))


def section_title(y, label, right=None):
    s = text(21, y, label.upper(), 11, 600, MUTED, ls=1.4)
    if right:
        s += text(391, y, right, 12, 600, ON, anchor="end")
    return f'<g id="Section/{escape(label)}">{s}</g>'


def avatar(x, y, team):
    ini, c = TEAM[team]
    return (rect(x, y, 27, 27, 8, c, op=0.15) + rect(x + .5, y + .5, 26, 26, 7.5, "none", c, 1)
            + text(x + 13.5, y + 17.5, ini, 8 if len(ini) > 2 else 9, 700, c, anchor="middle"))


def chip(x, y, label, fg, bg, ico=None, h=24, size=12, pad=10):
    w = tw(label, size, 700) + pad * 2 + (18 if ico else 0)
    s = rect(x, y, w, h, h / 2, bg)
    tx = x + pad
    if ico:
        s += icon(ico, tx - 2, y + (h - 14) / 2, 14, fg)
        tx += 18
    s += text(tx, y + h / 2 + size * 0.36, label, size, 700, fg)
    return s, w


# ---------------------------------------------------------------- 02 Ringkasan
def screen_ringkasan():
    H = 1330
    svg = Svg(412, H, "02 · Ringkasan Turnamen")
    app_bar(svg, "Ringkasan")

    # Hero
    h = [rect(16.5, 120.5, 379, 254, 24, "url(#heroGrad)", MLBB, 1)]
    h[0] = h[0].replace('stroke-width="1"', 'stroke-width="1" stroke-opacity="0.45"')
    c, _ = chip(35, 139, "Berlangsung", LIME, LIME_CONT, "bolt", 34, 12, 14)
    h.append(c)
    h.append(icon("shield", 353, 139, 24, MLBB))
    h.append(text(35, 203, "Piala Nusantara MLBB Season", 24, 700, ON, ls=-0.4))
    h.append(text(35, 235, "3", 24, 700, ON))
    h.append(text(35, 260, "Mobile Legends: Bang Bang · Gugur Ganda", 14, 400, MUTED))
    h.append(icon("calendar", 36, 281, 16, MUTED))
    h.append(text(57, 295, "23 Nov 2026", 14, 600, ON))
    h.append(icon("groups", 162, 281, 17, MUTED))
    h.append(text(185, 295, "8/8 tim", 14, 600, ON))
    h.append(icon("medal", 250, 280, 17, MUTED))
    h.append(text(272, 295, "Rp5.000.000", 14, 600, ON))
    h.append(rect(35, 321, 297, 7, 3.5, SURFACE_HIGHEST))
    h.append(rect(35, 321, 178, 7, 3.5, LIME))
    h.append(text(376, 330, "60%", 14, 700, ON, anchor="end"))
    h.append(text(35, 353, "9 dari 15 match selesai", 12, 500, MUTED, ls=0.3))
    svg.group("Hero Card", "".join(h))

    # Siap dimainkan
    svg.add(section_title(408, "Siap dimainkan", "2 match"))
    for i, (code, a, b) in enumerate([
        ("LB2-1", "Kopi Senja Esports", "Rimba Wolves"),
        ("LB2-2", "Bayu Thunder", "Samudra Kraken"),
    ]):
        y = 423 + i * 132
        m = [rect(16.5, y + .5, 379, 120, 20, SURFACE if i == 0 else SURFACE_HIGH, OUTLINE)]
        m.append(text(30, y + 25, f"{code} · Lower R2 · Bo3", 11, 600, MUTED, ls=0.3))
        c, w = chip(0, 0, "Siap main", LIME, LIME_CONT, None, 24, 12, 8)
        m.append(f'<g transform="translate({382 - w} {y + 9})">{c}</g>')
        for j, t in enumerate((a, b)):
            ty = y + 43 + j * 36
            m.append(avatar(30, ty, t))
            m.append(text(68, ty + 19, t, 16, 500, ON))
        svg.group(f"Match Card/{code}", "".join(m))

    # Aturan
    svg.add(section_title(718, "Aturan"))
    rules = [
        (16, 732, "tree", "Gugur Ganda"),
        (161, 732, "gamepad", "Babak awal Bo3"),
        (16, 776, "trophy", "Grand Final Bo5"),
        (16, 820, "replay", "Bracket reset di Grand Final"),
    ]
    r = []
    for x, y, ic, label in rules:
        w = tw(label, 14, 600) * 0.93 + 50
        r.append(f'<g id="Rule/{escape(label)}">' + rect(x, y, w, 36, 10, SURFACE_HIGH)
                 + icon(ic, x + 12, y + 10, 16, LIME) + text(x + 34, y + 23, label, 14, 600, ON) + "</g>")
    svg.group("Aturan", "".join(r))

    # Keuangan
    svg.add(section_title(888, "Keuangan"))
    y0 = 902
    k = [rect(16.5, y0 + .5, 379, 250, 20, SURFACE, OUTLINE)]
    cells = [
        (32, y0 + 16, "Biaya daftar", "Rp100.000", ON),
        (214, y0 + 16, "Terkumpul", "Rp800.000", SUCCESS),
        (32, y0 + 70, "Belum dibayar", "Rp0", ON),
        (214, y0 + 70, "Kas − hadiah", "-Rp4.200.000", CORAL),
    ]
    for x, y, label, val, col in cells:
        k.append(text(x, y + 13, label, 12, 500, MUTED))
        k.append(text(x, y + 38, val, 16, 600, col))
    k.append(rect(32, y0 + 134, 348, 1, 0, OUTLINE))
    for i, (rank, amount, col) in enumerate([
        (1, "Rp2.500.000", GOLD), (2, "Rp1.500.000", SILVER), (3, "Rp1.000.000", BRONZE)
    ]):
        y = y0 + 150 + i * 32
        k.append(f'<circle cx="44" cy="{y + 12}" r="12" fill="{col}" fill-opacity="0.18"/>')
        k.append(text(44, y + 16.5, str(rank), 12, 800, col, anchor="middle"))
        k.append(text(66, y + 17, f"Juara {rank}", 14, 400, ON))
        k.append(text(380, y + 17, amount, 14, 600, ON, anchor="end"))
    svg.group("Keuangan Card", "".join(k))

    # Catatan
    svg.add(section_title(1190, "Catatan panitia"))
    n = [rect(16.5, 1204.5, 379, 96, 20, SURFACE, OUTLINE)]
    for i, line in enumerate([
        "Draft pick turnamen. Wajib hadir di Discord",
        "30 menit sebelum match. Telat 15 menit = WO.",
    ]):
        n.append(text(32, 1236 + i * 22, line, 14, 400, ON))
    svg.group("Catatan Card", "".join(n))

    svg.save("02-ringkasan-turnamen.svg")


# ---------------------------------------------------------------- 03 Bagan
BOX_W, ROW_H = 166, 27
COL_GAP = 218


def match_box(x, y, code, bo, a, b, sa=None, sb=None, state="done", gold=False):
    """a/b: (nama, pending?) ; state: done | ready | pending."""
    p = [text(x, y - 5, f"{code} · {bo}", 9, 600, MUTED, ls=0.4)]
    border = LIME if state == "ready" else (GOLD if gold else OUTLINE)
    bw = 1.5 if state == "ready" else 1
    p.append(rect(x, y, BOX_W, ROW_H * 2, 8, SURFACE))
    winner = None
    if sa is not None:
        winner = 0 if sa > sb else 1
    for i, (team, score) in enumerate(((a, sa), (b, sb))):
        ry = y + i * ROW_H
        won = winner == i
        if won:
            r = 8
            # sudut membulat hanya di sisi luar
            if i == 0:
                d = f"M{x} {ry + r}a{r} {r} 0 0 1 {r} -{r}h{BOX_W - 2 * r}a{r} {r} 0 0 1 {r} {r}v{ROW_H - r}h-{BOX_W}z"
            else:
                d = f"M{x} {ry}h{BOX_W}v{ROW_H - r}a{r} {r} 0 0 1 -{r} {r}h-{BOX_W - 2 * r}a{r} {r} 0 0 1 -{r} -{r}z"
            p.append(f'<path d="{d}" fill="{LIME}" fill-opacity="0.1"/>')
        pending = team.startswith(("Menang", "Kalah", "TBD"))
        if not pending:
            p.append(rect(x + 7, ry + 6.5, 3, 14, 1.5, TEAM[team][1]))
        lost = winner is not None and not won
        col = MUTED if (pending or lost) else ON
        p.append(text(x + (8 if pending else 17), ry + 18, team, 12 if not pending else 11,
                      700 if won else (400 if pending else 500), col, italic=pending))
        if score is not None:
            p.append(text(x + BOX_W - 8, ry + 18, str(score), 12, 700, LIME if won else MUTED, anchor="end"))
    p.append(rect(x, y + ROW_H, BOX_W, 1, 0, OUTLINE))
    p.append(rect(x + bw / 2, y + bw / 2, BOX_W - bw, ROW_H * 2 - bw, 8, "none", border, bw))
    return f'<g id="Match/{code}">' + "".join(p) + "</g>"


def connector(x1, y1, x2, y2, done=True):
    m = (x1 + x2) / 2
    col = LIME if done else OUTLINE
    if abs(y2 - y1) < 1:
        d = f"M{x1} {y1}H{x2}"
    else:
        s = 6 if y2 > y1 else -6
        d = (f"M{x1} {y1}H{m - 6}Q{m} {y1} {m} {y1 + s}"
             f"V{y2 - s}Q{m} {y2} {m + 6} {y2}H{x2}")
    return f'<path d="{d}" fill="none" stroke="{col}" stroke-width="2"/>'


def bracket(svg, ox, oy, full):
    """Gambar bagan. ox/oy = offset kiri-atas area bagan."""
    cx = lambda c: ox + c * COL_GAP
    mid = lambda y: y + ROW_H
    g = []
    # ---- Upper
    g.append(text(ox, oy, "UPPER BRACKET", 12, 700, LIME, ls=2.6))
    ry = oy + 33
    ub1 = [ry + 22 + i * 88.5 for i in range(4)]
    ub2 = [(ub1[0] + ub1[1]) / 2, (ub1[2] + ub1[3]) / 2]
    ub3 = [(ub2[0] + ub2[1]) / 2]
    g.append(text(cx(0), ry, "UPPER R1", 9.5, 600, MUTED, ls=0.6))
    g.append(text(cx(1), ry, "UPPER R2", 9.5, 600, MUTED, ls=0.6))
    if full:
        g.append(text(cx(2), ry, "UPPER FINAL", 9.5, 600, MUTED, ls=0.6))
    R1 = [("Garuda Nusantara", "Jaguar Borneo"), ("Samudra Kraken", "Kopi Senja Esports"),
          ("Rimba Wolves", "Lentera Phoenix"), ("Merapi Blaze", "Bayu Thunder")]
    for i, (a, b) in enumerate(R1):
        g.append(match_box(cx(0), ub1[i], f"UB1-{i + 1}", "Bo3", a, b, 2, 0))
        g.append(connector(cx(0) + BOX_W, mid(ub1[i]), cx(1), mid(ub2[i // 2])))
    g.append(match_box(cx(1), ub2[0], "UB2-1", "Bo3", "Garuda Nusantara", "Samudra Kraken", 2, 0))
    g.append(match_box(cx(1), ub2[1], "UB2-2", "Bo3", "Rimba Wolves", "Merapi Blaze", 0, 2))
    for i in range(2):
        g.append(connector(cx(1) + BOX_W, mid(ub2[i]), cx(2), mid(ub3[0])))
    g.append(match_box(cx(2), ub3[0], "UB3-1", "Bo3", "Garuda Nusantara", "Merapi Blaze", 2, 1))

    # ---- Lower
    ly = ub1[3] + 54 + 100
    g.append(text(ox, ly, "LOWER BRACKET", 12, 700, CORAL, ls=2.6))
    ry = ly + 33
    lb1 = [ry + 22, ry + 22 + 88.5]
    lb3 = [(lb1[0] + lb1[1]) / 2]
    for c, name in enumerate(["LOWER R1", "LOWER R2", "LOWER R3", "LOWER FINAL"]):
        if full or c < 2:
            g.append(text(cx(c), ry, name, 9.5, 600, MUTED, ls=0.6))
    g.append(match_box(cx(0), lb1[0], "LB1-1", "Bo3", "Jaguar Borneo", "Kopi Senja Esports", 1, 2))
    g.append(match_box(cx(0), lb1[1], "LB1-2", "Bo3", "Lentera Phoenix", "Bayu Thunder", 1, 2))
    for i in range(2):
        g.append(connector(cx(0) + BOX_W, mid(lb1[i]), cx(1), mid(lb1[i])))
    g.append(match_box(cx(1), lb1[0], "LB2-1", "Bo3", "Kopi Senja Esports", "Rimba Wolves", state="ready"))
    g.append(match_box(cx(1), lb1[1], "LB2-2", "Bo3", "Bayu Thunder", "Samudra Kraken", state="ready"))
    for i in range(2):
        g.append(connector(cx(1) + BOX_W, mid(lb1[i]), cx(2), mid(lb3[0]), done=False))
    g.append(match_box(cx(2), lb3[0], "LB3-1", "Bo3", "Menang LB2-1", "Menang LB2-2", state="pending"))
    g.append(connector(cx(2) + BOX_W, mid(lb3[0]), cx(3), mid(lb3[0]), done=False))
    g.append(match_box(cx(3), lb3[0], "LB4-1", "Bo3", "Merapi Blaze", "Menang LB3-1", state="pending"))

    # ---- Grand Final
    gx = cx(4)
    gy = (mid(ub3[0]) + mid(lb3[0])) / 2 - ROW_H
    if full:
        g.append(text(gx, gy - 40, "GRAND FINAL", 12, 700, GOLD, ls=2.6))
        g.append(connector(cx(2) + BOX_W, mid(ub3[0]), gx, mid(gy), done=True))
        g.append(connector(cx(3) + BOX_W, mid(lb3[0]), gx, mid(gy), done=False))
        g.append(match_box(gx, gy, "GF", "Bo5", "Garuda Nusantara", "Menang LB4-1", state="pending", gold=True))
        g.append(connector(gx + BOX_W, mid(gy), cx(5), mid(gy), done=False))
        g.append(match_box(cx(5), gy, "GF2", "Bo5", "TBD", "TBD", state="pending"))
        g.append(text(cx(5), gy + 72, "Hanya dimainkan jika juara", 10, 400, MUTED))
        g.append(text(cx(5), gy + 86, "lower bracket menang di GF", 10, 400, MUTED))
    return "".join(g)


def screen_bagan():
    svg = Svg(412, 915, "03 · Bagan (gugur ganda)")
    body = bracket(svg, 21, 139, full=True)
    svg.add(f'<g id="Bracket Canvas" clip-path="url(#phoneClip)">{body}</g>')
    app_bar(svg, "Bagan")
    hint = "Geser & cubit untuk zoom · ketuk match untuk isi skor"
    svg.group("Hint", rect(27, 875, 358, 28, 14, SURFACE_HIGH) + text(206, 893.5, hint, 12, 500, ON, anchor="middle", ls=0.3))
    svg.save("03-bagan-gugur-ganda.svg")

    # Papan penuh: seluruh bagan tanpa terpotong layar
    W = 21 + 5 * COL_GAP + BOX_W + 40
    full = Svg(W, 820, "03b · Bagan penuh (kanvas)")
    full.add(f'<g id="Bracket Canvas">{bracket(full, 21, 40, full=True)}</g>')
    full.save("03b-bagan-penuh.svg")


if __name__ == "__main__":
    screen_ringkasan()
    screen_bagan()
