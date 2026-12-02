"""Generator desain Patungan sebagai SVG (siap drag & drop ke Figma).

Tiap kotak, teks, dan ikon menjadi layer yang bisa diedit di Figma
(teks tetap teks, font Inter). Angka diambil dari data contoh aplikasi
dan dihitung dengan logika yang sama dengan lib/engine/ledger.dart.

Jalankan:  python generate_patungan.py
"""
from pathlib import Path
from xml.sax.saxutils import escape

OUT = Path(__file__).parent / 'patungan'
OUT.mkdir(exist_ok=True)

# ------------------------------------------------------------------ token
PAPER = '#F6F3EC'
CARD = '#FFFFFF'
SUBTLE = '#F1EEE6'
HIGH = '#EBE7DD'
INK = '#1A1C19'
MUTED = '#6E716B'
BORDER = '#E6E2D8'
OUTLINE = '#C9C5BA'
GREEN = '#0B8A63'
GREEN_SOFT = '#D3F2E4'
BUTTER = '#FFC94D'
WARN = '#8A6A00'
RED = '#D93A3F'
CREAM = '#F6F3EC'
FONT = 'Inter'
W, H = 390, 844

MEMBER_COLORS = ['#F08A24', '#3B82F6', '#10B981', '#EC4899',
                 '#8B5CF6', '#EAB308', '#14B8A6', '#EF4444']

CAT = {
    'food': ('Makan', '#F08A24', 'restaurant'),
    'transport': ('Transport', '#3B82F6', 'car'),
    'stay': ('Penginapan', '#8B5CF6', 'bed'),
    'groceries': ('Belanja', '#10B981', 'bag'),
    'fun': ('Hiburan', '#EC4899', 'ticket'),
    'bills': ('Tagihan', '#0EA5E9', 'notes'),
}

# Ikon Material (viewBox 24).
ICON = {
    'back': 'M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z',
    'share': 'M16 5l-1.42 1.42-1.59-1.59V16h-1.98V4.83L9.42 6.42 8 5l4-4 4 4zm4 5v11c0 1.1-.9 2-2 2H6a2 2 0 0 1-2-2V10c0-1.11.89-2 2-2h3v2H6v11h12V10h-3V8h3a2 2 0 0 1 2 2z',
    'more': 'M12 8a2 2 0 1 0 0-4 2 2 0 0 0 0 4zm0 2a2 2 0 1 0 0 4 2 2 0 0 0 0-4zm0 6a2 2 0 1 0 0 4 2 2 0 0 0 0-4z',
    'add': 'M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z',
    'remove': 'M19 13H5v-2h14v2z',
    'close': 'M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z',
    'chevron': 'M10 6 8.59 7.41 13.17 12l-4.58 4.59L10 18l6-6z',
    'check': 'M9 16.17 4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z',
    'moon': 'M12 3a9 9 0 1 0 9 9c0-.46-.04-.92-.1-1.36a5.389 5.389 0 0 1-4.4 2.26 5.403 5.403 0 0 1-3.14-9.8c-.44-.06-.9-.1-1.36-.1z',
    'swap': 'M6.99 11 3 15l3.99 4v-3H14v-2H6.99v-3zM21 9l-3.99-4v3H10v2h7.01v3L21 9z',
    'arrow': 'M12 4l-1.41 1.41L16.17 11H4v2h12.17l-5.58 5.59L12 20l8-8z',
    'calendar': 'M19 4h-1V2h-2v2H8V2H6v2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2zm0 16H5V10h14v10zm0-12H5V6h14v2zm-7 5h5v5h-5z',
    'notes': 'M3 18h12v-2H3v2zM3 6v2h18V6H3zm0 7h18v-2H3v2z',
    'restaurant': 'M11 9H9V2H7v7H5V2H3v7c0 2.12 1.66 3.84 3.75 3.97V22h2.5v-9.03C11.34 12.84 13 11.12 13 9V2h-2v7zm5-3v8h2.5v8H21V2c-2.76 0-5 2.24-5 4z',
    'car': 'M18.92 6.01C18.72 5.42 18.16 5 17.5 5h-11c-.66 0-1.21.42-1.42 1.01L3 12v8c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-1h12v1c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-8l-2.08-5.99zM6.5 16c-.83 0-1.5-.67-1.5-1.5S5.67 13 6.5 13s1.5.67 1.5 1.5S7.33 16 6.5 16zm11 0c-.83 0-1.5-.67-1.5-1.5s.67-1.5 1.5-1.5 1.5.67 1.5 1.5-.67 1.5-1.5 1.5zM5 11l1.5-4.5h11L19 11H5z',
    'bed': 'M7 13c1.66 0 3-1.34 3-3S8.66 7 7 7s-3 1.34-3 3 1.34 3 3 3zm12-6h-8v7H3V5H1v15h2v-3h18v3h2v-9c0-2.21-1.79-4-4-4z',
    'bag': 'M18 6h-2c0-2.21-1.79-4-4-4S8 3.79 8 6H6c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V8c0-1.1-.9-2-2-2zm-6-2c1.1 0 2 .9 2 2h-4c0-1.1.9-2 2-2zm6 16H6V8h2v2c0 .55.45 1 1 1s1-.45 1-1V8h4v2c0 .55.45 1 1 1s1-.45 1-1V8h2v12z',
    'ticket': 'M20 12c0-1.1.9-2 2-2V6c0-1.1-.9-2-2-2H4c-1.1 0-1.99.9-1.99 2v4c1.1 0 1.99.9 1.99 2s-.89 2-2 2v4c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2v-4c-1.1 0-2-.9-2-2zm-4.42 4.8L12 14.5l-3.58 2.3 1.08-4.12-3.29-2.69 4.24-.25L12 5.8l1.54 3.95 4.24.25-3.29 2.69 1.09 4.11z',
    'person_add': 'M15 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm-9-2V7H4v3H1v2h3v3h2v-3h3v-2H6zm9 4c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z',
    'lock': 'M18 8h-1V6c0-2.76-2.24-5-5-5S7 3.24 7 6v2H6c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V10c0-1.1-.9-2-2-2zm-6 9c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2zm3.1-9H8.9V6c0-1.71 1.39-3.1 3.1-3.1 1.71 0 3.1 1.39 3.1 3.1v2z',
}


