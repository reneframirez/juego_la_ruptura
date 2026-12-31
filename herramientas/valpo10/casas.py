"""Viste el plano de Valparaiso grande: casas, interiores, contenedores, micros, escaleras, cerro de fondo.
Escribe obra.npz (para luz.py) y agrega letreros y plantas a zona7.json.   uso: MAPAS= casas.py viste <zona7.json> | casas.py malla"""
import json, os, sys, math, numpy as np
A_ = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [A_, A_ + '/../mapas08']
import plano as P
from config import carpeta
W, H, CE = P.W, P.H, P.CERRO; rng = np.random.default_rng(1536)
R = {k: [] for k in ('v', 'uv', 'c', 'w', 'emi', 'nodo')}; NOD = {}; LET, VER, EST = [], [], [None]
lin = lambda h: np.array([(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)])
def tono(h, clase=2, k=.8):
    """clase 0 calamina, 1 tabla, 2 estuco: el shader elige el material segun el color, asi que se busca el color mas cercano que caiga en la clase"""
    q = lin(h) * k; q = q.mean() + (q - q.mean()) * .84; s = np.floor(np.sqrt(np.clip(q, .015, .72)) * 47); lo, hi = ((0, .39), (.41, .71), (.73, .99))[clase]
    for d in sorted(((i, j, l) for i in range(-3, 4) for j in range(-3, 4) for l in range(-3, 4)), key=lambda q: sum(x * x for x in q)):
        q = np.maximum(s + d, 0); a = (q * (.1731, .4137, .7319)).sum() % 1
        if lo < a < hi: return ((q + .5) / 47) ** 2
    return (s / 47) ** 2
