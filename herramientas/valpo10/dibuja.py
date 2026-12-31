"""Dibuja el plano desde plano.py. uso: dibuja.py <salida.png>"""
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import plano as P
K = 20; MX, MY, PIE = 100, 330, 560; w, h = 2 * P.W * K + 2 * MX, 2 * P.H * K + MY + PIE; r = np.random.default_rng(6)
F = lambda n, b=True: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf' % ('-Bold' if b else ''), n)
X = lambda x: MX + (x + P.W) * K; Y = lambda z: MY + (z + P.H) * K; caja = lambda a, b, c, d: [X(a), Y(c), X(b), Y(d)]
im = Image.new('RGB', (w, h), '#10181d'); d = ImageDraw.Draw(im)
d.rectangle(caja(-104, 104, -72, -21), fill='#8d7f69'); d.rectangle(caja(-104, 104, -21, 26), fill='#6d7378'); d.rectangle(caja(-104, 104, 26, 66), fill='#878a85'); d.rectangle(caja(-104, 104, 66, 72), fill='#1f5f78')
for a, b, c, e in ((-104, 104, -61.5, -58.5), (-104, 104, -32, -29)): d.rectangle(caja(a, b, c, e), fill='#9b8d76')
for a, b in ((-104, -20), (20, 104)): d.rectangle(caja(a, b, -3.2, .5), fill='#5b6166')
for z in (21.4, 23): d.line([X(-104), Y(z), X(104), Y(z)], fill='#4a4f53', width=5)
for x in range(-104, 104, 2): d.line([X(x), Y(21), X(x), Y(23.4)], fill='#565b5f', width=3)
for i in range(60): x = -103 + i * 3.5; d.line([X(x), Y(68.2 + (i % 3)), X(x + 1.6), Y(68.2 + (i % 3))], fill='#3b83a0', width=4)
d.rectangle(caja(-104, 104, -28, -21), fill='#4e4438')
for a, b in P.ESC:
    d.rectangle(caja(a, b, -28, -21), fill='#e6d9b8')
    for i in range(1, 14): d.line([X(a), Y(-28 + i / 2), X(b), Y(-28 + i / 2)], fill='#a4936c', width=3)
# sombras
s = Image.new('L', (w, h), 0); q = ImageDraw.Draw(s)
for a, b, c, e, al, t in P.solidos(): k = min(al, 9) * .28; q.polygon([(X(a), Y(c)), (X(b), Y(c)), (X(b + k), Y(c + k)), (X(b + k), Y(e + k)), (X(a + k), Y(e + k)), (X(a), Y(e))], fill=120)
im.paste('#0a1014', (0, 0), s.filter(ImageFilter.GaussianBlur(4))); d = ImageDraw.Draw(im)
CASA = ['#b5543f', '#3f7f8c', '#c98f3c', '#6f8f58', '#8a5a7c', '#4d6d9c', '#c0704a']; CARGA = ['#a8452f', '#2f6d8f', '#c1882c', '#4c7d59']; n = 0
for i, (a, b, c, e, al, t) in enumerate(P.OBRA):
    if t in ('casa', 'ascensor', 'trole'):
        col = {'ascensor': '#d9a441', 'trole': '#3f8f6d'}.get(t) or CASA[(i * 3 + (a > 0)) % 7]; d.rectangle(caja(a, b, c, e), fill=col, outline='#1a1410', width=5)
        if t == 'casa' and b - a > 6:
            z = (c + e) / 2; o = tuple(int(v * .82) for v in Image.new('RGB', (1, 1), col).getpixel((0, 0))); d.rectangle([X(a) + 5, Y(z), X(b) - 5, Y(e) - 5], fill=o); d.line([X(a), Y(z), X(b), Y(z)], fill='#1a1410', width=3)
    elif t == 'abierta': d.rectangle(caja(a, b, c, e), fill='#efe3c4')
    elif t == 'carga':
        d.rectangle(caja(a, b, c, e), fill=CARGA[(i + (a > 0)) % 4], outline='#15191b', width=4); L = b - a > e - c
        for v in np.arange(1, max(b - a, e - c), 1): d.line([X(a + v), Y(c) + 6, X(a + v), Y(e) - 6] if L else [X(a) + 6, Y(c + v), X(b) - 6, Y(c + v)], fill='#1d2224', width=2)
    elif t == 'muro': d.rectangle(caja(a, b, c, e), fill='#d8d2c0', outline='#15191b', width=2)
    else: d.rectangle(caja(a, b, c, e), fill='#5a4632', outline='#17120d', width=4)
for a, b, c, e, al, t in P.solidos():
    if t == 'pared': d.rectangle(caja(a, b, c, e), fill='#3a2c1f')
def texto(x, z, t, n=34, col='white', f=None, b=True):
    f = F(n, b); l = d.textbbox((0, 0), t, font=f, anchor='mm'); a = (X(x), Y(z))
    if f and col == 'white': d.rounded_rectangle([a[0] + l[0] - 14, a[1] + l[1] - 9, a[0] + l[2] + 14, a[1] + l[3] + 9], 9, fill='#10181d')
    d.text(a, t, font=f, fill=col, anchor='mm')
# rutas del equipo Arca
no = P.rejilla()[4].copy(); an = no.copy()
for _ in range(1): an[1:] |= no[:-1]; an[:-1] |= no[1:]; an[:, 1:] |= no[:, :-1]; an[:, :-1] |= no[:, 1:]
def ruta(p, q, col, ancho=11):
    L = P.camino(P.distancias(an, p)[1], q); A = np.array(L); k = np.ones(9) / 9; A = np.c_[np.convolve(np.pad(A[:, 0], 4, 'edge'), k, 'valid'), np.convolve(np.pad(A[:, 1], 4, 'edge'), k, 'valid')]
    for i in range(0, len(A) - 5, 9): d.line([(X(x), Y(z)) for x, z in A[i:i + 6]], fill=col, width=ancho, joint='curve')