# ------------------------------------------------------------------ data
def split_equal(total, n):
    base, rest = divmod(total, n)
    return [base + (1 if i < rest else 0) for i in range(n)]


def split_weights(total, weights):
    s = sum(weights)
    parts, rems = [], []
    for i, w in enumerate(weights):
        q, r = divmod(total * w, s)
        parts.append(q)
        rems.append((-r, i))
    for _, i in sorted(rems)[: total - sum(parts)]:
        parts[i] += 1
    return parts


MEMBERS = ['Dimas', 'Sari', 'Bima', 'Ayu']
EXPENSES = [  # (judul, nominal, pembayar, kategori, hari, dibagi, bobot)
    ('Tiket kereta PP', 1240000, 'Dimas', 'transport', 'Rabu, 26 Nov', MEMBERS, None),
    ('Homestay 2 malam', 1100000, 'Sari', 'stay', 'Kamis, 27 Nov', MEMBERS, None),
    ('Gudeg Yu Djum', 186000, 'Bima', 'food', 'Kamis, 27 Nov', MEMBERS, None),
    ('Sewa motor', 300000, 'Ayu', 'transport', 'Jumat, 28 Nov', ['Dimas', 'Sari', 'Ayu'], None),
    ('Tiket Prambanan', 200000, 'Dimas', 'fun', 'Jumat, 28 Nov', MEMBERS, None),
    ('Oleh-oleh bakpia', 245000, 'Sari', 'groceries', 'Sabtu, 29 Nov', MEMBERS, [1, 2, 1, 1]),
]
PAYMENTS = [('Bima', 'Dimas', 300000, 'Kemarin')]

paid = {m: 0 for m in MEMBERS}
used = {m: 0 for m in MEMBERS}
by_cat = {}
for title, amt, payer, cat, _, among, weights in EXPENSES:
    paid[payer] += amt
    parts = split_weights(amt, weights) if weights else split_equal(amt, len(among))
    for m, p in zip(among, parts):
        used[m] += p
    by_cat[cat] = by_cat.get(cat, 0) + amt
balance = {m: paid[m] - used[m] for m in MEMBERS}
for f, t, amt, _ in PAYMENTS:
    balance[f] += amt
    balance[t] -= amt
TOTAL = sum(e[1] for e in EXPENSES)
OUTSTANDING = sum(v for v in balance.values() if v > 0)


def settle(bal):
    cred = [[m, v] for m, v in bal.items() if v > 0]
    debt = [[m, -v] for m, v in bal.items() if v < 0]
    order = {m: i for i, m in enumerate(MEMBERS)}
    out = []
    while cred and debt:
        cred.sort(key=lambda x: (-x[1], order[x[0]]))
        debt.sort(key=lambda x: (-x[1], order[x[0]]))
        c, d = cred[0], debt[0]
        a = min(c[1], d[1])
        out.append((d[0], c[0], a))
        c[1] -= a
        d[1] -= a
        if c[1] == 0:
            cred.pop(0)
        if d[1] == 0:
            debt.pop(0)
    return out


TRANSFERS = settle(balance)


def rp(n):
    s = f'{abs(n):,}'.replace(',', '.')
    return f'{"-" if n < 0 else ""}Rp{s}'


# ------------------------------------------------------------------ svg
class Svg:
    def __init__(self, w, h, name, bg=PAPER):
        self.w, self.h, self.name = w, h, name
        self.parts = [rect(0, 0, w, h, fill=bg, id='Background')]

    def add(self, s):
        self.parts.append(s)

    def group(self, name, inner):
        self.parts.append(group(name, inner))

    def save(self, file):
        body = '\n'.join(self.parts)
        svg = (
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" '
            f'viewBox="0 0 {self.w} {self.h}" font-family="{FONT}, sans-serif">\n'
            f'<g id="{escape(self.name)}">\n{body}\n</g>\n</svg>\n'
        )
        (OUT / file).write_text(svg, encoding='utf-8')
        print('wrote', file)


