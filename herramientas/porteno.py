#!/usr/bin/env python3
"""Genera juego/porteno/: murales propios, rayados, ropa, hoja de palmera y texturas de muro.
uso: porteno.py <texturas CC0 de Poly Haven> <salida>"""
import sys, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
T, O = sys.argv[1:3]
random.seed(1959); rs = np.random.RandomState(1959)
Q = 3
def cat(p, n=14, cerrado=True):
    r = []; k = len(p)
    for i in range(k if cerrado else k - 1):
        a, b, c, d = [p[(i + j) % k] if cerrado else p[min(max(i + j, 0), k - 1)] for j in (-1, 0, 1, 2)]
        for s in range(n):
            t = s / n
            r.append(tuple(.5 * ((2 * b[m]) + (-a[m] + c[m]) * t + (2 * a[m] - 5 * b[m] + 4 * c[m] - d[m]) * t * t + (-a[m] + 3 * b[m] - 3 * c[m] + d[m]) * t ** 3) for m in (0, 1)))
    return r if cerrado else r + [p[-1]]
class L:
    def __init__(s, w, h, bg): s.im = Image.new('RGBA', (w * Q, h * Q), bg); s.d = ImageDraw.Draw(s.im)
    def f(s, p, c, suave=True): s.d.polygon([(x * Q, y * Q) for x, y in (cat(p) if suave else p)], fill=c)
    def l(s, p, c, w, suave=True):
        q = [(x * Q, y * Q) for x, y in (cat(p, 14, False) if suave else p)]; s.d.line(q, fill=c, width=int(w * Q), joint='curve')
    def o(s, x, y, r, c, ry=None): ry = ry or r; s.d.ellipse([(x - r) * Q, (y - ry) * Q, (x + r) * Q, (y + ry) * Q], fill=c)
    def fin(s, w, h): return s.im.resize((w, h), Image.LANCZOS)
W, H = 512, 320
def ballena():
    c = L(W, H, '#12395c')
    for i, k in enumerate(['#17486f', '#1d5a82', '#257093', '#3a8ea6']): c.f([(-40, 60 + i * 52), (120, 40 + i * 55), (260, 78 + i * 50), (400, 44 + i * 55), (560, 70 + i * 52), (560, 420), (-40, 420)], k)
    for _ in range(60): c.o(random.randint(0, W), random.randint(0, 90), random.choice([1, 1.4, 2.2]), '#f4e6b8')
    c.o(438, 50, 25, '#f3c65a'); c.o(448, 44, 22, '#14406a')
    c.f([(40, 190), (90, 128), (190, 104), (300, 122), (380, 168), (440, 172), (482, 120), (500, 128), (492, 178), (452, 214), (360, 236), (240, 262), (110, 252)], '#0b2238')
    c.f([(46, 200), (120, 214), (220, 222), (330, 222), (300, 246), (200, 262), (100, 250)], '#e9dfc8')
    for i in range(9): c.l([(66 + i * 26, 214 + i * 1.2), (72 + i * 27, 236), (92 + i * 25, 256 - i * 2)], '#7f9aa8', 2.4)
    c.f([(180, 226), (232, 236), (250, 288), (216, 278)], '#0f2d49'); c.o(108, 188, 6, '#f3c65a'); c.o(109, 188, 2.6, '#0b2238')
    x = 128
    for k in ['#d8503c', '#f0b03f', '#3f9f8d', '#e88a5b', '#e9dfc8', '#8c5aa0', '#e05f74', '#4b86c4']:
        y = 122 - 20 * math.sin((x - 90) / 250 * math.pi) + 8; h = random.randint(24, 40)
        c.f([(x, y + 6), (x, y - h), (x + 21, y - h), (x + 21, y + 6)], k, False); c.f([(x - 3, y - h), (x + 10, y - h - 12), (x + 24, y - h)], '#402a35', False)
        c.f([(x + 6, y - h + 8), (x + 14, y - h + 8), (x + 14, y - h + 17), (x + 6, y - h + 17)], '#fbe7a4', False); x += 23
    for j in range(5):
        c.l([(i * 32 - 10, 282 + j * 11 + 5 * math.sin(i * 1.6 + j)) for i in range(18)], ['#8fd0cf', '#e9dfc8', '#3a8ea6', '#8fd0cf', '#0f2d49'][j], 3.6)
    return c