B = (-P.BASE, 0); ruta(B, P.SITIOS['A'], '#ff5d4d'); ruta(B, P.SITIOS['B'], '#4fd0ff'); ruta(P.SITIOS['A'], P.SITIOS['B'], '#ffe35a')
for k, (x, z) in P.SITIOS.items():
    d.ellipse(caja(x - 4.6, x + 4.6, z - 4.6, z + 4.6), fill='#10181d', outline='#ffb347', width=12); d.text((X(x), Y(z)), k, font=F(120), fill='#ffb347', anchor='mm')
for x, t, c in ((-P.BASE, 'ARCA', '#58e0d2'), (P.BASE, 'RUPTURA', '#ff9a4d')): d.rounded_rectangle(caja(x - 6.5, x + 6.5, -3.6, 3.6), 16, fill='#10181d', outline=c, width=8); d.text((X(x), Y(-1)), 'SALIDA', font=F(30), fill='white', anchor='mm'); d.text((X(x), Y(1.2)), t, font=F(36), fill=c, anchor='mm')
for x, z, t in ((-66.5, -46.3, 'Conventillo'), (66.5, -46.3, 'Conventillo'), (-44.5, -35.5, 'Taller'), (44.5, -35.5, 'Taller'), (0, -25, 'ASCENSOR'), (-50, -4, 'Mercado'), (50, -4, 'Mercado'), (-31, 10, 'Bar'), (31, 10, 'Bar'), (0, 16.5, 'Trolebús'), (-72, 41.5, 'Bodega'), (72, 41.5, 'Bodega'), (-39.5, 36, 'Aduana'), (39.5, 36, 'Aduana'), (-88, -24.5, 'Escalera'), (88, -24.5, 'Escalera'), (-54, -24.5, 'Escalera'), (54, -24.5, 'Escalera'), (-11, -18.7, 'Escalera'), (11, -18.7, 'Escalera')): texto(x, z, t, 28)
texto(-52, -70, 'CERRO  (3,4 m más alto)', 40); texto(0, 5, 'PLAZA', 40); texto(-52, 28.3, 'PUERTO', 40); texto(52, 28.3, 'PUERTO', 40)
d.text((MX, 70), 'VALPARAÍSO GRANDE', font=F(96), fill='white'); d.text((MX, 195), '208 × 144 metros. Para bandera, maletín y sabotaje. Duelo y Carrera de armas siguen en el mapa actual.', font=F(46, False), fill='#b9c6cc')
y = Y(P.H) + 50; k = 7; x0 = w - MX - 208 * k; 
d.text((x0, y), 'Tamaño, a la misma escala', font=F(40), fill='white'); d.rectangle([x0, y + 70, x0 + 208 * k, y + 70 + 52 * k], outline='#ffb347', width=6); d.text((x0 + 24, y + 88), 'Nuevo', font=F(38), fill='#ffb347')
im = im.crop((0, 0, w, h)); d = ImageDraw.Draw(im); d.rectangle([x0, y + 70, x0 + 208 * k, y + 70 + 52 * k], fill='#10181d'); k = 2.6; d.rectangle([x0, y + 80, x0 + 208 * k, y + 80 + 144 * k], outline='#ffb347', width=6); d.text((x0 + 20, y + 94), 'Nuevo', font=F(38), fill='#ffb347')
a, b = x0 + 52 * k, y + 80 + 36 * k; d.rectangle([a, b + 20, a + 104 * k, b + 20 + 72 * k], fill='#2f6d7a', outline='#58e0d2', width=5); d.text((a + 52 * k, b + 20 + 36 * k), 'Actual', font=F(38), fill='white', anchor='mm')
M = [('#efe3c4', 'Casa abierta: se entra, para esconderse o cortar camino'), ('#b5543f', 'Casa cerrada: tapa la vista'), ('#5a4632', 'Cobertura baja: autos, cajas, muros'), ('#2f6d8f', 'Contenedores')]
for i, (c, t) in enumerate(M): d.rectangle([MX, y + 8 + i * 66, MX + 60, y + 50 + i * 66], fill=c, outline='#d8d2c0', width=3); d.text((MX + 84, y + 28 + i * 66), t, font=F(38, False), fill='white', anchor='lm')
dA, dB = (P.distancias(no, B)[0][int((z + P.H) * P.R), int((x + P.W) * P.R)] for x, z in P.SITIOS.values()); dAB = P.distancias(no, P.SITIOS['A'])[0][int((50 + P.H) * P.R), P.W * P.R]
for i, (c, t) in enumerate((('#ff5d4d', 'Salida a A: %.0f m, unos %.0f s corriendo' % (dA, dA / 11.6)), ('#4fd0ff', 'Salida a B: %.0f m, unos %.0f s' % (dB, dB / 11.6)), ('#ffe35a', 'De A a B: %.0f m, unos %.0f s' % (dAB, dAB / 11.6)))): d.line([MX, y + 312 + i * 66, MX + 60, y + 312 + i * 66], fill=c, width=12); d.text((MX + 84, y + 312 + i * 66), t, font=F(38, False), fill='white', anchor='lm')
im.resize((w // 2, h // 2), Image.LANCZOS).save(sys.argv[1]); print(im.size)