def group(name, inner):
    body = '\n'.join(inner) if isinstance(inner, list) else inner
    return f'<g id="{escape(name)}">\n{body}\n</g>'


def rect(x, y, w, h, r=0, fill='none', stroke=None, sw=1, op=None, id=None):
    a = f'x="{x}" y="{y}" width="{w}" height="{h}"'
    if r:
        a += f' rx="{r}"'
    a += f' fill="{fill}"'
    if stroke:
        a += f' stroke="{stroke}" stroke-width="{sw}"'
    if op is not None:
        a += f' fill-opacity="{op}"'
    if id:
        a += f' id="{escape(id)}"'
    return f'<rect {a}/>'


def circle(cx, cy, r, fill, stroke=None, sw=1, op=None):
    a = f'cx="{cx}" cy="{cy}" r="{r}" fill="{fill}"'
    if stroke:
        a += f' stroke="{stroke}" stroke-width="{sw}"'
    if op is not None:
        a += f' fill-opacity="{op}"'
    return f'<circle {a}/>'


def text(x, y, s, size=14, weight=400, fill=INK, anchor='start', ls=0, op=None):
    a = f'x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{fill}"'
    if anchor != 'start':
        a += f' text-anchor="{anchor}"'
    if ls:
        a += f' letter-spacing="{ls}"'
    if op is not None:
        a += f' fill-opacity="{op}"'
    return f'<text {a}>{escape(s)}</text>'


def icon(name, x, y, size=24, fill=INK):
    k = size / 24
    return (f'<g id="icon/{name}" transform="translate({x} {y}) scale({k})">'
            f'<path d="{ICON[name]}" fill="{fill}"/></g>')


def tw(s, size, weight=600):
    """Perkiraan lebar teks Inter."""
    f = {400: 0.5, 500: 0.51, 600: 0.53, 700: 0.55, 800: 0.58}[weight]
    return len(s) * size * f


# ------------------------------------------------------------------ parts
def status_bar(dark=False):
    c = CREAM if dark else INK
    return group('Status bar', [
        text(28, 30, '9:41', 15, 600, c),
        rect(332, 20, 26, 12, 3.5, 'none', c, 1.2),
        rect(334.5, 22.5, 19, 7, 1.5, c),
        rect(359.5, 24, 2, 4, 1, c),
        circle(318, 27, 2.2, c), circle(311, 27, 2.2, c), circle(304, 27, 2.2, c),
    ])


def home_indicator(dark=False):
    return rect(128, 830, 134, 5, 2.5, CREAM if dark else INK, id='Home indicator')


def logo_mark(cx, cy, s, ink=CREAM, bg=GREEN):
    """Logo "p." — s = tinggi tanda dalam px."""
    k = s / 622
    ox = cx - 584 * k / 2
    oy = cy - 622 * k / 2

    def P(x, y):
        return ox + x * k, oy + y * k

    bx, by = P(216, 216)
    sx, sy = P(46, 216)
    ex, ey = P(46, 576)
    dx, dy = P(520, 368)
    return group('Logo mark', [
        f'<circle cx="{bx:.1f}" cy="{by:.1f}" r="{170 * k:.1f}" fill="none" '
        f'stroke="{ink}" stroke-width="{92 * k:.1f}"/>',
        f'<line x1="{sx:.1f}" y1="{sy:.1f}" x2="{ex:.1f}" y2="{ey:.1f}" '
        f'stroke="{ink}" stroke-width="{92 * k:.1f}" stroke-linecap="round"/>',
        circle(round(dx, 1), round(dy, 1), round(64 * k, 1), BUTTER),
    ])


def wordmark(x, y, size=26, color=INK):
    return group('Wordmark', [
        f'<text x="{x}" y="{y}" font-size="{size}" font-weight="800" fill="{color}" '
        f'letter-spacing="{-size * 0.04:.2f}">patungan<tspan fill="{BUTTER}">.</tspan></text>',
    ])


def avatar(cx, cy, name, size=36, ring=None):
    color = MEMBER_COLORS[MEMBERS.index(name) % 8] if name in MEMBERS else \
        MEMBER_COLORS[hash(name) % 8]
    parts = []
    if ring:
        parts.append(circle(cx, cy, size / 2 + 2, ring))
    parts += [circle(cx, cy, size / 2, color),
              text(cx, cy + size * 0.15, name[0], round(size * 0.42), 700, '#FFFFFF', 'middle')]
    return group(f'Avatar/{name}', parts)


def avatar_stack(x, cy, names, size=26, ring=CARD):
    step = size * 0.68
    return group('Avatar stack', [
        avatar(x + size / 2 + i * step, cy, n, size - 4, ring) for i, n in enumerate(names)
    ])