def picaflor():
    c = L(W, H, '#e8a93a')
    for i in range(26):
        a = i / 26 * math.tau; c.f([(330, 130), (330 + 620 * math.cos(a), 130 + 620 * math.sin(a)), (330 + 620 * math.cos(a + .12), 130 + 620 * math.sin(a + .12))], '#f0bd58', False)
    for x, y, s, k in [(40, 300, 1.2, '#1f6b57'), (120, 322, 1.0, '#2c8a63'), (430, 320, 1.3, '#1f6b57'), (500, 300, 1.1, '#2c8a63'), (260, 335, .9, '#17544a')]:
        for a in (-1.0, -.5, 0, .5, 1.0):
            dx, dy = math.sin(a), -math.cos(a); nx, ny = -dy, dx
            c.f([(x, y), (x + dx * 55 * s + nx * 15 * s, y + dy * 55 * s + ny * 15 * s), (x + dx * 118 * s, y + dy * 118 * s), (x + dx * 55 * s - nx * 15 * s, y + dy * 55 * s - ny * 15 * s)], k)
            c.l([(x, y), (x + dx * 105 * s, y + dy * 105 * s)], '#0f3d38', 1.8, False)
    c.l([(-10, 20), (60, 46), (120, 40), (170, 70)], '#1f6b57', 6)
    for x, y, s in [(62, 52, 1.0), (118, 46, 1.25), (166, 78, .95)]:
        c.f([(x - 9 * s, y), (x - 22 * s, y + 44 * s), (x - 24 * s, y + 80 * s), (x - 8 * s, y + 66 * s), (x, y + 84 * s), (x + 8 * s, y + 66 * s), (x + 24 * s, y + 80 * s), (x + 22 * s, y + 44 * s), (x + 9 * s, y)], '#c81f45')
        c.f([(x - 5 * s, y + 6 * s), (x - 9 * s, y + 60 * s), (x, y + 78 * s), (x + 3 * s, y + 40 * s)], '#ec5a78'); c.o(x, y, 8 * s, '#1f6b57')
    c.f([(262, 128), (300, 104), (344, 112), (392, 150), (424, 196), (452, 256), (420, 240), (384, 206), (330, 178), (282, 158)], '#0e7a78')
    c.f([(272, 140), (320, 150), (372, 190), (330, 184), (288, 164)], '#efe3c6'); c.f([(262, 134), (284, 124), (300, 150), (284, 166)], '#c81f45')
    c.l([(266, 131), (212, 124), (182, 126)], '#27303a', 3.6); c.o(281, 124, 4.6, '#12222c'); c.o(282, 122.6, 1.5, '#ffffff')
    for i, k in enumerate(['#124f6b', '#1b7f95', '#38a9a4', '#7fd0b4']):
        s = 1 - i * .17; c.f([(330, 122), (344 + 20 * s, 70 - 20 * s), (396 + 40 * s, 24 - 34 * s), (420 + 58 * s, 14 - 20 * s), (410 + 10 * s, 70), (372, 120)], k)
    for i in range(5): c.l([(350, 116), (384 + i * 11, 62 + i * 9), (424 + i * 9, 10 + i * 17)], '#0b3a4e', 1.8)
    return c
def gato():
    c = L(W, H, '#2a2350')
    c.f([(-20, 150), (140, 110), (300, 150), (560, 100), (560, 360), (-20, 360)], '#3a2d6b')
    c.o(398, 88, 58, '#f6d987'); c.o(380, 74, 10, '#e9c56e'); c.o(420, 104, 14, '#e9c56e')
    for _ in range(46): c.o(random.randint(0, W), random.randint(0, 150), random.choice([1, 1.5, 2]), '#f7efd2')
    x = -14; i = 0
    while x < W + 20:
        w = random.randint(34, 56); h = random.randint(70, 118); k = ['#c8463d', '#2f8f86', '#e2a23c', '#7a4e96', '#d9775c', '#3f6fae', '#e7dcc4'][i % 7]
        c.f([(x, 330), (x, 330 - h), (x + w, 330 - h), (x + w, 330)], k, False); c.f([(x - 4, 330 - h), (x + w + 4, 330 - h), (x + w + 4, 322 - h), (x - 4, 322 - h)], '#241d3c', False)
        for wy in range(int(330 - h + 12), 312, 26):
            for wx in range(int(x + 7), int(x + w - 12), 17): c.f([(wx, wy), (wx + 9, wy), (wx + 9, wy + 13), (wx, wy + 13)], '#ffe08a' if random.random() < .6 else '#1c2b46', False)
        x += w; i += 1
    c.f([(70, 216), (84, 152), (150, 118), (238, 122), (300, 156), (322, 204), (300, 226), (180, 230)], '#12101f')
    c.f([(74, 160), (62, 92), (96, 118), (128, 114), (158, 86), (158, 146), (140, 186), (92, 188)], '#12101f')
    c.l([(300, 210), (356, 214), (384, 190), (372, 164), (352, 170)], '#12101f', 17)
    for a in range(5): c.l([(190 + a * 22, 126 + a * 3), (182 + a * 24, 150), (190 + a * 23, 172)], '#e2784a', 5)
    c.f([(70, 100), (76, 122), (92, 124)], '#e2784a', False); c.f([(152, 96), (134, 120), (150, 126)], '#e2784a', False)
    c.l([(84, 146), (94, 152), (104, 146)], '#f6d987', 3.4); c.l([(120, 146), (130, 152), (140, 146)], '#f6d987', 3.4); c.f([(106, 158), (118, 158), (112, 165)], '#e2784a', False)
    for s in (-1, 1):
        for j in range(3): c.l([(112 + s * 14, 164 + j * 3), (112 + s * 58, 156 + j * 9)], '#cfc6e8', 1.4, False)
    return c