def quad(p, col, tipo=0, uv=None, emi=None, peso=(0, 0, 0, 0), nodo=None):
    """p: abajo izquierda, abajo derecha, arriba derecha, arriba izquierda, vistos de frente"""
    p = np.asarray(p, float); R['v'].append(p); R['uv'].append(np.asarray(uv if uv is not None else [(0, 1), (1, 1), (1, 0), (0, 0)], float)); R['c'].append(col); R['w'].append([(tipo, q) for q in peso]); R['emi'].append(emi if emi is not None else (0, 0, 0))
    if nodo is None:
        m = p.mean(0); nodo = (EST[0] or 'C') + '_%d_%d' % (np.clip((m[0] + W) // 26, 0, 7), np.clip((m[2] + H) // 24, 0, 5))
    R['nodo'].append(NOD.setdefault(nodo, len(NOD)))
class fino:
    def __enter__(s): s.a = EST[0]; EST[0] = 'F'
    def __exit__(s, *_): EST[0] = s.a
CARAS = {'X': ((1, 0, 0), (0, 0, -1)), 'x': ((-1, 0, 0), (0, 0, 1)), 'Z': ((0, 0, 1), (1, 0, 0)), 'z': ((0, 0, -1), (-1, 0, 0)), 'Y': ((0, 1, 0), (1, 0, 0)), 'y': ((0, -1, 0), (1, 0, 0))}
def caja(x0, x1, y0, y1, z0, z1, col, tipo=0, caras='xXzZY', esc=.2, emi=None):
    c = np.array([(x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2]); m = np.array([x1 - x0, y1 - y0, z1 - z0]) / 2
    for k in caras:
        n, u = map(np.array, CARAS[k]); a = np.cross(n, u); U, A = u * m, a * m; o = c + n * m; lu, la = 2 * abs(U).sum() * esc, 2 * abs(A).sum() * esc
        quad([o - U - A, o + U - A, o + U + A, o - U + A], col[k] if isinstance(col, dict) and k in col else (col['*'] if isinstance(col, dict) else col), tipo, [(0, la), (lu, la), (lu, 0), (0, 0)], emi)
class Muro:
    """plano vertical con coordenadas (a lo largo, alto): sirve para poner ventanas, puertas y molduras en cualquier cara"""
    def __init__(s, r, cara, y0):
        x0, x1, z0, z1 = r[:4]; s.n, s.u = map(np.array, CARAS[cara]); s.L = (z1 - z0) if cara in 'xX' else (x1 - x0); s.k = cara
        s.o = np.array({'X': (x1, y0, z1), 'x': (x0, y0, z0), 'Z': (x0, y0, z1), 'z': (x1, y0, z0)}[cara], float)
    def p(s, a, y, d=0.): return s.o + s.u * a + np.array((0, y, 0)) + s.n * d
    def placa(s, a0, a1, y0, y1, d, col, tipo=0, uv=None, **k):
        L, h = a1 - a0, y1 - y0; quad([s.p(a0, y0, d), s.p(a1, y0, d), s.p(a1, y1, d), s.p(a0, y1, d)], col, tipo, uv if uv is not None else [(0, h * .2), (L * .2, h * .2), (L * .2, 0), (0, 0)], **k)
    def bulto(s, a0, a1, y0, y1, d0, d1, col, tipo=0, caras=None):
        q = np.array([s.p(a0, y0, d0), s.p(a1, y1, d1)]); lo, hi = q.min(0), q.max(0); op = {'X': 'x', 'x': 'X', 'Z': 'z', 'z': 'Z'}[s.k]; caja(lo[0], hi[0], lo[1], hi[1], lo[2], hi[2], col, tipo, caras or ('xXzZYy'.replace(op, '')))
CREMA = tono('f3ead2', 2); BLANCO = tono('f7f3e6', 2); OSC = tono('3a3430', 2); GRIS = tono('b9b4a8', 2); MAD = tono('7a5537', 1); MAD2 = tono('9a6c43', 1); FIERRO = tono('4a5257', 2, .6); CEM = lin('c9c2b4') * .75
PINTA = ['c8503c', '3f8f9c', 'e0a13c', '7fa35c', 'a8557a', '4a76b0', 'd9793f', '58a58a', 'e5c65a', 'b8433f', '6d6aa8', 'd98f8f', '4f9ab8', 'cfd6c4', 'e8b98a', '8f4f3a']
def ventana(m, a, y, w=1.25, h=1.55, marco=CREMA, rica=True):
    m.placa(a - w / 2, a + w / 2, y, y + h, .035, marco, 7, [(0, 1), (1, 1), (1, 0), (0, 0)])
    if rica:
        with fino():
            m.bulto(a - w / 2 - .12, a + w / 2 + .12, y - .11, y, 0, .17, marco); m.bulto(a - w / 2 - .12, a + w / 2 + .12, y + h, y + h + .13, 0, .13, marco)
def puerta(m, a, y, col, w=1.1, h=2.25):
    m.placa(a - w / 2, a + w / 2, y, y + h, .03, col, 0)
    with fino():
        for s in (-1, 1): m.bulto(a + s * (w / 2 + .07) - .07, a + s * (w / 2 + .07) + .07, y, y + h + .14, 0, .09, CREMA)
        m.bulto(a - w / 2, a + w / 2, y + h, y + h + .14, 0, .09, CREMA); m.bulto(a - w / 2 - .1, a + w / 2 + .1, y, y + .09, 0, .3, CEM, 5); m.placa(a - w * .32, a + w * .32, y + h * .56, y + h * .9, .045, CREMA, 7)
def toldo(m, a0, a1, y, col, v=.95):
    for i in range(max(1, round((a1 - a0) / .5))):
        n = max(1, round((a1 - a0) / .5)); b0, b1 = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n; c = col if i % 2 else BLANCO
        quad([m.p(b0, y - .42, v), m.p(b1, y - .42, v), m.p(b1, y, .03), m.p(b0, y, .03)], c); quad([m.p(b1, y - .42, v), m.p(b0, y - .42, v), m.p(b0, y, .03), m.p(b1, y, .03)], c * .8); m.placa(b0, b1, y - .62, y - .42, v, c)
def balcon(m, a0, a1, y, col):
    m.bulto(a0, a1, y - .14, y, 0, .85, CEM, 5)
    with fino():
        for q in ((a0, a1, .84, .88), (a0, a0 + .05, 0, .88), (a1 - .05, a1, 0, .88)): m.bulto(q[0], q[1], y + .92, y + .99, q[2], q[3], col)
        n = int((a1 - a0) / .32)
        for i in range(n + 1): b = a0 + .02 + (a1 - a0 - .06) * i / n; m.bulto(b, b + .025, y, y + .92, .845, .87, col, 0, {'X': 'XzZ', 'x': 'xzZ', 'Z': 'ZxX', 'z': 'zxX'}[m.k])
    for t in np.arange(a0 + .35, a1 - .3, .8):
        if rng.random() < .6: VER.append([*m.p(t, y + .02, .55).round(2).tolist(), round(rng.uniform(.5, .8), 2), int(rng.random() < .5), 0, 0, 0])
TIENDA = ['ALMACÉN', 'PANADERÍA', 'EMPORIO', 'BAZAR', 'LIBRERÍA', 'FUENTE DE SODA', 'CORDONERÍA', 'PESCADERÍA', 'BOTILLERÍA', 'PELUQUERÍA', 'FERRETERÍA', 'HOSTAL', 'DISQUERÍA', 'SASTRERÍA', 'CAFÉ', 'RELOJERÍA']; nt = [0]
def letrero(m, a, y, t, k=.0062, col='fff3da', d=.12, v=45.):
    q = m.p(a, y, d); ang = {'Z': 0., 'X': math.pi / 2, 'z': math.pi, 'x': -math.pi / 2}[m.k]; LET.append([' '.join(t) if len(t) < 16 else t, *q.round(3).tolist(), round(ang, 5), k, col, v])
def techo(x0, x1, y, z0, z1, col, rica=True):
    caja(x0 - .28, x1 + .28, y - .3, y, z0 - .28, z1 + .28, CREMA, 0, 'xXzZy'); quad([(x0 - .28, y, z1 + .28), (x1 + .28, y, z1 + .28), (x1 + .28, y, z0 - .28), (x0 - .28, y, z0 - .28)], col)
    with fino():
        caja(x0 - .32, x1 + .32, y - .09, y + .02, z0 - .32, z1 + .32, tono('d8ccb0', 2), 0, 'xXzZ')
    if rica and x1 - x0 > 7:
        q = rng.random(); a, b = rng.uniform(x0 + 2, x1 - 2), rng.uniform(z0 + 2, z1 - 2)
        if q < .4: caja(a - .7, a + .7, y + .5, y + 1.8, b - .7, b + .7, tono('5b7f95', 0)); [caja(a + i - .05, a + i + .05, y, y + .5, b + j - .05, b + j + .05, OSC, 0, 'xXzZ') for i in (-.6, .6) for j in (-.6, .6)]
        elif q < .75: caja(a - .28, a + .28, y, y + 1.3, b - .28, b + .28, tono('8c5a45', 2)); caja(a - .36, a + .36, y + 1.3, y + 1.42, b - .36, b + .36, CREMA)
        a, b = rng.uniform(x0 + 1, x1 - 1), rng.uniform(z0 + 1, z1 - 1)
        with fino(): caja(a - .02, a + .02, y, y + 2.4, b - .02, b + .02, OSC, 0, 'xXzZ'); [caja(a - l, a + l, y + 2.4 - i * .28, y + 2.43 - i * .28, b - .015, b + .015, OSC, 0, 'xXzZY') for i, l in enumerate((.35, .5, .65))]
def casa(r, g, h, caras='xXzZ', bajo=True, col=None, rica=True, tienda=True):
    x0, x1, z0, z1 = r[:4]; i = int(rng.integers(len(PINTA))) if col is None else col; cl = int(rng.choice([0, 0, 1, 2])); C1 = tono(PINTA[i], cl); C2 = tono(PINTA[(i + 5) % 16], 2) if rng.random() < .25 else C1; mar = CREMA if rng.random() < .8 else tono(PINTA[(i + 7) % 16], 2)
    n = max(1, round(h / 3.1)); fh = h / n
    for c in caras:
        m = Muro(r, c, g); L = m.L; m.placa(0, L, 0, fh, 0, C2 if n > 1 else C1)
        if n > 1: m.placa(0, L, fh, h, 0, C1)
        if bajo: m.bulto(-.07, L + .07, 0, .55, 0, .08, CEM * (.8 if cl else .95), 5)
        for a in (0, L): m.bulto(a - .06 if a == 0 else a - .16, a + .16 if a == 0 else a + .06, .55 if bajo else 0, h - .3, 0, .06, mar)
        for q in range(1, n): m.bulto(-.05, L + .05, q * fh - .08, q * fh + .08, 0, .09, mar)
        k = max(1, int((L - .9) / 2.55)); xs = [(j + .5) * L / k for j in range(k)]; negocio = bajo and tienda and L > 9 and rng.random() < .55 and h > 4
        if bajo and negocio:
            a0, a1 = L * .5 - min(4.6, L * .4), L * .5 + min(4.6, L * .4); nt[0] += 1; t = TIENDA[nt[0] % len(TIENDA)]; tc = tono(PINTA[(i + 3) % 16], 2)
            m.bulto(a0 - .1, a1 + .1, 2.62, 3.12 if fh > 2.95 else 2.95, 0, .11, tc * .6); letrero(m, (a0 + a1) / 2, 2.86, t, .0056); toldo(m, a0, a1, 2.6, tc)
            q = np.linspace(a0, a1, 4); puerta(m, (q[1] + q[2]) / 2, 0, MAD)
            for s in (0, 2): m.placa(q[s] + .15, q[s + 1] - .15, .7, 2.35, .035, CREMA, 7)
        for f in range(n):
            y = f * fh; al = min(1.55, fh - 1.25)
            if al < .6: continue
            for j, a in enumerate(xs):
                if f == 0 and bajo:
                    if negocio: continue
                    if j == k // 2: puerta(m, a, 0, tono(['6b3f2a', '2f5d62', '8c2f2a', '37512f'][int(rng.integers(4))], 1)); continue
                    if rng.random() < .16: m.placa(a - .95, a + .95, 0, 2.3, .03, tono('9aa3a5', 0)); continue
                ventana(m, a, y + (.95 if fh > 2.4 else .5), 1.2, al, mar, rica)
        if n > 1 and L > 8 and rng.random() < .5 and rica: a = xs[int(rng.integers(len(xs)))]; a = min(max(a, 2.2), L - 2.2); balcon(m, a - 1.9, a + 1.9, fh, OSC if rng.random() < .6 else mar)
        if rica:
            with fino():
                a = .32 if rng.random() < .5 else L - .32; m.bulto(a - .05, a + .05, .1, h - .3, .02, .12, FIERRO)
            if rng.random() < .3 and L > 6: a = rng.uniform(1.5, L - 1.5); VER.append([*m.p(a, h - .1, .12).round(2).tolist(), round(rng.uniform(1.4, 2.8), 2), int(rng.random() < .4), 1, round(rng.uniform(1.8, 3.4), 2), round({'Z': 0., 'X': math.pi / 2, 'z': math.pi, 'x': -math.pi / 2}[m.k], 4)])
    techo(x0, x1, g + h, z0, z1, tono(['8f4a38', '7d8588', '6f7f77', '9c5b3f'][int(rng.integers(4))], 0), rica)
    return i
NOM = {-66.5: ('CONVENTILLO', 'PENSIÓN'), -44.5: ('TALLER', 'IMPRENTA'), -50: ('MERCADO', 'ABASTOS'), -31: ('BAR INGLÉS', 'LA PICADA'), -72: ('BODEGA 1', 'BODEGA 2')}
def abierta(r, g, h):
    x0, x1, z0, z1 = r[:4]; q = P.TECHO(r); mx, mz = (x0 + x1) / 2, (z0 + z1) / 2; i = int(rng.integers(len(PINTA))); cl = 0 if h >= 7 else int(rng.integers(3)); C1 = tono(PINTA[i], cl); IN = tono(['dfe6d2', 'e9dcc0', 'cfe0e0', 'e6cfc0'][int(rng.integers(4))], 2); SOC = tono(['4f7f73', '8a4a3a', '3f6580', '7a6a3a'][int(rng.integers(4))], 1); T = .5; D = 1.6; DH = 2.75
    nom = NOM[min(NOM, key=lambda k: abs(k + abs(mx)))][int(mx > 0)]
    for c in 'xXzZ':
        m = Muro(r, c, g); L = m.L; a = L / 2; inn = Muro((x0 + T, x1 - T, z0 + T, z1 - T), {'x': 'X', 'X': 'x', 'z': 'Z', 'Z': 'z'}[c], g)   # la cara de adentro mira al reves
        inn = Muro.__new__(Muro); n2 = -m.n; inn.n = n2; inn.k = {'x': 'X', 'X': 'x', 'z': 'Z', 'Z': 'z'}[c]; inn.u = np.array(CARAS[inn.k][1]); inn.L = L - 2 * T; inn.o = m.p(L - T, 0, -T)
        for s0, s1 in ((0, a - D), (a + D, L)):
            m.placa(s0, s1, 0, q, 0, C1); m.bulto(s0 - .05 * (s0 == 0), s1 + .05 * (s1 == L), 0, .55, 0, .08, CEM * .85, 5)
            w = s1 - s0
            for j in range(max(1, int(w / 2.4))): b = s0 + (j + .5) * w / max(1, int(w / 2.4)); ventana(m, b, 1.05, 1.25, 1.5)
        m.placa(a - D, a + D, DH, q, 0, C1); jam = tono('d9cba8', 2)
        for s, k in ((-1, 1), (1, -1)):   # jambas y dintel, con el grueso del muro
            e = a + s * D; pa = [m.p(e, 0, 0), m.p(e, 0, -T), m.p(e, DH, -T), m.p(e, DH, 0)]; quad(pa if s < 0 else [pa[1], pa[0], pa[3], pa[2]], jam)
            with fino(): m.bulto(e - .13 if s < 0 else e, e if s < 0 else e + .13, 0, DH + .13, 0, .08, CREMA)
        quad([m.p(a - D, DH, -T), m.p(a + D, DH, -T), m.p(a + D, DH, 0), m.p(a - D, DH, 0)], jam)
        with fino(): m.bulto(a - D, a + D, DH, DH + .13, 0, .08, CREMA)
        toldo(m, a - 2., a + 2., DH + .62 if q > 3.6 else DH + .55, tono(PINTA[(i + 3) % 16], 2), .8)
        if q > 4: m.bulto(a - 3, a + 3, q - 1.15, q - .45, 0, .1, OSC); letrero(m, a, q - .8, nom, .008)
        for a_ in (0, L): m.bulto(a_ - .06 if a_ == 0 else a_ - .16, a_ + .16 if a_ == 0 else a_ + .06, .55, q, 0, .06, CREMA)
        b = inn.L / 2   # por dentro
        for s0, s1 in ((0, b - D), (b + D, inn.L)): inn.placa(s0, s1, 1.1, q, 0, IN); inn.placa(s0, s1, 0, 1.1, 0, SOC); inn.bulto(s0, s1, 1.06, 1.14, 0, .04, CREMA)
        inn.placa(b - D, b + D, DH, q, 0, IN)
        for s in (-1, 1):
            f = b + s * (b + D) / 2 * 1.05
            if rng.random() < .7: k = int(rng.integers(4)); u, v = (k % 2) * .5 + .006, (k // 2) * .3125 + .006; inn.placa(f - .9, f + .9, 1.45, 2.57, .03, (.6, .6, .6), 10, [(u, v + .295), (u + .488, v + .295), (u + .488, v), (u, v)])
            else:
                with fino():
                    for y in (1.35, 1.95): inn.bulto(f - 1, f + 1, y, y + .05, 0, .32, MAD); [inn.bulto(f - .9 + t * .36, f - .7 + t * .36, y + .05, y + .05 + rng.uniform(.14, .32), .06, .24, tono(PINTA[int(rng.integers(16))], 2)) for t in range(5)]
    quad([(x0 + T - .1, g + .035, z1 - T + .1), (x1 - T + .1, g + .035, z1 - T + .1), (x1 - T + .1, g + .035, z0 + T - .1), (x0 + T - .1, g + .035, z0 + T - .1)], tono('8a6a48', 1) if h < 7 else CEM * .7, 0 if h < 7 else 5, [(0, (z1 - z0) * .2), ((x1 - x0) * .2, (z1 - z0) * .2), ((x1 - x0) * .2, 0), (0, 0)])
    quad([(x0 + T, g + q - .01, z0 + T), (x1 - T, g + q - .01, z0 + T), (x1 - T, g + q - .01, z1 - T), (x0 + T, g + q - .01, z1 - T)], tono('cfc3a4', 1))
    with fino():
        for x in np.arange(x0 + 2.5, x1 - 1.5, 3.): caja(x - .09, x + .09, g + q - .24, g + q, z0 + T, z1 - T, MAD, 0, 'xXy')
    for x in (mx - 4, mx, mx + 4):
        for z in (mz - 2.6, mz + 2.6): caja(x - .65, x + .65, g + q - .34, g + q - .27, z - .16, z + .16, np.array((1., .82, .56)), 11, 'y', emi=(1., .72, .42)); caja(x - .7, x + .7, g + q - .33, g + q - .24, z - .2, z + .2, OSC, 0, 'xXzZY')
    a, b, c, d = P.puertas(r)[-1][:4]; caja(a, b, g, g + q, c, d, IN, 0, 'xXzZ')
    for k, (a, b, c, d, al) in enumerate(P.muebles(r)):
        caja(a, b, g, g + al - .07, c, d, SOC if k else MAD2, 0, 'xXzZ'); caja(a - .06, b + .06, g + al - .07, g + al, c - .06, d + .06, MAD); 
        with fino():
            for t in np.arange(a + .3, b - .2, .55): caja(t, t + .22, g + al, g + al + .24, c + .3, c + .52, tono(PINTA[int(rng.integers(16))], 2))
    casa(r, g + q, h - q, bajo=False, col=i) if h - q > 1.9 else (lambda: ([Muro(r, c, g + q).placa(0, Muro(r, c, g).L, 0, h - q, 0, C1) for c in 'xXzZ'], [letrero(Muro(r, c, g + q), Muro(r, c, g).L / 2, .62, nom, .0085) for c in 'zZxX'], techo(x0, x1, g + h, z0, z1, tono('7d8588', 0))))()
def contenedor(x0, x1, z0, z1, y0, y1, k):
    tn = ['b5452f', '2f6f94', 'd09a2c', '3f8560', '7d8a90', 'c46a2a', '35507a']; C1 = tono(tn[k % 7], 0); OS = C1 * .55; q = .07; caja(x0 + q, x1 - q, y0 + .1, y1 - .08, z0 + q, z1 - q, C1); L = x1 - x0 > z1 - z0
    for x in (x0, x1 - .14):
        for z in (z0, z1 - .14): caja(x, x + .14, y0, y1, z, z + .14, OS)
    for y, e in ((y0, .16), (y1 - .13, .13)):
        for z in (z0, z1 - .1): caja(x0, x1, y, y + e, z, z + .1, OS, 0, 'zZYy')
        for x in (x0, x1 - .1): caja(x, x + .1, y, y + e, z0, z1, OS, 0, 'xXYy')
    for c in ('xX' if L else 'zZ'):
        m = Muro((x0, x1, z0, z1), c, y0)
        with fino():
            for t in (.22, .38, .62, .78): m.bulto(m.L * t - .025, m.L * t + .025, .2, y1 - y0 - .15, -.06, .03, GRIS)
            m.bulto(m.L * .5 - .015, m.L * .5 + .015, .15, y1 - y0 - .1, -.06, .0, OS)
    if y0 < 3 and rng.random() < .6:
        m = Muro((x0 + q, x1 - q, z0 + q, z1 - q), rng.choice(list('zZ' if L else 'xX')), y0); a = rng.uniform(2, m.L - 2) if m.L > 5 else m.L / 2; i = int(rng.integers(4)); m.placa(a - 1.6, a + 1.6, .2, 2.4, .03, (.7, .7, .68), 10, [(i * .25 + .004, .81), (i * .25 + .246, .81), (i * .25 + .246, .627), (i * .25 + .004, .627)], nodo='Ropa_%d' % (int(x0 > 0) + 2))
def carga(r, k):
    x0, x1, z0, z1, h, _ = r; n = round(h / 2.7)
    for i in range(n): contenedor(x0, x1, z0, z1, i * h / n, (i + 1) * h / n, k * 3 + i * 2 + 1)
def rueda(m, a, y=.48, rr=.46):
    q = [m.p(a + rr * math.cos(t), y + rr * math.sin(t), .02) for t in np.linspace(0, 2 * math.pi, 11)[:-1]]
    for i in range(1, 9, 2): quad([q[0], q[i], q[i + 1], q[(i + 2) % 10]], tono('1c1c1e', 2, .8))
    q = [m.p(a + .2 * math.cos(t), y + .2 * math.sin(t), .035) for t in np.linspace(0, 2 * math.pi, 7)[:-1]]; quad([q[0], q[1], q[2], q[3]], GRIS); quad([q[0], q[3], q[4], q[5]], GRIS)
def micro(r, k):
    x0, x1, z0, z1, h, _ = r; b = (x0 + .1, x1 - .1, z0, z1); C1 = tono(['e8b52c', 'e8b52c', '3f8f6d', 'c8463d'][k % 4], 2); caja(b[0], b[1], .35, h - .15, z0, z1, C1, 0, 'xXzZ'); caja(b[0] + .1, b[1] - .1, h - .15, h, z0 + .15, z1 - .15, BLANCO); caja(b[0], b[1], h - .3, h - .15, z0, z1, BLANCO, 0, 'xXzZY'); caja(b[0] + .15, b[1] - .15, 0.05, .35, z0 + .2, z1 - .2, OSC, 0, 'xXzZ')
    for c in 'xX':
        m = Muro(b, c, 0); m.placa(0, m.L, .95, 1.2, .015, tono('7a2f28', 2)); n = 6
        for i in range(n): a = .35 + (m.L - .7) * (i + .5) / n; m.placa(a - .56, a + .56, 1.45, 2.5, .02, BLANCO, 7)
        rueda(m, 1.5); rueda(m, m.L - 1.6)
        with fino(): m.bulto(0, m.L, .55, .62, 0, .05, GRIS)
    for c in 'zZ':
        m = Muro(b, c, 0); m.placa(.18, m.L - .18, 1.35, 2.55, .02, BLANCO, 7); m.placa(.3, .75, .65, .88, .03, BLANCO); m.placa(m.L - .75, m.L - .3, .65, .88, .03, BLANCO); m.bulto(-.02, m.L + .02, .35, .55, 0, .12, GRIS); letrero(m, m.L / 2, 2.74, 'PLAYA ANCHA' if k % 2 else 'CERRO BARÓN', .0036, d=.05, v=28.)
def kiosco(r, g, k):
    x0, x1, z0, z1, h, _ = r; i = (k * 5 + 2) % 16; C1 = tono(PINTA[i], 1); caja(x0 + .12, x1 - .12, g, g + h - .28, z0 + .12, z1 - .12, C1, 0, 'xXzZ'); caja(x0 - .1, x1 + .1, g + h - .28, g + h - .1, z0 - .1, z1 + .1, CREMA, 0, 'xXzZYy'); caja(x0 + .1, x1 - .1, g + h - .1, g + h, z0 + .1, z1 - .1, tono('7d8588', 0))
    for c in 'xXzZ':
        m = Muro((x0 + .12, x1 - .12, z0 + .12, z1 - .12), c, g); m.placa(.25, m.L - .25, 1.15, 2.05, .03, CREMA, 7) if m.L > 1.4 else None; m.bulto(0, m.L, 0, .3, 0, .06, CEM, 5)
        with fino(): m.bulto(.15, m.L - .15, 1.0, 1.08, 0, .28, MAD)
        if m.L > 2.4: toldo(m, .15, m.L - .15, 2.34, tono(PINTA[(i + 3) % 16], 2), .5)
    letrero(Muro(r, 'Z', g), (x1 - x0) / 2, h - .19, ['DIARIOS', 'COMPLETOS', 'FLORES', 'JUGOS'][k % 4], .0034, d=.13, v=26.)
def baja(r, g, k):
    x0, x1, z0, z1, h, _ = r; t = k % 3
    if t == 0:   # cajones de fruta y madera
        L = x1 - x0 > z1 - z0; n = 2
        for i in range(n):
            a, b = ((x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n), (z0, z1)) if L else ((x0, x1), (z0 + (z1 - z0) * i / n, z0 + (z1 - z0) * (i + 1) / n)); al = h - .0 if i == 0 else h - .12; c = MAD2 if i else tono('a8804e', 1)
            caja(a[0] + .03, a[1] - .03, g, g + al, b[0] + .03, b[1] - .03, c)
            with fino():
                for y in (0, al - .13): caja(a[0], a[1], g + y, g + y + .13, b[0], b[1], MAD, 0, 'xXzZY' if y else 'xXzZ')
                for x in (a[0], a[1] - .12):
                    for z in (b[0], b[1] - .12): caja(x, x + .12, g, g + al, z, z + .12, MAD, 0, 'xXzZ')
    elif t == 1:   # jardinera
        caja(x0, x1, g, g + h, z0, z1, CEM * .9, 5, 'xXzZ'); caja(x0 - .06, x1 + .06, g + h - .16, g + h, z0 - .06, z1 + .06, CEM, 5, 'xXzZY'); quad([(x0 + .15, g + h + .005, z1 - .15), (x1 - .15, g + h + .005, z1 - .15), (x1 - .15, g + h + .005, z0 + .15), (x0 + .15, g + h + .005, z0 + .15)], tono('3a2c1f', 2)); m = Muro((x0, x1, z0, z1), 'Z', g); m.placa(0, m.L, .35, .75, .012, tono(PINTA[(k * 7) % 16], 2)); m = Muro((x0, x1, z0, z1), 'z', g); m.placa(0, m.L, .35, .75, .012, tono(PINTA[(k * 7) % 16], 2))
        for _ in range(3): VER.append([round(rng.uniform(x0 + .4, x1 - .4), 2), round(g + h - .05, 2), round(rng.uniform(z0 + .4, z1 - .4), 2), round(rng.uniform(.5, .85), 2), int(rng.random() < .6), 0, 0, 0])
    else:   # muro bajo con mosaico
        caja(x0, x1, g, g + h, z0, z1, tono('e6dcc4', 2)); caja(x0 - .05, x1 + .05, g + h - .1, g + h, z0 - .05, z1 + .05, CEM, 5, 'xXzZYy')
        for c in 'xXzZ':
            m = Muro((x0, x1, z0, z1), c, g); n = max(1, int(m.L / .4))
            for i in range(n):
                with fino(): m.placa(i * m.L / n + .03, (i + 1) * m.L / n - .03, .3, .3 + m.L / n * .9, .012, tono(PINTA[(i * 5 + k) % 16], 2))
def murales(m, a0, a1, y0, y1, k=0):
    h = y1 - y0; w = h * 1.6; n = max(1, round((a1 - a0) / w)); w = (a1 - a0) / n
    for i in range(n): q = (i + k) % 4; u, v = (q % 2) * .5 + .004, (q // 2) * .3125 + .004; m.placa(a0 + i * w, a0 + (i + 1) * w, y0, y1, .02, (.62, .62, .62), 10, [(u, v + .304), (u + .492, v + .304), (u + .492, v), (u, v)])
def piso(x0, x1, z0, z1, y, col, tipo, tapado, paso=8):
    for a in np.arange(x0, x1, paso):
        for b in np.arange(z0, z1, paso):
            c, d = min(a + paso, x1), min(b + paso, z1)
            if any(q[0] <= a and q[1] >= c and q[2] <= b and q[3] >= d for q in tapado): continue
            quad([(a, y, d), (c, y, d), (c, y, b), (a, y, b)], col, tipo)
def cable(p, q, caida, w=.035, nodo=None):
    p, q = np.array(p, float), np.array(q, float); l = np.cross(q - p, (0, 1, 0)); l *= w / 2 / np.linalg.norm(l); ant = p; C = tono('1a1d20', 2); u = np.array((0, w / 2, 0))
    for i in range(1, 6):
        t = i / 5; x = p + (q - p) * t - np.array((0, caida * 4 * t * (1 - t), 0)); quad([ant - u, x - u, x + u, ant + u], C); quad([x - u, ant - u, ant + u, x + u], C); quad([ant - l, x - l, x + l, ant + l], C); quad([x - l, ant - l, ant + l, x + l], C); ant = x
def poste(x, z, g, alto=8.2):
    caja(x - .12, x + .12, g, g + alto, z - .12, z + .12, tono('6a5645', 1)); 
    for y in (.3, .9): caja(x - .06, x + .06, g + alto - y - .06, g + alto - y + .06, z - .9, z + .9, MAD)
    with fino(): caja(x - .25, x + .25, g + alto - 2.1, g + alto - 1.4, z + .12, z + .6, GRIS)
    return np.array((x, g + alto - .2, z))
def ropa(p, q, nodo):
    p, q = np.array(p, float), np.array(q, float); cable(p, q, .35, .025); L = np.linalg.norm(q - p); t = .8 / L; tn = ['f4f1e8', 'c94f43', '4d86b8', 'e6bb4e', '6ea98a', 'd98a9f', '3a4c66', 'e88b52']
    while t < 1 - 1.5 / L:
        k = int(rng.integers(4)); an, al = (.72, .55, .72, 1.25)[k], (.95, 1.05, 1.1, 1.)[k]; e = t + an / L; f = lambda s: p + (q - p) * s - np.array((0, .35 * 4 * s * (1 - s), 0)); a, b = f(t), f(e); dn = np.array((0, al, 0)); c = np.clip(lin(tn[int(rng.integers(8))]) * .8, .015, .72); u = .5 + k * .125 + .002; uv = [(u, .9985), (u + .121, .9985), (u + .121, .8145), (u, .8145)]
        quad([a - dn, b - dn, b, a], c, 90, uv, peso=(1, 1, 0, 0), nodo=nodo); quad([b - dn, a - dn, a, b], c, 90, [uv[1], uv[0], uv[3], uv[2]], peso=(1, 1, 0, 0), nodo=nodo); t = e + rng.uniform(.12, .75) / L
def viejo(sel, d, nombre, giro=False):
    """reusa piezas del Valparaiso original, movidas"""
    f = V6['f'][sel]
    if not len(f): return
    for k in range(0, len(f)):
        i = f[k]; p = V6['v'][i] + d; EXTRA.append((p, V6['uv'][i], V6['pinta'][i][:, :3], V6['w'][i], nombre(p.mean(0)) if callable(nombre) else nombre))
EXTRA = []; V6 = np.load(os.path.join(os.environ['MAPAS'], 'm6/ocaso/obra.npz'))
def viste(zona):
    tap = [r for r in P.OBRA if r[5] in ('casa', 'ascensor')]; ad = np.array((.66, .636, .593)); as_ = np.array((.455, .457, .447))
    piso(-W, W, -72, -28, CE, ad, 1, tap); piso(-W, W, -21, 16, 0, ad * .95, 1, tap); piso(-W, W, 16, 26, 0, as_ * .8, 8, tap); piso(-W, W, 26, 66, 0, as_, 8, [])
    E = sorted(P.ESC); x = -W; k = 0
    for a, b in E + [(W, W)]:
        m = Muro((x, a, -28, -21), 'Z', 0); quad([(x, CE, -21), (a, CE, -21), (a, CE, -28), (x, CE, -28)], ad, 1); m.placa(0, m.L, 0, CE, 0, CEM, 5); m.bulto(0, m.L, CE - .02, CE + 1.05, -.5, -.2, CEM, 5, 'zZY'); m.bulto(0, m.L, CE - .1, CE + .06, -.02, .12, CEM * .8, 5)
        murales(m, .4, m.L - .4, .25, CE - .3, k) if m.L > 5 else None; k += 1
        if b > a:
            tn = ['c94f43', 'e0a13c', '5fa06a', '3f7fb0', '8a5a9c', 'e9e4d4', 'd9793f', '3fa3a3']; n = 14
            for i in range(n):
                y0, z0 = i * CE / n, -21 - i * 7 / n; quad([(a, y0, z0), (b, y0, z0), (b, y0 + CE / n, z0), (a, y0 + CE / n, z0)], tono(tn[(i + k) % 8], 2)); quad([(a, y0 + CE / n, z0), (b, y0 + CE / n, z0), (b, y0 + CE / n, z0 - 7 / n), (a, y0 + CE / n, z0 - 7 / n)], CEM * .9, 5)
            for s, c in ((a, 'X'), (b, 'x')): m = Muro((s, s, -28, -21), c, 0); quad([m.p(0, 0), m.p(m.L, 0), m.p(m.L, CE), m.p(0, CE)], CEM, 5); [caja(s - .03, s + .03, .9 + t * CE - .03 if 0 else CE * t, CE * t + 1., -21 - 7 * t - .03, -21 - 7 * t + .03, FIERRO) for t in np.linspace(.03, .97, 6)]
        x = b
    nc = {'cosa': 0, 'carga': 0, 'micro': 0}
    for i, r in enumerate(P.OBRA):
        x0, x1, z0, z1, h, t = r; g = float(P.suelo(np.array((x0 + x1) / 2), np.array((z0 + z1) / 2)))
        if t in ('casa', 'abierta') and x1 - x0 > 6: y = g + .012 + .0009 * (i % 9); quad([(x0 - 1.1, y, z1 + 1.1), (x1 + 1.1, y, z1 + 1.1), (x1 + 1.1, y, max(z0 - 1.1, -72)), (x0 - 1.1, y, max(z0 - 1.1, -72))], CEM * .8, 5, [(0, (z1 - z0) * .2), ((x1 - x0) * .2, (z1 - z0) * .2), ((x1 - x0) * .2, 0), (0, 0)]) if not (-29 < z0 < -20) else None
        if t == 'casa':
            colg = -29 < z0 < -20; casa(r, g, h, 'xXZ' if z0 < -71 else 'xXzZ', tienda=not colg)
            if colg:   # fachada baja contra la calle del plan
                m = Muro(r, 'Z', 0); m.placa(0, m.L, 0, CE + .3, .05, tono(PINTA[i % 16], 1)); puerta(Muro((x0, x1, z0, z1 + .05), 'Z', 0), m.L * .5, 0, MAD); [ventana(Muro((x0, x1, z0, z1 + .05), 'Z', 0), a, 1.) for a in (m.L * .2, m.L * .8)]; m.bulto(0, m.L, CE - .1, CE + .3, 0, .2, CREMA)
        elif t == 'abierta': abierta(r, g, h)
        elif t == 'carga': carga(r, nc['carga']); nc['carga'] += 1
        elif t == 'cosa':
            nc['cosa'] += 1
            if z1 - z0 >= 7.5: micro(r, nc['micro']); nc['micro'] += 1
            elif h > 2: kiosco(r, g, nc['cosa'])
            else: baja(r, g, nc['cosa'])
        elif t == 'muro':
            caja(x0, x1, g, g + h, z0, z1, tono('d8cfb8', 2)); caja(x0 - .06, x1 + .06, g + h - .12, g + h + .02, z0 - .06, z1 + .06, CEM * .8, 5, 'xXzZYy')
            for c in ('zZ' if x1 - x0 > z1 - z0 else 'xX'): m = Muro(r, c, g); murales(m, .5, m.L - .5, .3, h - .35, i) if m.L > 5 else None
    # ascensor: caseta amarilla sobre el cerro y estacion abajo
    r = (-5, 5, -29, -21, 9, ''); casa(r, CE, 9, col=2, tienda=False); m = Muro((-5, 5, -29, -20.94), 'Z', 0); m.placa(0, 10, 0, CE + .4, 0, tono('e0a13c', 2)); m.bulto(0, 10, CE - .05, CE + .4, 0, .25, CREMA); m.bulto(1.6, 8.4, 2.5, 3.15, 0, .16, tono('7a2f28', 2)); letrero(m, 5, 2.83, 'ASCENSOR', .0088, d=.2, v=80.); [puerta(m, a, 0, tono('7a2f28', 1), 1.5, 2.3) for a in (3.6, 6.4)]; [ventana(m, a, .9) for a in (1.2, 8.8)]
    # trolebus original
    c = V6['v'][V6['f']].mean(1); n6 = list(V6['nombres']); no = V6['nodo']; viejo((no == n6.index('Trole')) & (abs(c[:, 0]) < 5.6) & (abs(c[:, 2] + 5.8) < 1.6) & (c[:, 1] > .03), np.array((0, 0, 22.3)), 'C_9_3')
    # linea del tren, pasos de cebra y lineas de muelle
    for z in (21.4, 23.): caja(-W, W, 0, .06, z - .05, z + .05, FIERRO, 0, 'zZY')
    for x in np.arange(-W + 1, W, 2.4): quad([(x - .13, .02, 23.7), (x + .13, .02, 23.7), (x + .13, .02, 20.7), (x - .13, .02, 20.7)], tono('5a4636', 1))
    LB = tono('f2efe4', 2)
    for x in (-88, -54, -26, -3.5, 26, 54, 88):
        for i in range(6): quad([(x - 2.6 + i * .95, .015, 20.2), (x - 2.1 + i * .95, .015, 20.2), (x - 2.1 + i * .95, .015, 16.6), (x - 2.6 + i * .95, .015, 16.6)], LB)
    for x0 in np.arange(-100, 100, 12.5): quad([(x0, .014, 29.2), (x0 + 6, .014, 29.2), (x0 + 6, .014, 29.0), (x0, .014, 29.0)], tono('e0b23c', 2))
    quad([(-W, .015, 64.6), (W, .015, 64.6), (W, .015, 64.3), (-W, .015, 64.3)], tono('e0b23c', 2))
    caja(-W, W, 0, .32, 65.75, 66.3, CEM * .8, 5, 'zZY'); quad([(-W, -3, 66.3), (W, -3, 66.3), (W, .32, 66.3), (-W, .32, 66.3)], CEM * .6, 5)
    for x in np.arange(-W + 3, W, 6.5): caja(x - .2, x + .2, .32, .85, 65.85, 66.2, tono('2a2d30', 2)); 
    for y in (.6, .85): caja(-W, W, y, y + .05, 66.0, 66.05, FIERRO, 0, 'zZY')
    for k, (x, z) in P.SITIOS.items():   # plazoleta de cada punto
        g = CE if k == 'A' else 0; cc = tono('ffb349' if k == 'A' else '46b8c8', 2); q = [np.array((x + math.cos(t) * 3.4, g + .02, z - math.sin(t) * 3.4)) for t in np.linspace(0, 2 * math.pi, 25)]
        for i in range(24): a, b = q[i], q[i + 1]; o = np.array((x, g + .02, z)); quad([a, b, o + (b - o) * .9, o + (a - o) * .9], cc)
    # bordes: calles que siguen, con casas a ambos lados
    for s in (-1, 1):
        z = -72.
        while z < 24:
            d = min(rng.uniform(8, 13), 26 - z); hh = rng.uniform(8, 13); g = CE if z < -28 else 0; r = (W, W + 9, z, z + d, hh) if s > 0 else (-W - 9, -W, z, z + d, hh); casa(r, g, hh, 'xZz' if s > 0 else 'XZz', rica=False)
            if rng.random() < .8: h2 = hh + rng.uniform(4, 8); q = (r[0] + 10 * s, r[1] + 10 * s, z - 3, z + d - 2); casa(q, g, h2, 'xZz' if s > 0 else 'XZz', bajo=False, rica=False)
            z += d
        for j, z in enumerate(np.arange(26, 66, 12.8)):
            for l in range(3): contenedor(*((W, W + 2.6) if s > 0 else (-W - 2.6, -W)), z, z + 12.4, l * 2.7, l * 2.7 + 2.65, j * 3 + l + (s > 0))
        quad([(s * W - (26 if s < 0 else 0), CE - .02, -21), (s * W + (26 if s > 0 else 0), CE - .02, -21), (s * W + (26 if s > 0 else 0), CE - .02, -72), (s * W - (26 if s < 0 else 0), CE - .02, -72)], ad, 1)
    # postes, cables y ropa
    linea = [[poste(x, z, g) for x in xs] for xs, z, g in (((-101, -79, -56, -35.5, -14.5, 14.5, 35.5, 56, 79, 101), -31.6 + 27.9, 0), ((-101, -76.5, -55.5, -35, -15, 15, 35, 55.5, 76.5, 101), -43.2, CE), ((-90, -64, -42.5, -21, 21, 42.5, 64, 90), 15.6, 0))]
    for l in linea:
        for a, b in zip(l[:-1], l[1:]):
            for dy, dz in ((0, -.8), (0, .8), (-.6, -.8), (-.6, .8), (-1.4, .1), (-1.8, .12)): cable(a + (0, dy, dz), b + (0, dy, dz), rng.uniform(.4, .8), .05 if dy < -1 else .035)
    for a, b in ((linea[1][i], linea[0][i]) for i in (1, 3, 4, 5, 6, 8)): cable(a, b, 1.2); cable(a - (0, .5, 0), b - (0, .5, 0), 1.4)
    for i, (p, q) in enumerate((((-80, 8.2, -50), (-75, 7.4, -50)), ((-58, 7.4, -47), (-53, 8.8, -53)), ((-38, 8.6, -54), (-33, 8.4, -53)), ((-63, 5.4, -10), (-58, 5.2, -9)), ((-42, 5.3, -10), (-37, 5.6, -11)), ((-66, 5.6, 8), (-61, 5.8, 9)), ((-45, 5.4, 8), (-40, 5.2, 7)), ((-78, 7.5, -37), (-73, 7.6, -36)))):
        for s in (1, -1): a, b = (p, q) if s > 0 else ((-q[0],) + q[1:], (-p[0],) + p[1:]); ropa(a, b, 'Ropa_%d' % (s < 0))
    # palmeras y lanchas originales, fondo de cerros y bahia
    pal = no == n6.index('Palmeras'); cp = np.array([(-54.6, -3.5), (-55.2, 9.5), (-54.4, 24.), (54.6, -3.5), (55.2, 10.5), (54.4, 25.)]); cual = np.argmin(((c[:, None, [0, 2]] - cp) ** 2).sum(2), 1)
    for i, (x, z, g) in enumerate(((-15.5, -2, 0), (15.5, -2, 0), (-15.5, 14, 0), (15.5, 14, 0), (-90, 21, 0), (90, 21, 0), (-13.5, -58, CE), (13.5, -58, CE), (-99, -26, CE), (99, -26, CE), (-29, 28.5, 0), (29, 28.5, 0))): k = i % 6; viejo(pal & (cual == k), np.array((x - cp[k, 0], g, z - cp[k, 1])), 'Palmeras_%d' % (x > 0))
    viejo(no == n6.index('Lanchas'), np.array((0, 0, 30.)), 'Fondo_mar')
    es = lambda *q: np.isin(no, [n6.index(k) for k in q])
    viejo(es(*['Barrio%d%s' % (i, l) for i in range(6) for l in 'OE'], 'Reloj') & (c[:, 2] < -35), np.array((0, 0, -36.)), lambda p: 'Barrio0O' if False else 'Fondo_%d' % (int((p[0] + 110) // 55)))
    viejo(es('Horizonte') & (c[:, 2] < -36), np.array((0, 0, -36.)), 'Fondo_h'); viejo(es('Muelle') & (c[:, 2] > 36.1), np.array((0, 0, 30.)), 'Fondo_mar')
    guarda(zona)
def guarda(zona):
    n = len(R['v']); v = np.array(R['v']); idx = np.arange(n * 4).reshape(-1, 4); f = np.concatenate([idx[:, [0, 1, 2]], idx[:, [0, 2, 3]]]); q = np.concatenate([np.arange(n)] * 2); V = v.reshape(-1, 3); c = np.repeat(np.array(R['c'], float).reshape(n, 3), 4, 0); uv = np.array(R['uv']).reshape(-1, 2); w = np.array(R['w'], float).reshape(-1, 2); emi = np.array(R['emi'], float)[q]; nodo = np.array(R['nodo'])[q]; pieza = q
    if EXTRA:
        b = len(V); m = len(EXTRA); V = np.concatenate([V, np.concatenate([e[0] for e in EXTRA])]); uv = np.concatenate([uv, np.concatenate([e[1] for e in EXTRA])]); c = np.concatenate([c, np.concatenate([e[2] for e in EXTRA])]); w = np.concatenate([w, np.concatenate([e[3] for e in EXTRA])]); f = np.concatenate([f, b + np.arange(m * 3).reshape(-1, 3)]); emi = np.concatenate([emi, np.zeros((m, 3))]); nodo = np.concatenate([nodo, [NOD.setdefault(e[4], len(NOD)) for e in EXTRA]]); pieza = np.concatenate([pieza, n + parches(np.array([e[0] for e in EXTRA]))])
    F = V[f]; N = np.cross(F[:, 1] - F[:, 0], F[:, 2] - F[:, 0]); l = np.linalg.norm(N, axis=1); ok = l > 1e-7; f, N, emi, nodo, pieza = f[ok], N[ok] / l[ok][:, None], emi[ok], nodo[ok], pieza[ok]
    # sin indices compartidos: cada triangulo con su normal
    V, uv, c, w = (x[f].reshape(-1, x.shape[1]) for x in (V, uv, c, w)); T = len(f); f = np.arange(T * 3).reshape(-1, 3); a = np.abs(N).argmax(1); eje = a * 2 + (N[np.arange(T), a] < 0); t = np.round(w[f[:, 0], 0]).astype(int) % 20; pinta = np.c_[np.clip(c, .004, .95), np.ones(len(c))]; b = np.c_[np.clip(c, .015, .72), np.zeros(len(c))]
    r = lambda m: np.repeat(m, 3); b[r(t == 2)] = (.03, .07, .08, 0); b[r(np.isin(t, (1, 8))), :3] *= .45; b[r(t == 7)] = (.10, .11, .12, 0); b[r(t == 11), 3] = 1.
    D = carpeta(7) + '/ocaso/'; nombres = np.array(sorted(NOD, key=NOD.get)); np.savez(D + 'obra.npz', v=V.astype(np.float32), v2=V.astype(np.float32), bis=np.zeros(T, bool), n=np.repeat(N, 3, 0).astype(np.float32), uv=uv.astype(np.float32), c=b.astype(np.float32), f=f, eje=eje, pieza=10 ** 6 + pieza, emi=emi.astype(np.float32), pinta=pinta.astype(np.float32), w=w.astype(np.float32), nodo=nodo, nombres=nombres)
    z = json.load(open(zona)); z['signs'] = LET; z['verde'] = VER; json.dump(z, open(zona, 'w'), separators=(',', ':'), ensure_ascii=False)
    fi = np.char.startswith(nombres[nodo], 'F_'); print('triangulos', T, 'finos', fi.sum(), 'fondo', np.char.startswith(nombres[nodo], 'Fondo').sum(), 'nodos', len(nombres), 'letreros', len(LET), 'plantas', len(VER))
def parches(P_):
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    N = np.cross(P_[:, 1] - P_[:, 0], P_[:, 2] - P_[:, 0]); N /= np.maximum(np.linalg.norm(N, axis=1), 1e-9)[:, None]; T = len(P_); u, inv = np.unique(np.c_[np.round(P_.reshape(-1, 3), 3), np.repeat(np.round(N, 1), 3, 0)], axis=0, return_inverse=True); h = inv.ravel().reshape(-1, 3)
    return connected_components(coo_matrix((np.ones(T * 2), (np.r_[h[:, 0], h[:, 1]], np.r_[h[:, 1], h[:, 2]])), shape=(len(u),) * 2), False)[1][h[:, 0]]
def malla():
    D = carpeta(7) + '/ocaso/'; O = D + 'bruto/'; os.makedirs(O, exist_ok=True); L = []; B = open(O + 'malla.bin', 'wb'); prueba = '--sinluz' in sys.argv; Q = np.load(D + ('obra.npz' if prueba else 'obra2.npz')); f = Q['f']; uv2 = np.zeros((len(Q['v']), 2), np.float32) + .5 if prueba else Q['uv2'].copy()
    if not prueba:
        T = np.load(D + 'luz_todo0.npy').astype(np.float32); n = len(T); i = np.clip((uv2[f].mean(1) * n).astype(int), 0, n - 1); cen = Q['v'][f].mean(1); neg = (T[i[:, 1], i[:, 0]].max(1) < .02) & ((cen[:, 1] > 9) | (abs(cen[:, 0]) > W + 5)); uv2[f[neg]] = .4 / 1024; print('sin luz', neg.sum())
    col = np.c_[np.sqrt(Q['pinta'][:, :3]), np.ones(len(uv2))]
    for k, nom in enumerate(Q['nombres']):
        F = f[Q['nodo'] == k].ravel(); A = np.c_[Q['v'], Q['n'], Q['uv'], Q['w'], col, uv2][F].astype(np.float32); r = A.round(4) + 0.; _, i0, inv = np.unique(np.ascontiguousarray(r).view(np.dtype((np.void, r.dtype.itemsize * r.shape[1]))).ravel(), return_index=True, return_inverse=True); A = A[i0]; idx = inv.ravel().reshape(-1, 3)[:, ::-1].ravel().astype(np.int32)
        L.append(dict(z=str(nom), v=len(A), i=len(idx), pos=B.tell(), carta=1)); [B.write(A[:, a:b].tobytes()) for a, b in ((0, 3), (3, 6), (6, 8), (8, 10), (10, 14))]; B.write(idx.tobytes()); B.write(A[:, 14:16].tobytes())
    json.dump(L, open(O + 'malla.json', 'w')); print(len(L), 'mallas')
def lamparas():
    """Interiores con la luz de sus seis lamparas, calculada texel por texel, y sombras de la calle algo mas claras. Va despues de luz.py todo"""
    D = carpeta(7) + '/ocaso/'; o = D + 'luz_todo0.npy'
    if not os.path.exists(o): os.rename(D + 'luz_todo.npy', o)
    T = np.load(o).astype(np.float32); C = json.load(open(carpeta(7) + '/conf.json')); sol = np.load(D + 'luz_sol.npy').astype(np.float32).mean(2)[..., None] * np.array(C['color'], np.float32) * C['fuerza']; T += np.clip(T - sol, 0, 2) * .45 + np.array((.045, .052, .064), np.float32); del sol
    Q = np.load(D + 'obra2.npz'); v, f, u, n = Q['v'].astype(float), Q['f'], Q['uv2'].astype(float) * len(T), Q['n']; c = v[f].mean(1); tot = 0; cal = np.array((1., .83, .60)); amb = np.array((.30, .27, .22))
    for r in P.OBRA:
        if r[5] != 'abierta': continue
        x0, x1, z0, z1 = r[:4]; mx, mz = (x0 + x1) / 2, (z0 + z1) / 2; g = float(P.suelo(np.array(mx), np.array(mz))); q = P.TECHO(r); a, b = np.array((x0 + .5, g, z0 + .5)), np.array((x1 - .5, g + q, z1 - .5))
        for t in np.flatnonzero(((c > a - .06) & (c < b + .02)).all(1)):
            U = u[f[t]]; M = np.c_[U, np.ones(3)]
            if abs(np.linalg.det(M)) < 1e-3: continue
            A = np.linalg.solve(M, v[f[t]]); N = n[f[t, 0]]; lo = np.floor(U.min(0) - 1).astype(int).clip(0); hi = np.ceil(U.max(0) + 1).astype(int).clip(0, len(T)); X, Y = np.meshgrid(np.arange(lo[0], hi[0]) + .5, np.arange(lo[1], hi[1]) + .5); p = np.stack([X, Y, np.ones_like(X)], -1) @ A; e = 0.
            for lx in (mx - 4, mx, mx + 4):
                for lz in (mz - 2.6, mz + 2.6): d = np.array((lx, g + q - .36, lz)) - p; k = (d ** 2).sum(-1) + .35; h = d / np.sqrt(k)[..., None]; e = e + 2.6 * (h @ N).clip(0) * (h[..., 1].clip(0) * .88 + .12) / k
            ao = 1.
            for i in range(3):
                for m in (p[..., i] - a[i], b[i] - p[..., i]):
                    if abs(N[i]) < .5: ao = ao * (1 - .42 * np.exp(-m.clip(0) / .45))
            z = T[lo[1]:hi[1], lo[0]:hi[0]]; z[:] = np.maximum(z, 0) * .8 + (e[..., None] * cal + amb) * ao[..., None]; tot += 1
    np.save(D + 'luz_todo.npy', T.astype(np.float16)); print('interiores', tot)
if __name__ == '__main__': {'malla': malla, 'lamparas': lamparas}.get(sys.argv[1], lambda: viste(sys.argv[2]))()