def avatar_by_color(cx, cy, letter, color, size=36, ring=None):
    parts = []
    if ring:
        parts.append(circle(cx, cy, size / 2 + 2, ring))
    parts += [circle(cx, cy, size / 2, color),
              text(cx, cy + size * 0.15, letter, round(size * 0.42), 700, '#FFFFFF', 'middle')]
    return group(f'Avatar/{letter}', parts)


def pill(x_right, cy, label, color, ico=None, bg_op=0.14):
    w = tw(label, 12, 700) + 20 + (17 if ico else 0)
    x = x_right - w
    parts = [rect(x, cy - 13, w, 26, 13, color, op=bg_op)]
    tx = x + 10
    if ico:
        parts.append(icon(ico, tx, cy - 7, 14, color))
        tx += 17
    parts.append(text(tx, cy + 4.5, label, 12, 700, color))
    return group(f'Pill/{label}', parts)


def category_icon(x, y, cat, size=44):
    _, color, ico = CAT[cat]
    s = size * 0.5
    return group(f'Category/{cat}', [
        rect(x, y, size, size, size * 0.32, color, op=0.14),
        icon(ico, x + (size - s) / 2, y + (size - s) / 2, s, color),
    ])


def emoji_tile(x, y, emoji, size=48, fill=SUBTLE):
    return group(f'Emoji tile', [
        rect(x, y, size, size, size * 0.3, fill),
        text(x + size / 2, y + size * 0.68, emoji, round(size * 0.5), 400, INK, 'middle'),
    ])


def card(x, y, w, h, r=20, name='Card'):
    return rect(x, y, w, h, r, CARD, BORDER, 1, id=name)


def divider(x1, x2, y):
    return f'<line x1="{x1}" y1="{y}" x2="{x2}" y2="{y}" stroke="{BORDER}" stroke-width="1"/>'


def fab(label, x_right=374, y=764, ico='add'):
    w = tw(label, 14, 600) + 70
    x = x_right - w
    return group(f'FAB/{label}', [
        f'<rect x="{x}" y="{y}" width="{w}" height="56" rx="20" fill="{INK}" '
        f'style="filter:drop-shadow(0 6px 8px rgba(0,0,0,.18))"/>',
        icon(ico, x + 20, y + 16, 24, CREAM),
        text(x + 52, y + 33, label, 14, 600, CREAM),
    ])


def button(x, y, w, label, h=54, fill=GREEN, fg='#FFFFFF', stroke=None, ico=None):
    parts = [rect(x, y, w, h, 16, fill, stroke, 1)]
    lw = tw(label, 14, 600) + (26 if ico else 0)
    tx = x + (w - lw) / 2
    if ico:
        parts.append(icon(ico, tx, y + h / 2 - 9, 18, fg))
        tx += 26
    parts.append(text(tx, y + h / 2 + 5, label, 14, 600, fg))
    return group(f'Button/{label}', parts)


def section_title(y, label, right=None):
    parts = [text(20, y, label, 16, 600)]
    if right:
        parts.append(text(370, y, right, 14, 600, MUTED, 'end'))
    return group(f'Section/{label}', parts)


def group_app_bar(svg, title='Liburan Jogja', emoji='🏝️'):
    svg.add(group('App bar', [
        icon('back', 16, 70),
        emoji_tile(52, 64, emoji, 36, CARD),
        text(98, 88, title, 20, 700, INK, ls=-0.3),
        icon('share', 298, 70),
        icon('more', 342, 70),
    ]))


def tabs(y, active):
    parts = [rect(0, y, W, 48, fill=PAPER), divider(0, W, y + 48)]
    for i, (label, cx) in enumerate([('Riwayat', 110), ('Saldo', 280)]):
        on = i == active
        parts.append(text(cx, y + 29, label, 14, 600, INK if on else MUTED, 'middle'))
        if on:
            w = tw(label, 14, 600)
            parts.append(rect(cx - w / 2, y + 45, w, 3, 1.5, INK))
    return group('Tabs', parts)


def group_hero(y):
    n = len(MEMBERS)
    return group('Hero', [
        rect(16, y, 358, 196, 26, INK),
        text(36, y + 32, 'Total pengeluaran', 14, 600, CREAM, op=0.65),
        avatar_stack(270, y + 26, MEMBERS, 28, INK),
        text(36, y + 76, rp(TOTAL), 34, 800, CREAM, ls=-1.2),
        text(36, y + 100, f'≈ {rp(TOTAL // n)} per orang · {len(EXPENSES)} catatan',
             12, 400, CREAM, op=0.65),
        rect(36, y + 120, 318, 42, 12, BUTTER, op=0.18),
        text(48, y + 146, f'{rp(OUTSTANDING)} belum beres · {len(TRANSFERS)} transfer lagi',
             14, 600, CREAM),
    ])


# ------------------------------------------------------------------ 01
def screen_splash():
    svg = Svg(W, H, '01 Splash', GREEN)
    svg.add(status_bar(dark=True))
    svg.add(logo_mark(195, 410, 120))
    svg.add(group('Tagline', [
        text(195, 760, 'Bagi tagihan, tanpa ribet.', 14, 500, CREAM, 'middle', op=0.75),
    ]))
    svg.add(home_indicator(dark=True))
    svg.save('01-splash.svg')