def cerro():
    c = L(W, H, '#58b7b4')
    for i in range(18):
        a = i / 18 * math.pi; c.f([(256, 190), (256 + 460 * math.cos(a), 190 - 460 * math.sin(a)), (256 + 460 * math.cos(a + .085), 190 - 460 * math.sin(a + .085))], '#8fd1be', False)
    c.o(256, 186, 82, '#f2b441'); c.o(256, 186, 62, '#f7d06d')
    P = ['#d5473a', '#f0a832', '#2f8f86', '#e97e4f', '#f1e4c8', '#7c4f97', '#3d74b4', '#dd5f7c', '#5fa35a']
    for fila in range(6):
        y0 = 150 + fila * 34
        for x in range(-20 + (fila % 2) * 18, W + 20, 38):
            alt = 26 * math.cos((x - 256) / 256 * 1.5) if fila < 3 else 0; y = y0 - alt * -1 - (30 if abs(x - 256) > 120 else -14) + (6 - fila) * 2 + random.randint(-5, 5)
            if fila < 2 and abs(x - 250) < 90: continue
            k = P[(fila * 5 + x // 38 * 3) % 9]; h = 52
            c.f([(x, y + h), (x, y), (x + 34, y), (x + 34, y + h)], k, False); c.f([(x - 3, y), (x + 17, y - 14), (x + 37, y)], '#4a2c36' if (x // 38 + fila) % 2 else '#7d3b32', False)
            for wx in (6, 20): c.f([(x + wx, y + 9), (x + wx + 8, y + 9), (x + wx + 8, y + 21), (x + wx, y + 21)], '#26364a', False)
    for d in (-9, 9): c.l([(120 + d, 330), (330 + d, 110)], '#2b2f3a', 4.5, False)
    for i in range(15): x = 124 + i * 14; y = 322 - i * 14.7; c.l([(x - 13, y - 4), (x + 15, y + 8)], '#5b4a3f', 3, False)
    c.f([(196, 238), (196, 172), (272, 172), (272, 238)], '#c22f2c', False); c.f([(190, 172), (204, 158), (264, 158), (278, 172)], '#f1e4c8', False); c.f([(196, 206), (272, 206), (272, 214), (196, 214)], '#f1e4c8', False)
    for wx in (203, 227, 251): c.f([(wx, 180), (wx + 15, 180), (wx + 15, 202), (wx, 202)], '#223a52', False)
    for j in range(3): c.l([(i * 32 - 10, 300 + j * 9 + 4 * math.sin(i * 1.7 + j)) for i in range(18)], ['#1c5f7c', '#f1e4c8', '#1c5f7c'][j], 4)
    return c
def luma(n, s=512): return np.asarray(Image.open(f'{T}/{n}.jpg').convert('L').resize((s, s), Image.LANCZOS)).astype(float)
A = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
muro = luma('peeling_painted_wall', 512)
for i, m in enumerate([ballena(), picaflor(), gato(), cerro()]):
    a = np.asarray(m.fin(W, H)).astype(float); t = np.roll(muro, i * 97, 1)[60:60 + H, :W]; t = t / t.mean()
    a[..., :3] = a[..., :3] * np.clip(.35 + .65 * t, .4, 1.15)[..., None] * .96 + 6
    A.paste(Image.fromarray(np.clip(a, 0, 255).astype('uint8')), (i % 2 * 512, i // 2 * 320))
# Rayados con spray
F = '/usr/share/fonts/truetype/dejavu/DejaVuSansMono-BoldOblique.ttf'
for i, (t, k, b) in enumerate([('VALPO', '#f2d23c', '#101820'), ('PUERTO', '#e9486e', '#f4f0e4'), ('CERRO', '#45d0c0', '#152238'), ('1536', '#f4f0e4', '#c8322c')]):
    g = Image.new('RGBA', (768, 576), (0, 0, 0, 0)); fo = ImageFont.truetype(F, 190 if len(t) < 6 else 160); x = 40
    for j, ch in enumerate(t):
        l = Image.new('RGBA', (320, 360), (0, 0, 0, 0)); d = ImageDraw.Draw(l); d.text((60, 50), ch, font=fo, fill=k, stroke_width=20, stroke_fill=b); d.text((52, 42), ch, font=fo, fill=k)
        l = l.rotate(random.uniform(-10, 10), resample=Image.BICUBIC); g.alpha_composite(l, (int(x) - 40 if x > 40 else 0, 110 + random.randint(-22, 22))); x += fo.getlength(ch) * .93
    d = ImageDraw.Draw(g)
    for _ in range(9): x = random.randint(80, 640); y = random.randint(330, 380); d.line([(x, y), (x, y + random.randint(20, 110))], fill=b, width=6)
    A.paste(g.resize((256, 192), Image.LANCZOS), (i * 256, 640))
# Hoja de palmera (512x192) y ropa blanca teñible (4 x 128x192)
p = Image.new('RGBA', (512 * Q, 192 * Q), (70, 104, 48, 0)); d = ImageDraw.Draw(p)
for i in range(86):
    t = i / 86; x = 14 + t * 470; la = 88 * math.sin(min(1, t * 1.25 + .12) * math.pi) ** .6 + 6
    for s in (-1, 1):
        q = (random.randint(62, 96), random.randint(96, 132), random.randint(38, 58), 255); xe = x + 26 + la * .35
        d.polygon([((x - 2.6) * Q, 96 * Q), ((x + 3.4) * Q, 96 * Q), (xe * Q, (96 + s * la) * Q)], fill=q)
d.line([(6 * Q, 96 * Q), (494 * Q, 96 * Q)], fill=(150, 138, 84, 255), width=4 * Q)
A.paste(p.resize((512, 192), Image.LANCZOS), (0, 832))
for i in range(4):
    r = L(128, 192, (225, 225, 225, 0)); k = '#ece9e2'; s = '#bdb9b2'
    if i == 0: r.f([(36, 12), (92, 12), (122, 58), (100, 74), (90, 60), (94, 150), (34, 150), (38, 60), (28, 74), (6, 58)], k, False); r.l([(64, 16), (66, 80), (62, 148)], s, 3)
    if i == 1: r.f([(34, 10), (94, 10), (104, 178), (72, 178), (64, 70), (56, 178), (24, 178)], k, False); r.l([(64, 14), (64, 70)], s, 3)
    if i == 2: r.f([(44, 10), (84, 10), (88, 66), (116, 172), (12, 172), (40, 66)], k, False); [r.l([(64 + a * 6, 70), (64 + a * 17, 168)], s, 3) for a in (-2, -1, 0, 1, 2)]
    if i == 3: r.f([(4, 10), (124, 10), (124, 166), (4, 158)], k, False); [r.l([(20 + a * 24, 12), (24 + a * 24, 90), (18 + a * 24, 160)], s, 5) for a in range(5)]
    A.paste(r.fin(128, 192), (512 + i * 128, 832))
# bordes sin halo: rellena el color transparente
a = np.asarray(A).copy(); m = a[..., 3] > 0; b = np.asarray(Image.fromarray(a).convert('RGBa').filter(ImageFilter.GaussianBlur(6)).convert('RGBA'))
a[~m, :3] = b[~m, :3]; Image.fromarray(a).save(f'{O}/pintura.png')
# Muros: R calamina, G tabla pintada, B estuco descascarado, A donde se perdio la pintura. Media 0.5
def norma(x, k): x = x - np.asarray(Image.fromarray(x.astype('uint8')).filter(ImageFilter.GaussianBlur(60))).astype(float); return np.clip(128 + x * k, 0, 255)
cal = np.asarray(Image.open(f'{T}/corrugated_iron_02.jpg').convert('L').crop((0, 0, 512, 512)).resize((512, 512))).astype(float)
pel = Image.open(f'{T}/peeling_painted_wall.jpg').convert('RGB').resize((512, 512), Image.LANCZOS); pr = np.asarray(pel).astype(float)
des = np.clip((38 - (pr[..., 0] - pr[..., 2])) * 9, 0, 255)
azul = np.asarray(Image.open(f'{T}/blue_plaster_weathered.jpg').convert('RGB').resize((512, 512), Image.LANCZOS)).astype(float)
gasta = np.clip((azul[..., 0] - azul[..., 1] + 26) * 7, 0, 255)
Image.fromarray(np.dstack([norma(cal, 3.6), norma(luma('blue_painted_planks'), 1.5), norma(luma('peeling_painted_wall'), 1.9), np.maximum(des, gasta * .75)]).astype('uint8')).save(f'{O}/pared_l.png')
for n, s in (('cobblestone_pavement', 1024), ('worn_asphalt', 1024)): Image.open(f'{T}/{n}.jpg').convert('RGB').resize((s, s), Image.LANCZOS).save(f'{O}/' + ('adoquin.jpg' if 'cobble' in n else 'calle.jpg'), quality=90)