# ------------------------------------------------------------------ 02
def screen_home():
    svg = Svg(W, H, '02 Beranda')
    svg.add(status_bar())
    svg.add(group('App bar', [wordmark(20, 98), icon('moon', 342, 78, 24, MUTED)]))

    y = 128
    groups_total = 3271000 + 717000 + 156000
    svg.add(group('Summary', [
        rect(16, y, 358, 222, 28, INK),
        text(38, y + 38, 'Belum beres', 14, 600, CREAM, op=0.65),
        text(38, y + 82, rp(OUTSTANDING + 152000), 34, 800, CREAM, ls=-1.2),
        text(38, y + 108, f'{len(TRANSFERS) + 2} transfer lagi di 2 grup', 14, 400, CREAM, op=0.65),
        rect(38, y + 132, 152, 66, 16, CREAM, op=0.08),
        text(52, y + 156, 'Grup', 12, 500, CREAM, op=0.65),
        text(52, y + 182, '3', 16, 600, CREAM),
        rect(200, y + 132, 152, 66, 16, CREAM, op=0.08),
        text(214, y + 156, 'Total tercatat', 12, 500, CREAM, op=0.65),
        text(214, y + 182, f'Rp{groups_total / 1e6:.1f} jt'.replace('.', ','), 16, 600, CREAM),
    ]))

    svg.add(section_title(390, 'Grup kamu'))
    rows = [
        ('Liburan Jogja', '🏝️', MEMBERS, '4 orang · Kemarin', (f'{rp(OUTSTANDING)} belum beres', WARN, None)),
        ('Kos Melati 3B', '🏠', ['Raka', 'Nadia', 'Fajar'], '3 orang · 2 hari lalu',
         ('Rp152.000 belum beres', WARN, None)),
        ('Ngopi Jumat', '☕', ['Tio', 'Laras', 'Gilang'], '3 orang · 7 hari lalu',
         ('Lunas', GREEN, 'check')),
    ]
    colors = {'Raka': '#F08A24', 'Nadia': '#3B82F6', 'Fajar': '#10B981',
              'Tio': '#F08A24', 'Laras': '#3B82F6', 'Gilang': '#10B981'}
    y = 406
    for name, emoji, people, sub, (pl, pc, pi) in rows:
        stack = []
        for i, p in enumerate(people):
            cx = 32 + 13 + i * 17.7
            if p in MEMBERS:
                stack.append(avatar(cx, y + 80, p, 22, CARD))
            else:
                stack.append(avatar_by_color(cx, y + 80, p[0], colors[p], 22, CARD))
        svg.add(group(f'Group card/{name}', [
            card(16, y, 358, 108),
            emoji_tile(32, y + 16, emoji),
            text(94, y + 36, name, 16, 600),
            text(94, y + 56, sub, 12, 400, MUTED),
            icon('chevron', 342, y + 28, 24, MUTED),
            group('Avatar stack', stack),
            pill(358, y + 80, pl, pc, pi),
        ]))
        y += 120
    svg.add(fab('Grup baru'))
    svg.add(home_indicator())
    svg.save('02-beranda.svg')


# ------------------------------------------------------------------ 03
def screen_history():
    svg = Svg(W, H, '03 Grup · Riwayat')
    svg.add(status_bar())
    group_app_bar(svg)
    svg.add(group_hero(120))
    svg.add(tabs(328, 0))

    days = {}
    for f, t, amt, day in PAYMENTS:
        days.setdefault(day, []).append(('pay', f, t, amt))
    for e in reversed(EXPENSES):
        days.setdefault(e[4], []).append(('exp', e))

    y = 400
    for day, items in days.items():
        spent = sum(i[1][1] for i in items if i[0] == 'exp')
        svg.add(group(f'Day/{day}', [
            text(24, y, day, 14, 600, MUTED),
            text(366, y, rp(spent) if spent else '', 14, 600, MUTED, 'end'),
        ]))
        y += 12
        h = 72 * len(items)
        rows = [card(16, y, 358, h)]
        for i, it in enumerate(items):
            ry = y + i * 72
            if i:
                rows.append(divider(88, 374, ry))
            if it[0] == 'exp':
                title, amt, payer, cat, _, among, _ = it[1]
                rows.append(group(f'Expense/{title}', [
                    category_icon(30, ry + 14, cat),
                    text(88, ry + 33, title, 16, 400),
                    text(88, ry + 53, f'{payer} bayar · {"semua" if len(among) == 4 else f"{len(among)} orang"}',
                         14, 400, MUTED),
                    text(360, ry + 41, rp(amt), 14, 600, INK, 'end'),
                ]))
            else:
                _, f, t, amt = it
                rows.append(group(f'Payment/{f}-{t}', [
                    rect(30, ry + 14, 44, 44, 14, GREEN, op=0.14),
                    icon('swap', 40, ry + 24, 24, GREEN),
                    text(88, ry + 33, f'{f} → {t}', 16, 400),
                    text(88, ry + 53, 'Pelunasan', 14, 400, MUTED),
                    text(360, ry + 41, rp(amt), 14, 600, GREEN, 'end'),
                ]))
        svg.add(group(f'Card/{day}', rows))
        y += h + 30
        if y > 780:
            break
    svg.add(fab('Catat'))
    svg.add(home_indicator())
    svg.save('03-grup-riwayat.svg')


# ------------------------------------------------------------------ 04
def screen_balance():
    hgt = 1300
    svg = Svg(W, hgt, '04 Grup · Saldo')
    svg.add(status_bar())
    group_app_bar(svg)
    svg.add(group_hero(120))
    svg.add(tabs(328, 1))

    y = 408
    svg.add(section_title(y, 'Siapa transfer ke siapa', f'{len(TRANSFERS)} transfer'))
    y += 16
    for f, t, amt in TRANSFERS:
        svg.add(group(f'Transfer/{f}-{t}', [
            card(16, y, 358, 148),
            avatar(92, y + 36, f, 40),
            text(92, y + 74, f, 14, 600, INK, 'middle'),
            text(195, y + 38, rp(amt), 16, 600, INK, 'middle'),
            rect(165, y + 51, 42, 2, 1, BUTTER),
            icon('arrow', 205, y + 43, 18, BUTTER),
            avatar(298, y + 36, t, 40),
            text(298, y + 74, t, 14, 600, INK, 'middle'),
            button(28, y + 92, 334, 'Tandai lunas', 44, GREEN_SOFT, '#053D2B', ico='check'),
        ]))
        y += 158
    svg.add(text(20, y + 4, 'Sudah dihitung supaya jumlah transfernya paling sedikit.', 12, 400, MUTED))
    y += 48

    svg.add(section_title(y, 'Saldo tiap orang'))
    y += 16
    max_abs = max(abs(v) for v in balance.values())
    rows = [card(16, y, 358, 84 * len(MEMBERS))]
    for i, m in enumerate(MEMBERS):
        ry = y + i * 84
        b = balance[m]
        if i:
            rows.append(divider(72, 374, ry))
        frac = abs(b) / max_abs
        half = (346 - 72 - 2) / 2
        mid = 72 + half
        color = GREEN if b >= 0 else RED
        bar_w = half * frac
        bar_x = mid + 2 if b >= 0 else mid - bar_w
        sign = '+' if b > 0 else '−'
        rows.append(group(f'Balance/{m}', [
            avatar(48, ry + 30, m),
            text(76, ry + 28, m, 14, 600),
            text(358, ry + 28, f'{sign}{rp(abs(b))}', 14, 600, color, 'end'),
            rect(76, ry + 38, half - 4, 6, 3, HIGH),
            rect(mid + 2, ry + 38, half - 4, 6, 3, HIGH),
            rect(round(bar_x, 1), ry + 38, round(bar_w - 4, 1), 6, 3, color),
            rect(mid - 1, ry + 36, 2, 10, 0, OUTLINE),
            text(76, ry + 64, f'Bayar {rp(paid[m])} · Bagian {rp(used[m])}', 12, 400, MUTED),
        ]))
    svg.add(group('Balances', rows))
    y += 84 * len(MEMBERS) + 40

    svg.add(section_title(y, 'Habis buat apa'))
    y += 16
    cats = sorted(by_cat.items(), key=lambda kv: -kv[1])
    h = 52 + 36 * len(cats)
    parts = [card(16, y, 358, h)]
    bx = 32
    total_w = 326 - 2 * (len(cats) - 1)
    for i, (c, amt) in enumerate(cats):
        w = max(4, total_w * amt / TOTAL)
        parts.append(rect(round(bx, 1), y + 16, round(w, 1), 12, 0, CAT[c][1]))
        bx += w + 2
    for i, (c, amt) in enumerate(cats):
        ry = y + 58 + i * 36
        label, color, ico = CAT[c]
        parts.append(group(f'Category row/{label}', [
            icon(ico, 32, ry - 13, 18, color),
            text(60, ry, label, 14, 400),
            text(250, ry, f'{round(amt * 100 / TOTAL)}%', 14, 600, MUTED, 'end'),
            text(358, ry, rp(amt), 14, 600, INK, 'end'),
        ]))
    svg.add(group('Category breakdown', parts))
    y += h + 24
    svg.add(button(16, y, 358, 'Catat pembayaran lain', 48, PAPER, INK, OUTLINE, 'swap'))
    svg.h = y + 80
    svg.parts[0] = rect(0, 0, W, svg.h, fill=PAPER, id='Background')
    svg.save('04-grup-saldo.svg')


# ------------------------------------------------------------------ 05
def screen_add_expense():
    svg = Svg(W, H, '05 Catat Pengeluaran')
    svg.add(status_bar())
    svg.add(group('App bar', [icon('back', 16, 70), text(56, 89, 'Catat pengeluaran', 20, 700, ls=-0.3)]))

    y = 116
    svg.add(group('Amount card', [
        card(16, y, 358, 140, 24),
        text(36, y + 28, 'Berapa?', 14, 600, MUTED),
        text(36, y + 70, 'Rp', 22, 700, MUTED),
        text(70, y + 72, '245.000', 34, 800, ls=-1.2),
        divider(36, 354, y + 90),
        icon('notes', 36, y + 103, 22, MUTED),
        text(70, y + 119, 'Oleh-oleh bakpia', 16, 400),
    ]))

    y = 270
    chips = []
    x = 16
    for c in ['groceries', 'food', 'transport', 'stay', 'fun']:
        label, color, ico = CAT[c]
        sel = c == 'groceries'
        w = tw(label, 14, 600) + 50
        chips.append(group(f'Chip/{label}', [
            rect(x, y, w, 40, 12, color if sel else CARD, None if sel else BORDER, 1),
            icon(ico, x + 12, y + 11, 18, '#FFFFFF' if sel else color),
            text(x + 36, y + 25, label, 14, 600, '#FFFFFF' if sel else INK),
        ]))
        x += w + 8
    svg.add(group('Category chips', chips))

    y = 344
    svg.add(group('Section/Payer', [
        text(20, y, 'Siapa yang bayar?', 16, 600),
        rect(246, y - 22, 128, 34, 12, CARD, BORDER, 1),
        icon('calendar', 256, y - 14, 16, INK),
        text(280, y, 'Sabtu, 29 Nov', 13, 600),
    ]))
    x, y = 16, 362
    payers = []
    for m in MEMBERS:
        sel = m == 'Sari'
        w = tw(m, 14, 600) + 54
        payers.append(group(f'Payer/{m}', [
            rect(x, y, w, 40, 12, INK if sel else CARD, None if sel else BORDER, 1),
            avatar(x + 22, y + 20, m, 24),
            text(x + 42, y + 25, m, 14, 600, PAPER if sel else INK),
        ]))
        x += w + 8
    svg.add(group('Payer chips', payers))

    y = 432
    svg.add(text(20, y, 'Dibagi ke siapa?', 16, 600))
    y += 16
    segs = []
    for i, label in enumerate(['Rata', 'Nominal', 'Porsi']):
        sx = 16 + i * 119.3
        sel = label == 'Porsi'
        segs.append(group(f'Segment/{label}', [
            rect(round(sx, 1), y, 119.3, 42, 0, INK if sel else CARD, BORDER, 1),
            text(round(sx + 59.7, 1), y + 26, label, 14, 600, PAPER if sel else INK, 'middle'),
        ]))
    svg.add(group('Split mode', [
        '<clipPath id="seg"><rect x="16" y="448" width="358" height="42" rx="21"/></clipPath>',
        f'<g clip-path="url(#seg)">{"".join(segs)}</g>',
        rect(16, y, 358, 42, 21, 'none', BORDER, 1),
    ]))
    svg.add(text(20, y + 62, 'Atur porsi, mis. yang pesan 2 porsi bayar 2×.', 12, 400, MUTED))

    y = 526
    weights = [1, 2, 1, 1]
    parts_amt = split_weights(245000, weights)
    rows = [card(16, y, 358, 52 * 4)]
    for i, m in enumerate(MEMBERS):
        ry = y + i * 52 - 6
        if i:
            rows.append(divider(72, 374, ry + 6))
        rows.append(group(f'Participant/{m}', [
            avatar(48, ry + 32, m),
            text(76, ry + 29, m, 16, 400),
            text(76, ry + 48, rp(parts_amt[i]), 14, 400, MUTED),
            circle(266, ry + 32, 17, 'none', OUTLINE, 1),
            icon('remove', 257, ry + 23, 18),
            text(302, ry + 38, str(weights[i]), 16, 600, INK, 'middle'),
            circle(338, ry + 32, 17, 'none', OUTLINE, 1),
            icon('add', 329, ry + 23, 18),
        ]))
    svg.add(group('Participants', rows))

    svg.add(group('Bottom bar', [
        rect(0, 740, W, 104, 0, PAPER),
        divider(0, W, 740),
        text(195, 760, f'5 porsi · {rp(245000 // 5)} per porsi', 14, 600, GREEN, 'middle'),
        button(16, 772, 358, 'Simpan', 54, GREEN),
    ]))
    svg.add(home_indicator())
    svg.save('05-catat-pengeluaran.svg')


# ------------------------------------------------------------------ 06
def screen_new_group():
    svg = Svg(W, H, '06 Grup Baru')
    svg.add(status_bar())
    svg.add(group('App bar', [icon('back', 16, 70), text(56, 89, 'Grup baru', 20, 700, ls=-0.3)]))

    y = 116
    svg.add(group('Name row', [
        emoji_tile(16, y, '🌋', 56, CARD),
        rect(16, y, 56, 56, 17, 'none', BORDER, 1),
        rect(84, y + 2, 290, 52, 14, CARD, GREEN, 1.6),
        text(100, y + 33, 'Trip Bromo', 16, 600),
        rect(186, y + 16, 1.5, 22, 0, GREEN),
    ]))
    emojis = ['🏝️', '🍜', '🏠', '🎉', '⛺', '🚗', '☕', '🎮', '🎂', '🛒', '✈️', '🌋']
    tiles = []
    for i, e in enumerate(emojis):
        x = 16 + (i % 7) * 52
        ty = 186 + (i // 7) * 52
        sel = e == '🌋'
        tiles.append(group(f'Emoji/{i}', [
            rect(x, ty, 44, 44, 14, BUTTER if sel else CARD, BUTTER if sel else BORDER, 2 if sel else 1,
                 op=0.3 if sel else None),
            text(x + 22, ty + 29, e, 20, 400, INK, 'middle'),
        ]))
    svg.add(group('Emoji picker', tiles))

    y = 320
    svg.add(section_title(y, 'Anggota', '4 orang'))
    y += 16
    svg.add(group('Add member', [
        rect(16, y, 290, 52, 14, CARD, BORDER, 1),
        icon('person_add', 30, y + 14, 24, MUTED),
        text(64, y + 32, 'Tambah nama teman', 16, 400, MUTED),
        rect(318, y, 56, 52, 26, GREEN),
        icon('add', 334, y + 14, 24, '#FFFFFF'),
    ]))
    y += 68
    names = ['Kamu', 'Putri', 'Arif', 'Wulan']
    colors = MEMBER_COLORS
    rows = [card(16, y, 358, 64 * len(names))]
    for i, n in enumerate(names):
        ry = y + i * 64
        if i:
            rows.append(divider(72, 374, ry))
        rows.append(group(f'Member/{n}', [
            avatar_by_color(48, ry + 32, n[0], colors[i]),
            text(78, ry + 37, n, 16, 400),
            icon('close', 342, ry + 20, 24, MUTED),
        ]))
    svg.add(group('Members', rows))
    svg.add(group('Bottom bar', [button(16, 772, 358, 'Buat grup', 54, GREEN)]))
    svg.add(home_indicator())
    svg.save('06-grup-baru.svg')


# ------------------------------------------------------------------ 00
def foundations():
    svg = Svg(900, 640, '00 Fondasi', PAPER)
    svg.add(text(40, 64, 'Patungan — Fondasi desain', 28, 800, ls=-0.8))
    svg.add(text(40, 92, 'Kertas krem hangat, tinta gelap, hijau "uang beres", aksen kuning mentega.',
                 14, 400, MUTED))
    # logo
    svg.add(group('App icon', [
        rect(40, 124, 168, 168, 38, GREEN),
        logo_mark(124, 208, 84),
        text(40, 316, 'Ikon aplikasi', 12, 600, MUTED),
    ]))
    svg.add(group('Wordmark block', [
        rect(232, 124, 260, 80, 20, CARD, BORDER, 1),
        wordmark(256, 176, 34),
        rect(232, 212, 260, 80, 20, INK),
        wordmark(256, 264, 34, CREAM),
    ]))
    # palette
    sw = [('Paper', PAPER), ('Card', CARD), ('Ink', INK), ('Muted', MUTED), ('Border', BORDER),
          ('Green', GREEN), ('Butter', BUTTER), ('Negative', RED)]
    parts = []
    for i, (n, c) in enumerate(sw):
        x = 40 + i * 104
        parts += [rect(x, 352, 92, 72, 16, c, BORDER, 1),
                  text(x, 444, n, 13, 600), text(x, 462, c, 12, 400, MUTED)]
    svg.add(group('Palette', parts))
    # type
    svg.add(group('Type', [
        text(40, 520, 'Rp3.271.000', 34, 800, ls=-1.2),
        text(300, 520, 'Display · Inter Extra Bold 34', 12, 400, MUTED),
        text(40, 556, 'Liburan Jogja', 20, 700, ls=-0.3),
        text(300, 556, 'Heading · Inter Bold 20', 12, 400, MUTED),
        text(40, 586, 'Siapa transfer ke siapa', 16, 600),
        text(300, 586, 'Title · Inter Semi Bold 16', 12, 400, MUTED),
        text(40, 612, 'Dimas bayar · semua', 14, 400, MUTED),
        text(300, 612, 'Body · Inter Regular 14', 12, 400, MUTED),
    ]))
    # sample components
    svg.add(group('Components', [
        pill(860, 140, 'Rp775.000 belum beres', WARN),
        pill(860, 176, 'Lunas', GREEN, 'check'),
        avatar(560, 230, 'Dimas'), avatar(604, 230, 'Sari'), avatar(648, 230, 'Bima'), avatar(692, 230, 'Ayu'),
        category_icon(560, 268, 'food'), category_icon(612, 268, 'transport'), category_icon(664, 268, 'stay'),
        category_icon(716, 268, 'groceries'), category_icon(768, 268, 'fun'), category_icon(820, 268, 'bills'),
    ]))
    svg.save('00-fondasi.svg')


if __name__ == '__main__':
    foundations()
    screen_splash()
    screen_home()
    screen_history()
    screen_balance()
    screen_add_expense()
    screen_new_group()
    print('Total', rp(TOTAL), 'Outstanding', rp(OUTSTANDING), 'Transfers', TRANSFERS)
