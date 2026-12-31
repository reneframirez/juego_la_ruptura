"""Da forma a los mapas grandes y al Valle de los Titanes: conserva el mapa corto ya vestido y construye los barrios nuevos con su mismo estilo.
uso: vestir.py <id...>   id = 10..15 y 18 (grandes) u 8 (valle corto). Escribe m<id>/ocaso/obra.npz, conf.json y agrega letreros a su json"""
import json, math, os, sys, shutil, numpy as np
A_ = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [A_, A_ + '/../mapas08']
import plano as P, piezas as K
from piezas import *
from config import MAPAS as CONF, carpeta
T = P.TECHO; MA = os.environ['MAPAS']; rng = LET = O = Q = m = LUCES = None
u = lambda a, b: float(rng.uniform(min(a, b), max(a, b))); el = lambda L: L[int(rng.integers(len(L)))]; az = lambda p: rng.random() < p
VIDRIO = np.array([.035, .05, .06]); ROJO, ROSA, VERDE = 'e8402c', 'ff4fa8', '58ff9a'
E = {   # muro, zocalo, marco, techo: (capa, tonos).  luz: colores de neon, prende: ventanas encendidas
    0: dict(muro=(SILLAR, [PIE1, PIE2, PIE3, '9a8a74']), zoc=(PIEDRA, '6d6258'), marco=(METAL, ACERO), techo=(LOSA, '7d7263'), suelo=(LOSA, '6f675c'), luz=[CIAN, AMBAR], prende=.35, piso=(LOSA, '84786a'), nom=['ARMERÍA', 'HERRERÍA', 'CUARTEL', 'ESTABLO', 'BODEGA', 'CAPILLA', 'TALLER', 'CISTERNA']),
    1: dict(muro=(CHAPA, ['8a4a34', '3f6470', '6f7a7c', 'a07a48', '5b6b58']), zoc=(HORMIGON, '7c7a74'), marco=(METAL, '3a4248'), techo=(CHAPA, '5a6064'), suelo=(HORMIGON, '77746c'), luz=[AMBAR, CIAN], prende=.3, piso=(HORMIGON, '6d6b66'), nom=['BODEGA 4', 'BODEGA 7', 'TALLER', 'FRIGORÍFICO', 'ADUANA', 'REDES', 'CASINO', 'MOTORES']),
    2: dict(muro=(AZULEJO, ['b9bfb8', '9fb2ae', 'a9a48e', '8fa0a6']), zoc=(AZULEJO, '39565a'), marco=(METAL, '4b5a60'), techo=(HORMIGON, '5f6468'), suelo=(HORMIGON, '5f6468'), luz=[CIAN, AMBAR], prende=.45, piso=(HORMIGON, '6a6f70'), nom=['BOLETERÍA', 'CONTROL', 'ENFERMERÍA', 'DEPÓSITO', 'RELEVOS', 'CAFETERÍA', 'ARCHIVO', 'TABLEROS']),
    3: dict(muro=(YESO, ['cdbfa4', 'd8ccb4', 'b8a688', 'c9a98a']), zoc=(SILLAR, '8d8576'), marco=(PIEDRA, 'a39a86'), techo=(TEJA, '9a5238'), suelo=(LOSA, '8d8576'), luz=[AMBAR, CIAN], prende=.2, piso=(LOSA, 'a0967f'), nom=['TESORO', 'ESTOA', 'GIMNASIO', 'TERMAS', 'BIBLIOTECA', 'MERCADO', 'ALFARERÍA', 'ORÁCULO']),
    4: dict(muro=(HORMIGON, ['4c4f5e', '5a5260', '3f4c58', '57504e']), zoc=(METAL, '30353f'), marco=(METAL, '2c313a'), techo=(METAL, '3a3f4a'), suelo=(ASFALTO, '4a4d55'), luz=[ROSA, CIAN, 'ff9a3c', '9a6bff'], prende=.55, piso=(HORMIGON, '4e505a'), nom=['RAMEN 24H', 'KARAOKE', 'ARCADE', 'HOTEL LUX', 'CYBER', 'FARMACIA', 'TATTOO', 'NOODLES']),
    5: dict(muro=(MADERA, ['7a5a3c', '6b4c34', '8a6a48', '5f4a38']), zoc=(ROCA, '6a6a62'), marco=(MADERA, '4c3828'), techo=(TEJA, '5c3a30'), suelo=(TIERRA, '7a6a4c'), luz=[AMBAR], prende=.45, piso=(MADERA, '7c6248'), nom=['ASERRÍO', 'CANTINA', 'REFUGIO', 'LEÑERÍA', 'ESTABLO', 'MOLINO', 'GUARDIA', 'BODEGA']),
    8: dict(muro=(YESO, ['e6e2d6', 'dfe4e4', 'ece0cc']), zoc=(YESO, 'c98a55'), marco=(METAL, 'b9b4a6'), techo=(YESO, 'e9e6dc'), suelo=(TIERRA, 'c4a277'), luz=[CIAN, AMBAR], prende=.7, piso=(YESO, 'b9b6ac'), nom=['CÁPSULA 1', 'CÁPSULA 2', 'CÁPSULA 3', 'CÁPSULA 4', 'CÁPSULA 5', 'CÁPSULA 6', 'CÁPSULA 7', 'CÁPSULA 8']),
}
def cj(x0, x1, y0, y1, z0, z1, ct, b=0., sin='', var=.10):
    c, t = ct[:2] if not isinstance(ct[1], list) else (ct[0], el(ct[1])); t = np.asarray(t) if not isinstance(t, str) else (lin(t) if c == EMITE else VAR(t, var))
    O.caja(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), c, t, b, None, sin)
class Cara:
    """cara vertical de una caja: a = a lo largo, y = alto, d = hacia afuera"""
    def __init__(s, r, k): s.k = k; s.r = r; s.L = (r[3] - r[2]) if k in 'xX' else (r[1] - r[0])
    def caja(s, a0, a1, y0, y1, d0, d1, ct, b=0., sin=''):
        x0, x1, z0, z1 = s.r[:4]; g = {'x': 'x+', 'X': 'x-', 'z': 'z+', 'Z': 'z-'}[s.k] if d0 <= 0.001 else ''
        if s.k == 'X': q = (x1 + d0, x1 + d1, y0, y1, z0 + a0, z0 + a1)
        elif s.k == 'x': q = (x0 - d1, x0 - d0, y0, y1, z0 + a0, z0 + a1)
        elif s.k == 'Z': q = (x0 + a0, x0 + a1, y0, y1, z1 + d0, z1 + d1)
        else: q = (x0 + a0, x0 + a1, y0, y1, z0 - d1, z0 - d0)
        cj(*q, ct, b, (g + ' ' + sin).strip())
    def letrero(s, a, y, d, t, k=.0085, col='fff3da', v=45.):
        x0, x1, z0, z1 = s.r[:4]; p, an = {'X': ((x1 + d, y, z0 + a), math.pi / 2), 'x': ((x0 - d, y, z0 + a), -math.pi / 2), 'Z': ((x0 + a, y, z1 + d), 0.), 'z': ((x0 + a, y, z0 - d), math.pi)}[s.k]; LET.append([t, *[round(float(q), 3) for q in p], round(an, 5), k, col, v])
def libres(r):
    """caras que no dan a la muralla exterior"""
    W, H = Q['BW'], Q['BH']; return [k for k, x in (('x', r[0] > -W + .3), ('X', r[1] < W - .3), ('z', r[2] > -H + .3), ('Z', r[3] < H - .3)) if x]
def neon(): return (EMITE, el(e['luz']))
def ventana(c, a, y, w, h, on):
    c.caja(a - w / 2 - .1, a + w / 2 + .1, y - .1, y + h + .1, 0, .07, e['marco']); c.caja(a - w / 2, a + w / 2, y, y + h, .07, .085, (EMITE, lin(el(e['luz'])) * .32 + lin('ffd9a0') * .22) if on else (CUBIERTA, VIDRIO)); c.caja(a - .03, a + .03, y, y + h, .085, .12, e['marco'])
def puerta(c, a, w=1.5, h=2.5):
    c.caja(a - w / 2 - .16, a + w / 2 + .16, 0, h + .18, 0, .1, e['marco'], sin='y-'); c.caja(a - w / 2, a + w / 2, 0, h, .1, .13, (MADERA, '5d4430') if m in (0, 3, 5) else (METAL, '4a565e'), sin='y-'); c.caja(a - w / 2, a + w / 2, h + .24, h + .32, 0, .12, neon())
def dos_aguas(x0, x1, y, z0, z1, al, ct, vuelo=.5):
    ct = (ct[0], ct[1]); g = .16; tj = VAR(ct[1])
    if x1 - x0 >= z1 - z0:
        zc = (z0 + z1) / 2; z0 -= vuelo; z1 += vuelo; x0 -= vuelo; x1 += vuelo
        for z in (z0, z1): O.hexa([(x0, y - .15, min(z, zc)), (x0, y - .15, max(z, zc)), (x1, y - .15, max(z, zc)), (x1, y - .15, min(z, zc)), *[(p[0], (y if abs(p[1] - zc) > .01 else y + al), p[1]) for p in ((x0, min(z, zc)), (x0, max(z, zc)), (x1, max(z, zc)), (x1, min(z, zc)))]], ct[0], tj)
        cj(x0, x1, y + al - .06, y + al + .12, zc - .16, zc + .16, e['marco'])
    else:
        xc = (x0 + x1) / 2; z0 -= vuelo; z1 += vuelo; x0 -= vuelo; x1 += vuelo
        for x in (x0, x1): O.hexa([(min(x, xc), y - .15, z0), (min(x, xc), y - .15, z1), (max(x, xc), y - .15, z1), (max(x, xc), y - .15, z0), *[(p[0], (y if abs(p[0] - xc) > .01 else y + al), p[1]) for p in ((min(x, xc), z0), (min(x, xc), z1), (max(x, xc), z1), (max(x, xc), z0))]], ct[0], tj)
        cj(xc - .16, xc + .16, y + al - .06, y + al + .12, z0, z1, e['marco'])
def roca(x0, x1, z0, z1, h, tono, capa=ROCA, meseta=True, n=None, y0=0.):
    """prisma de estratos que llena su caja: 14 lados en planta casi rectangular"""
    n = n or (16 if x1 - x0 + z1 - z0 > 12 else 10); cx, cz, a, b = (x0 + x1) / 2, (z0 + z1) / 2, (x1 - x0) / 2, (z1 - z0) / 2; O.np += 1; co = rng.random(2); fase = u(0, 1)
    ys = [0, .22, .30, .55, .64, .88, 1.] if meseta and h > 3.5 else [0, .45, .8, 1.]; rs = [1.03, .97, 1.02, .95, 1.01, .96, .88] if meseta and h > 3.5 else [1.02, .98, .82, .5]
    ang = [(i + fase + u(-.18, .18)) * math.tau / n for i in range(n)]; pe = lambda t: 1 / max(abs(math.cos(t)) ** 5 + abs(math.sin(t)) ** 5, 1e-6) ** .2; jit = [u(.95, 1.04) for _ in range(n)]
    A = [[np.array((cx + a * pe(t) * math.cos(t) * k * j * u(.985, 1.015), y0 + h * y, cz + b * pe(t) * math.sin(t) * k * j * u(.985, 1.015))) for t, j in zip(ang, jit)] for y, k in zip(ys, rs)]; t0 = lin(tono); tn = [t0 * u(.72, 1.12) * np.array((u(.96, 1.05), 1, u(.94, 1.04))) for _ in ys]
    def tri(p, t):
        N = np.cross(p[1] - p[0], p[2] - p[0]); l = np.linalg.norm(N)
        if l < 1e-6: return
        N = N / l; M = np.mean(p, 0) - (cx, y0 + h * .4, cz)
        if N @ M < 0: p, N = p[::-1], -N
        i = int(np.abs(N).argmax()); O.cara(p, N, t, capa, i * 2 + (N[i] < 0), co)
    for k in range(len(ys) - 1):
        for i in range(n): j = (i + 1) % n; tri([A[k][i], A[k][j], A[k + 1][j]], tn[k]); tri([A[k][i], A[k + 1][j], A[k + 1][i]], tn[k])
    c = np.array((cx, y0 + h * 1.0, cz)); tp = lin('8f9a62') if m == 8 and meseta and h > 3.5 else tn[-1]; k0 = capa
    for i in range(n):
        N = np.array((0, 1., 0)); p = [c, A[-1][(i + 1) % n], A[-1][i]]; O.cara(p, N, tp, CESPED if m in (5, 8) and meseta and h > 3.5 else capa, 2, co)
def esfera(c, r, capa, tono, n=8, f=(1, 1, 1), desde=-1.):
    c = np.asarray(c, float); O.np += 1; t0 = VAR(tono) if isinstance(tono, str) and capa != EMITE else (lin(tono) if isinstance(tono, str) else tono); co = rng.random(2); el_ = [math.asin(max(-1, desde)) + (math.pi / 2 - math.asin(max(-1, desde))) * i / (n // 2) for i in range(n // 2 + 1)]; p = lambda e_, a: np.array((math.cos(e_) * math.cos(a), math.sin(e_), math.cos(e_) * math.sin(a)))
    for i in range(n // 2):
        for j in range(n):
            q = [p(el_[i], math.tau * j / n), p(el_[i], math.tau * (j + 1) / n), p(el_[i + 1], math.tau * (j + 1) / n), p(el_[i + 1], math.tau * j / n)]; q = q[:3] if i == n // 2 - 1 else (q if i or desde > -.99 else [q[0], q[2], q[3]]); V = np.array(q); N = np.cross(V[1] - V[0], V[2] - V[0]); M = V.mean(0)
            if N @ M < 0: V = V[::-1]
            k = int(np.abs(M).argmax()); O.cara(c + V * r * np.array(f), V / np.array(f), t0, capa, k * 2 + (M[k] < 0), co)
def edificio(r, alto):
    x0, x1, z0, z1 = r[:4]; h = alto; F = libres(r); mu = (e['muro'][0], el(e['muro'][1])); L, D = x1 - x0, z1 - z0; bajo = min(L, D) < 5
    if m == 8: return roca(x0, x1, z0, z1, h, el(['c4a27c', 'b8946c', 'ab8763', 'c9ad88']))
    if m == 5 and (len(F) < 4 or az(.45)):
        roca(x0, x1, z0, z1, h, el(['6b675c', '747064', '5f6258'])); return
    cj(x0, x1, 0, h, z0, z1, mu, .05, 'y-'); 
    for k in F:
        c = Cara(r, k); lg = c.L; c.caja(0, lg, 0, .75, 0, .1, e['zoc'], .02, 'y-')
        c.caja(0, lg, h - .38, h - .1, 0, .16, e['marco'] if m in (1, 2, 4) else e['zoc'])
        for a in (.22, lg - .22): c.caja(a - .22, a + .22, .75, h - .38, 0, .09, e['zoc'] if m != 4 else e['marco'])
        n = max(1, int((lg - 1.4) / 2.9)); xs = [(i + .5) * (lg - 1.2) / n + .6 for i in range(n)]; pis = max(1, int((h - .4) / 3.1)); fh = (h - .4) / pis; pt = int(rng.integers(n))
        if m == 1 and lg > 7:   # bodega: porton de corredera y tira de ventanas arriba
            c.caja(lg / 2 - 2.1, lg / 2 + 2.1, 0, 3.3, 0, .1, (CHAPA, el(['4a5a60', '7d4a38', '6a6a5a'])), sin='y-'); c.caja(lg / 2 - 2.5, lg / 2 + 2.5, 3.3, 3.5, 0, .2, e['marco']); [c.caja(a - .06, a + .06, .1, 3.3, .1, .15, e['marco']) for a in (lg / 2 - 2, lg / 2, lg / 2 + 2)]
            for a in xs: ventana(c, a, h - 1.75, 1.9, .9, az(e['prende'])) if h > 5.4 else None
            c.caja(lg / 2 - .5, lg / 2 + .5, 3.75, 3.87, 0, .3, (EMITE, AMBAR)); continue
        if m == 3 and lg > 6:   # portico: columnas adosadas
            for i in range(n + 1): a = .7 + (lg - 1.4) * i / n; x, z = {'X': (x1 + .1, z0 + a), 'x': (x0 - .1, z0 + a), 'Z': (x0 + a, z1 + .1), 'z': (x0 + a, z0 - .1)}[k]; O.tubo((x, .75, z), (x, h - .9, z), .27, .22, SILLAR, VAR('cbbfa6', .06), 8, False); c.caja(a - .36, a + .36, h - .9, h - .62, 0, .42, (SILLAR, 'c4b79c'))
            c.caja(0, lg, h - .62, h - .38, 0, .4, (SILLAR, 'bfb196'))
        for f in range(pis):
            y = f * fh + (.95 if f else 1.05)
            for i, a in enumerate(xs):
                if f == 0 and i == pt: puerta(c, a); continue
                if m == 0: c.caja(a - .42, a + .42, y - .15, y + 1.75, 0, .08, e['zoc']); c.caja(a - .13, a + .13, y, y + 1.6, .08, .1, neon() if az(e['prende']) else (CUBIERTA, VIDRIO))
                elif m == 3: 
                    if az(.6): ventana(c, a, y + .2, .8, 1.3, az(e['prende']))
                else: ventana(c, a, y, 1.5 if m != 5 else 1., min(1.6, fh - 1.4) if m != 5 else 1., az(e['prende']))
            if f and m == 4: c.caja(0, lg, f * fh - .06, f * fh + .06, 0, .13, e['marco'])
        if m == 4 and az(.75): y = min(3.05, h - .5); co = neon(); c.caja(.1, lg - .1, y, y + .09, .1, .2, co)
        if m == 4 and az(.35) and h > 6: a = el([.5, lg - .5]); c.caja(a - .06, a + .06, 1, h - .5, .1, .2, neon())
        if m == 0 and az(.5): c.caja(.2, lg - .2, h - .62, h - .55, .0, .14, neon())
        if m == 2: c.caja(0, lg, 2.72, 2.95, 0, .05, (METAL, el(['8c4a2c', '2f6f78']))); [c.caja(0, lg, y, y + .11, .12, .24, (METAL, '5b666b')) for y in (h - .75, h - .95)]
    if m == 0:
        for k in F:
            c = Cara((x0, x1, z0, z1), k); n = max(2, int(c.L / 1.7)); [c.caja((i + .22) * c.L / n, (i + .78) * c.L / n, h - .1, h + .75, -.45, .12, (SILLAR, PIE2), .02, 'y-') for i in range(n)]
    elif m in (1, 3, 5): dos_aguas(x0, x1, h, z0, z1, min(L, D) * (.16 if m == 1 else .24 if m == 3 else .42), e['techo'])
    elif m == 4:
        for k in F: Cara(r, k).caja(0, Cara(r, k).L, h - .05, h + .6, -.25, .0, e['marco'])
        for _ in range(2): a, b = u(x0 + 1.4, x1 - 1.4), u(z0 + 1.4, z1 - 1.4); cj(a - .8, a + .8, h, h + 1.1, b - .6, b + .6, (METAL, '59616c'), .02, 'y-')
        a, b = u(x0 + 1, x1 - 1), u(z0 + 1, z1 - 1); cj(a - .05, a + .05, h, h + 4, b - .05, b + .05, e['marco']); cj(a - .12, a + .12, h + 4, h + 4.2, b - .12, b + .12, (EMITE, ROJO))
    if len(F) and az(.5) and h > 4.4 and m not in (5,):
        c = Cara(r, el(F)); t = NOM(); w = min(c.L - 1, .42 * len(t) + .9); a = c.L / 2; y = min(h - 1.15, 3.35)
        if m != 1: c.caja(a - w / 2, a + w / 2, y - .38, y + .38, .1, .2, (METAL, '22282e')); c.caja(a - w / 2, a + w / 2, y - .46, y - .40, .1, .24, neon()); c.letrero(a, y, .23, t, .0078)
def NOM(): NOM.i += 1; return e['nom'][NOM.i % 8]
def abierta(r):
    x0, x1, z0, z1, h = r[:5]; mu = (e['muro'][0], el(e['muro'][1])); g = .5; mx, mz = (x0 + x1) / 2, (z0 + z1) / 2; q = 1.6; PU = 2.75; t = NOM(); pu = P.puertas(r)
    for i, (a, b, c, d) in enumerate(pu): cj(a, b, 0, T, c, d, mu if i < 8 else (YESO if m != 2 else AZULEJO, 'b9b29f'), .03, 'y-')
    for s in ((mx - q, mx + q, z0, z0 + g), (mx - q, mx + q, z1 - g, z1), (x0, x0 + g, mz - q, mz + q), (x1 - g, x1, mz - q, mz + q)): cj(s[0], s[1], PU, T, s[2], s[3], mu)
    cj(x0 + g, x1 - g, .0, .03, z0 + g, z1 - g, e['piso'], 0, 'y-'); cj(x0, x1, T, h, z0, z1, mu if m != 8 else e['techo'], .04)
    for k in 'xXzZ':
        c = Cara(r, k); lg = c.L; a = lg / 2; c.caja(0, a - q - .16, 0, .6, 0, .1, e['zoc'], 0, 'y-'); c.caja(a + q + .16, lg, 0, .6, 0, .1, e['zoc'], 0, 'y-')
        for s in (-1, 1): b = a + s * (q + .08); c.caja(b - .14, b + .14, 0, PU + .2, 0, .14, e['marco'], 0, 'y-')
        c.caja(a - q - .22, a + q + .22, PU, PU + .2, 0, .16, e['marco']); c.caja(a - q, a + q, PU - .07, PU, .02, .1, neon()); c.caja(a - q - .6, a + q + .6, PU + .42, PU + .52, 0, 1.0, e['marco'])
        for s in (-1, 1):
            n = max(1, int((a - q - .6) / 2.4))
            for i in range(n): ventana(c, a + s * (q + .5 + (i + .5) * (a - q - .7) / n), 1.1, 1.3, 1.3, True)
        c.caja(0, lg, h - .3, h - .05, 0, .16, e['zoc']); 
        if k in 'zZ' or az(.5): y = (T + h) / 2; w = .46 * len(t) + 1; c.caja(a - w / 2, a + w / 2, y - .45, y + .45, 0, .14, (METAL, '22282e')); c.letrero(a, y, .18, t, .0095, v=60.)
        for s in (-1, 1): b = a + s * (a + q) / 2; cc = Cara((x0 + g, x1 - g, z0 + g, z1 - g), k)
    if m in (1, 3, 5): dos_aguas(x0, x1, h, z0, z1, min(x1 - x0, z1 - z0) * (.14 if m == 1 else .22 if m == 3 else .36), e['techo'])
    elif m == 0: [Cara(r, k).caja((i + .22) * Cara(r, k).L / 8, (i + .78) * Cara(r, k).L / 8, h - .1, h + .7, -.45, .1, (SILLAR, PIE2), 0, 'y-') for k in 'xXzZ' for i in range(8)]
    elif m == 8:
        cu(x0, x1, z0, z1, h); [Cara(r, k).caja(0, Cara(r, k).L, T + .3, T + .55, 0, .1, (YESO, 'c98a55')) for k in 'xXzZ']
    elif m == 4: [Cara(r, k).caja(.1, Cara(r, k).L - .1, h - .5, h - .42, .16, .26, neon()) for k in 'xXzZ']
    for x in np.linspace(x0 + 2.5, x1 - 2.5, 3 if x1 - x0 > 13 else 2):   # lamparas: la luz de adentro se calcula aparte
        for z in np.linspace(z0 + 2.5, z1 - 2.5, 3 if z1 - z0 > 13 else 2): cj(x - .7, x + .7, T - .09, T - .02, z - .14, z + .14, (EMITE, 'ffe0ac' if m != 2 else 'd8f4ff')); LUCES.append((x, T - .12, z))
    for i, (a, b, c, d, al) in enumerate(P.muebles(r)):
        if m in (1, 2, 4, 8): cj(a, b, 0, al, c, d, (METAL, el(['5a656c', '7a5a3c', '3f5a60'])), .03, 'y-'); cj(a + .08, b - .08, al - .28, al - .2, c - .02, d + .02, neon())
        else: cj(a + .05, b - .05, 0, al - .1, c + .05, d - .05, (MADERA, '6a4c34'), .02, 'y-'); cj(a - .06, b + .06, al - .1, al, c - .06, d + .06, (MADERA, '8a6a48'), .02)
        for _ in range(3): s = u(.12, .2); x, z = u(a + .2, b - .2), u(c + .2, d - .2); cj(x - s, x + s, al, al + s * 1.7, z - s, z + s, (el([METAL, MADERA, YESO]), el(['7a8a90', 'a08050', '9c4a3a', '4f7a70'])))
    for k in 'xXzZ':   # repisas y cuadros por dentro
        ins = {'x': ('X', x0 + g), 'X': ('x', x1 - g), 'z': ('Z', z0 + g), 'Z': ('z', z1 - g)}[k]; lg = (z1 - z0) if k in 'xX' else (x1 - x0)
        for s in (-1, 1):
            b = (lg / 2 + s * (lg / 2 + q) / 2) + (z0 if k in 'xX' else x0); w = .9
            for y in (1.5, 2.1): bx = (ins[1], ins[1] + .3) if ins[0] in 'XZ' else (ins[1] - .3, ins[1]); q_ = (bx[0], bx[1], y, y + .05, b - w, b + w) if k in 'xX' else (b - w, b + w, y, y + .05, bx[0], bx[1]); cj(*q_, e['marco']); [cj(*((bx[0] + .06, bx[1] - .06, y + .05, y + .05 + u(.15, .3), b + o_ - .09, b + o_ + .09) if k in 'xX' else (b + o_ - .09, b + o_ + .09, y + .05, y + .05 + u(.15, .3), bx[0] + .06, bx[1] - .06)), (el([METAL, YESO, MADERA]), el(['8a4a3a', '4a6a78', 'b09a68', '5a7a58']))) for o_ in (-.6, -.2, .25, .62)]
def cu(x0, x1, z0, z1, y, k=.42):
    """cupula baja sobre planta casi rectangular"""
    n = 24; cx, cz, a, b = (x0 + x1) / 2, (z0 + z1) / 2, (x1 - x0) / 2 + .25, (z1 - z0) / 2 + .25; O.np += 1; t0 = VAR('ece9df', .03); H = min(a, b) * k * 2; p = lambda f, t: np.array((cx + a * math.cos(f) * math.copysign(abs(math.cos(t)) ** .5, math.cos(t)), y - .05 + H * math.sin(f), cz + b * math.cos(f) * math.copysign(abs(math.sin(t)) ** .5, math.sin(t))))
    for i in range(6):
        f0, f1 = i * math.pi / 12, (i + 1) * math.pi / 12
        for j in range(n):
            t, w = math.tau * j / n, math.tau * (j + 1) / n; V = [p(f0, t), p(f0, w), p(f1, w), p(f1, t)][:3 if i == 5 else 4]; N = np.cross(V[1] - V[0], V[2] - V[0]); N /= np.linalg.norm(N) + 1e-9
            if N @ (V[0] - (cx, y - 3, cz)) < 0: V = V[::-1]; N = -N
            q = int(np.abs(N).argmax()); O.cara(V, N, t0 if i != 1 else lin('c98a55'), YESO, q * 2 + (N[q] < 0))
    O.tubo((cx, y + H - .1, cz), (cx, y + H + 1.6, cz), .07, .04, METAL, VAR('8a8f92'), 6); esfera((cx, y + H + 1.7, cz), .18, EMITE, CIAN, 6)
def carga(r):
    x0, x1, z0, z1, h = r[:5]; L, D = x1 - x0, z1 - z0; g = L >= D
    if m == 1 or (m == 4 and az(.5)):
        n = max(1, round(h / 2.7)); 
        for i in range(n):
            y = i * h / n; t = el(['9c4430', '2f5f7c', 'b0822e', '3f7055', '6a7378', 'a45a2c']); cj(x0 + .06, x1 - .06, y + .05, y + h / n - .03, z0 + .06, z1 - .06, (CHAPA, t), .0, 'y-' if i == 0 else '')
            for a in (x0, x1 - .16):
                for b in (z0, z1 - .16): cj(a, a + .16, y, y + h / n, b, b + .16, (METAL, t), 0, 'y-')
            for yy in (y, y + h / n - .14): cj(x0, x1, yy, yy + .14, z0, z0 + .1, (METAL, t)); cj(x0, x1, yy, yy + .14, z1 - .1, z1, (METAL, t)); cj(x0, x0 + .1, yy, yy + .14, z0, z1, (METAL, t)); cj(x1 - .1, x1, yy, yy + .14, z0, z1, (METAL, t))
    elif m == 2:   # vagoneta o armario electrico
        cj(x0, x1, .35, h - .1, z0, z1, (METAL, el(['8a5a34', '3d6a70', '69747a'])), .05); cj(x0 + .2, x1 - .2, 0, .35, z0 + .2, z1 - .2, (METAL, '2a3034'), 0, 'y-'); cj(x0 - .05, x1 + .05, h - .16, h, z0 - .05, z1 + .05, (METAL, '4b5558'), .02)
        for k in 'xXzZ':
            c = Cara(r, k); n = max(1, int(c.L / 1.6)); [ventana(c, (i + .5) * c.L / n, 1.25, 1., .95, az(.4)) for i in range(n)]; c.caja(0, c.L, .55, .63, 0, .05, neon())
    elif m == 4:   # kiosco con neon
        cj(x0 + .1, x1 - .1, 0, h - .3, z0 + .1, z1 - .1, (METAL, el(['3a4350', '4a3a4c', '35474a'])), .03, 'y-'); cj(x0 - .15, x1 + .15, h - .3, h, z0 - .15, z1 + .15, (METAL, '252a33'), .03)
        for k in 'xXzZ': c = Cara(r, k); co = neon(); c.caja(.3, c.L - .3, 1.05, min(2.1, h - .5), -.1, .0, (EMITE, lin(co[1]) * .35)); c.caja(.1, c.L - .1, h - .4, h - .32, .1, .2, co)
    elif m == 5 and h < 4:   # troncos apilados
        n = 3
        for f in range(n):
            for i in range(n + 1 - f):
                rr = h / 5.2; w = (D if g else L); b = (z0 if g else x0) + rr + (i + f / 2) * (w - 2 * rr) / n; y = rr + f * rr * 1.72; p, q = ((x0, y, b), (x1, y, b)) if g else ((b, y, z0), (b, y, z1)); O.tubo(p, q, rr, rr * .94, MADERA, VAR(el(['7a5c3e', '6a4e36', '86684a'])), 8)
        cj(x0 + .3, x1 - .3, .0, h * .8, z0 + .5, z1 - .5, (MADERA, '4c3828'), 0, 'y-')
    elif m in (5, 8): roca(x0, x1, z0, z1, h, el(['6b675c', '747064']) if m == 5 else el(['c4a27c', 'b8946c', 'ab8763', 'c9ad88']), meseta=h > 4)
    elif m == 3 and h < 4:   # puesto de mercado cerrado
        cj(x0 + .1, x1 - .1, 0, 1.1, z0 + .1, z1 - .1, (SILLAR, 'b3a68c'), .03, 'y-'); cj(x0 + .25, x1 - .25, 1.1, h - .35, z0 + .25, z1 - .25, (MADERA, '7a5c40'), .02); dos_aguas(x0, x1, h - .35, z0, z1, .5, (TEJA, '9a4a34'), .15)
    else:   # bloques de piedra o cajas apiladas
        n = max(1, round(h / 1.8)); capa, tn = (SILLAR, [PIE1, PIE2, PIE3]) if m == 0 else (SILLAR, ['b9ad94', 'a39880', 'c4b79c']); 
        for i in range(n):
            y0, y1 = i * h / n, (i + 1) * h / n; k = int(max(1, round((L if g else D) / 2.4))); s = .06 * i
            for j in range(k): a, b = (x0 if g else z0) + j * (L if g else D) / k, (x0 if g else z0) + (j + 1) * (L if g else D) / k; cj(*((a + .02, b - .02, y0, y1, z0 + s, z1 - s) if g else (x0 + s, x1 - s, y0, y1, a + .02, b - .02)), (capa, el(tn)), .06, 'y-' if i == 0 else '')
        if m == 0: [Cara(r, k).caja(.2, Cara(r, k).L - .2, h * .5 - .04, h * .5 + .04, 0, .05, neon()) for k in ('zZ' if g else 'xX')]
def cosa(r):
    x0, x1, z0, z1, h = r[:5]; k = int(rng.integers(3)); g = x1 - x0 >= z1 - z0
    if m == 8: roca(x0, x1, z0, z1, h, el(['c4a27c', 'b8946c', 'ab8763', 'c9ad88']), meseta=False, n=8); [cristal((u(x0, x1), u(z0, z1))) for _ in range(2)] if k == 0 else None; return
    if m == 5 and k == 0: roca(x0, x1, z0, z1, h, '6b675c', meseta=False, n=8); return
    if m == 5 and k == 1:
        rr = h / 2; p, q = ((x0, rr, (z0 + z1) / 2), (x1, rr, (z0 + z1) / 2)) if g else (((x0 + x1) / 2, rr, z0), ((x0 + x1) / 2, rr, z1)); O.tubo(p, q, rr, rr * .92, MADERA, VAR('6a4e36'), 9); return
    if m == 3 and k == 0:
        rr = min(.62, (z1 - z0 if g else x1 - x0) / 2); n = 2; [O.tubo((x0 + rr + i * (x1 - x0 - 2 * rr), 0, (z0 + z1) / 2) if g else ((x0 + x1) / 2, 0, z0 + rr + i * (z1 - z0 - 2 * rr)), (x0 + rr + i * (x1 - x0 - 2 * rr), h * (1 if i else .85), (z0 + z1) / 2) if g else ((x0 + x1) / 2, h * (1 if i else .85), z0 + rr + i * (z1 - z0 - 2 * rr)), rr, rr, SILLAR, VAR('cbbfa6'), 10) for i in range(n)]; cj(x0, x1, 0, .5, z0 + .1, z1 - .1, (SILLAR, 'b3a68c'), .03, 'y-'); return
    if m in (0, 3): cj(x0, x1, 0, h - .16, z0, z1, (SILLAR, el([PIE1, PIE3])), .05, 'y-'); cj(x0 - .06, x1 + .06, h - .16, h, z0 - .06, z1 + .06, (PIEDRA, PIE2), .03)
    elif k == 0 and m == 1: cj(x0, x1, 0, .45, z0, z1, (HORMIGON, '8a877f'), .04, 'y-'); cj(*((x0, x1, .45, h, z0 + (z1 - z0) * .28, z1 - (z1 - z0) * .28) if g else (x0 + (x1 - x0) * .28, x1 - (x1 - x0) * .28, .45, h, z0, z1)), (HORMIGON, '8a877f'), .05)
    else:
        cj(x0 + .04, x1 - .04, 0, h - .05, z0 + .04, z1 - .04, (METAL if m in (2, 4) or k == 1 else MADERA, el(['5a656c', '7a6a4a', '456068'])), .04, 'y-')
        for y in (0, h - .14): cj(x0, x1, y, y + .14, z0, z1, (METAL, '3a4248'), .0, 'y-' if y == 0 else '')
        for a in (x0, x1 - .12):
            for b in (z0, z1 - .12): cj(a, a + .12, .14, h - .14, b, b + .12, (METAL, '3a4248'))
    if m in (0, 2, 4): [Cara(r, c).caja(.15, Cara(r, c).L - .15, h - .32, h - .25, 0, .03, neon()) for c in ('zZ' if g else 'xX')]
def cristal(p, h=None):
    x, z = p; h = h or u(.8, 1.7); a = u(0, 6.28); d = np.array((math.cos(a) * .28, 1, math.sin(a) * .28)); b = np.array((x, 0., z)); O.tubo(b, b + d * h * .75, .10, .16, EMITE, lin(CIAN) * .55, 5, False); O.tubo(b + d * h * .75, b + d * h, .16, .0, EMITE, lin(CIAN) * .8, 5, False)
def muro(r):
    x0, x1, z0, z1, h = r[:5]
    if m in (5, 8): cj(x0, x1, 0, h, z0, z1, (MADERA, '6a4e36') if m == 5 else (LOSA, 'cdb692'), .05, 'y-')
    else: cj(x0, x1, 0, h, z0, z1, e['zoc'] if m != 2 else (HORMIGON, '70767a'), .05, 'y-')
    cj(x0 - .12, x1 + .12, h - .2, h + .06, z0 - .12, z1 + .12, e['marco'], .03)
    for k in 'zZ' if x1 - x0 > z1 - z0 else 'xX':
        c = Cara(r, k); [c.caja(i * c.L / 4 - .16, i * c.L / 4 + .16, 0, h - .2, 0, .12, e['marco'], 0, 'y-') for i in range(1, 4) if i != 2]; c.caja(.1, c.L - .1, .35, .43, 0, .06, neon())
def mirador(r):
    x0, x1, z0, z1, h = r[:5]; ct = (METAL, ACERO) if m in (1, 2, 4) else (SILLAR, PIE1) if m == 0 else (SILLAR, 'b3a68c') if m == 3 else (MADERA, '6a4e36') if m == 5 else (LOSA, 'cdb692'); a = P.rampa(r); s = a[4]
    cj(x0, x1, 0, h, z0, z1, ct, .05, 'y-'); cj(x0 - .08, x1 + .08, h - .22, h + .01, z0 - .08, z1 + .08, e['marco'], .03)
    for k in 'xXzZ': c = Cara(r, k); [c.caja(i * c.L / 3 - .12, i * c.L / 3 + .12, 0, h - .22, 0, .1, e['marco'], 0, 'y-') for i in range(4)] if (k == 'x') != (s < 0) or k in 'zZ' else None
    for z in (z0, z1 - .2): cj(x0, x1, h, h + 1, z, z + .2, ct, .02); cj(x0, x1, h + .72, h + .79, z - .02, z + .22, neon())
    q = (x0, x0 + .2) if s > 0 else (x1 - .2, x1); cj(*q, h, h + 1, z0, z1, ct, .02); t = VAR('6a7278' if m != 5 else '6a4e36'); f = lambda x: h * ((a[1] - x) if s > 0 else (x - a[0])) / P.RAMPA
    O.hexa([(a[0], 0, a[2]), (a[0], 0, a[3]), (a[1], 0, a[3]), (a[1], 0, a[2]), (a[0], f(a[0]) + .001, a[2]), (a[0], f(a[0]) + .001, a[3]), (a[1], f(a[1]) + .001, a[3]), (a[1], f(a[1]) + .001, a[2])], ct[0], t)
    for i in range(1, 10): x = a[0] + (a[1] - a[0]) * i / 10; O.caja((x, f(x) + .02, (a[2] + a[3]) / 2), (.09, .05, a[3] - a[2] - .3), METAL, VAR('8a9296'), 0., rotz(-s * math.atan2(h, P.RAMPA)), 'y-')
def pilar(r):
    x0, x1, z0, z1, h = r[:5]; cx, cz = (x0 + x1) / 2, (z0 + z1) / 2; cj(x0, x1, 0, .5, z0, z1, (LOSA, 'd8cdb4'), .05, 'y-'); O.tubo((cx, .5, cz), (cx, h - .5, cz), .66, .56, LOSA, VAR('a8604c'), 12, False); cj(x0, x1, h - .5, h, z0, z1, (LOSA, 'd8cdb4'), .05); esfera((cx, h + .55, cz), .6, METAL, 'c99a3c', 10)
def sitio(z, ink):
    for i in range(28):
        a, b = math.tau * i / 28, math.tau * (i + 1) / 28; q = [(math.cos(t) * k, y, z + math.sin(t) * k) for y in (.0, .03) for t, k in ((a, 3.1), (b, 3.1), (b, 3.38), (a, 3.38))]; O.hexa(q, EMITE, lin(ink) * .8)
def suelo(BW, BH, tap, dentro=None):
    capa, tono = e['suelo']; p = 8.
    if m in (5, 8): p = 4.
    for x in np.arange(-BW, BW, p):
        for z in np.arange(-BH, BH, p):
            a, b = min(x + p, BW), min(z + p, BH); L = [(x, a, z, b)]
            if dentro:   # solo el anillo: recorta el mapa corto
                w, h = dentro; L = []
                for x0, x1, z0, z1 in ((x, a, z, min(b, -h)), (x, a, max(z, h), b), (x, min(a, -w), max(z, -h), min(b, h)), (max(x, w), a, max(z, -h), min(b, h))):
                    if x1 - x0 > .01 and z1 - z0 > .01: L.append((x0, x1, z0, z1))
            for x0, x1, z0, z1 in L:
                if any(q[0] <= x0 and q[1] >= x1 and q[2] <= z0 and q[3] >= z1 for q in tap): continue
                O.np += 1; V = [(x0, 0, z0), (x0, 0, z1), (x1, 0, z1), (x1, 0, z0)]; c = capa
                pasto = lambda x, z: float(np.clip(.5 + .55 * math.sin(x * .11 + 1.3) * math.cos(z * .093) + .35 * math.sin(x * .31 + z * .23), 0, 1))
                O.cara(V, (0, 1, 0), lin('6f8a44') if c == CESPED else lin(tono), c, 2)
                if m in (5, 8): O.uv[-1] = np.array([(pasto(v[0], v[2]) * (1. if m == 5 else .85), 0) for v in V], np.float32)
def limite(BW, BH):
    hh = 5.5
    if m == 2: hh = 8.5
    for s in (-1, 1):
        for lar, eje in ((BW, 'z'), (BH, 'x')):
            n = max(6, round(2 * lar / 9)); B = BH if eje == 'z' else BW
            for i in range(n):
                a, b = -lar + 2 * lar * i / n, -lar + 2 * lar * (i + 1) / n; d0, d1 = sorted((s * (B - .02), s * (B + 1.2)))
                if m in (5, 8): d0, d1 = sorted((s * (B - .35), s * (B + u(6, 9)))); q = (a - 1.2, b + 1.2, d0, d1) if eje == 'z' else (d0, d1, a - 1.2, b + 1.2); roca(*q, u(9, 14) if m == 8 else u(7, 10), el(['c4a27c', 'b8946c', 'ab8763', 'c9ad88']) if m == 8 else el(['6b675c', '5f6258'])); continue
                q = (a, b, 0, hh, d0, d1) if eje == 'z' else (d0, d1, 0, hh, a, b); cj(*q, e['zoc'] if m != 2 else e['muro'], .03, 'y-'); d0, d1 = sorted((s * (B - .3), s * (B + 1.3))); q = (a - .35, a + .35, 0, hh + .4, d0, d1) if eje == 'z' else (d0, d1, 0, hh + .4, a - .35, a + .35); cj(*q, e['marco'], .03, 'y-')
    if m == 2:   # boveda del anillo
        w, h = Q['w'], Q['h']
        for x0, x1, z0, z1 in ((-BW, BW, -BH, -h), (-BW, BW, h, BH), (-BW, -w, -h, h), (w, BW, -h, h)):
            for a in np.arange(x0, x1 - .01, 12.):
                for b in np.arange(z0, z1 - .01, 12.): cj(a, min(a + 12, x1), 8.5, 8.9, b, min(b + 12, z1), (HORMIGON, '4e5356'), 0, 'y+ x+ x- z+ z-')
            for a in np.arange(x0 + 3, x1, 6.): cj(a - .2, a + .2, 7.95, 8.5, z0, z1, (METAL, '3c464a'), 0, 'y+')
def luces_calle(A, BW, BH, dentro):
    """postes con neon en las calles; en la estacion, tubos colgados"""
    if m in (5,): return
    L = []; w, h = dentro or (0, 0); S = [(a[0] - 1, a[1] + 1, a[2] - 1, a[3] + 1) for a in A]
    for _ in range(700):
        if len(L) > (46 if m == 4 else 30 if m != 8 else 10): break
        x, z = u(-BW + 2, BW - 2), u(-BH + 2, BH - 2)
        if dentro and abs(x) < w + 1 and abs(z) < h + 1 or any(q[0] < x < q[1] and q[2] < z < q[3] for q in S) or any((x - a) ** 2 + (z - b) ** 2 < (12 if m == 4 else 15) ** 2 for a, b in L) or abs(x) < 6 and abs(abs(z) - Q['S']) < 6: continue
        L.append((x, z))
        if m == 2: cj(x - 2.2, x + 2.2, 6.9, 7.02, z - .16, z + .16, (EMITE, el(['bfefff', 'ffe2b0']))); cj(x - 2.3, x + 2.3, 7.02, 7.15, z - .22, z + .22, (METAL, '3c464a')); [cj(x + s - .03, x + s + .03, 7.15, 8.5, z - .03, z + .03, (METAL, '3c464a')) for s in (-1.8, 1.8)]; continue
        if m == 8: continue
        if m == 3: O.tubo((x, .3, z), (x, 3.1, z), .17, .13, SILLAR, VAR('cbbfa6'), 8, False); cj(x - .24, x + .24, 0, .3, z - .24, z + .24, (SILLAR, 'b3a68c'), 0, 'y-'); cj(x - .22, x + .22, 3.1, 3.2, z - .22, z + .22, (SILLAR, 'c4b79c')); O.tubo((x, 3.2, z), (x, 3.42, z), .16, .3, METAL, VAR('8a6a3c'), 8); cj(x - .19, x + .19, 3.42, 3.46, z - .19, z + .19, (EMITE, 'ffc27a')); continue
        O.tubo((x, 0, z), (x, 4.6, z), .09, .06, METAL, VAR('3a4248'), 6, False); cj(x - .2, x + .2, 0, .3, z - .2, z + .2, (METAL, '2c3236'), 0, 'y-'); cj(x - .55, x + .55, 4.5, 4.62, z - .14, z + .14, (METAL, '3a4248')); cj(x - .5, x + .5, 4.43, 4.5, z - .1, z + .1, (EMITE, 'ffd9a0' if m != 4 else el(['7fdcff', 'ff9ad0', 'ffc88a'])))
def arbol8(x, y, z, h):
    O.tubo((x, y, z), (x + u(-.6, .6), y + h, z), .22, .13, MADERA, VAR('8a6a4c'), 6, False); esfera((x, y + h + .6, z), h * .27, CESPED, el(['5f8f74', '6f9a66', '57857c']), 8, (1, .8, 1))
def islas(BW, BH):
    for i in range(9):
        a = math.tau * (i + u(-.25, .25)) / 9; d = u(1.45, 2.3); x, z = math.cos(a) * BW * d, math.sin(a) * BH * d; y, r_ = u(22, 48), u(7, 15); O.np += 1
        roca(x - r_, x + r_, z - r_ * .8, z + r_ * .8, r_ * .45, 'c4a27c', y0=y); O.tubo((x, y + .3, z), (x + u(-2, 2), y - r_ * 1.5, z), r_ * .93, .3, ROCA, lin('a5805c'), 11, False)
        for _ in range(3): arbol8(x + u(-.5, .5) * r_, y + r_ * .45, z + u(-.4, .4) * r_, u(3, 5))
        if i % 3 == 0: esfera((x, y + r_ * .45, z), r_ * .32, YESO, 'ece9df', 12, (1, .8, 1), 0.)
    for i in range(16): a = math.tau * (i + u(-.3, .3)) / 16; d = u(1.5, 2.6); x, z = math.cos(a) * (BW + 12) * d, math.sin(a) * (BH + 12) * d; w = u(6, 13); roca(x - w, x + w, z - w * .8, z + w * .8, u(14, 34), el(['c4a27c', 'b8946c', 'ab8763', 'c9ad88']))
def torneo():
    for i in range(6):
        for j in range(6): a, b = -9.6 + i * 3.2, -9.6 + j * 3.2; cj(a + .03, a + 3.17, 0, .05, b + .03, b + 3.17, (LOSA, el(['d9d2c0', 'cfc7b2', 'ded8c8'])), 0, 'y-')
    for s in (-1, 1): cj(-9.75, 9.75, 0, .06, s * 9.95 - .3, s * 9.95 + .3, (LOSA, 'a0604c'), 0, 'y-'); cj(s * 9.95 - .3, s * 9.95 + .3, 0, .06, -9.75, 9.75, (LOSA, 'a0604c'), 0, 'y-')
def crater(x, z, r_):
    for i in range(14): a = math.tau * i / 14; k = r_ * u(.92, 1.08); w = u(.35, .75); X, Z = x + math.cos(a) * k, z + math.sin(a) * k; roca(X - w, X + w, Z - w, Z + w, u(.12, .28), 'ab8763', ROCA, False, 6)
def heredar(b, W, H):
    """trae el mapa corto: lo de adentro queda igual, la muralla se saca y el paisaje de afuera se corre"""
    src = (MA + '/../ocaso/obra.npz') if b == 0 else MA + '/m%d/ocaso/obra.npz' % b; D = dict(np.load(src)); w, h = Q['w'], Q['h']; v, v2, f, pz = D['v'].astype(np.float64), D['v2'].astype(np.float64), D['f'], D['pieza']
    if 'emi' not in D: D['emi'] = np.where((D['c'][f[:, 0], 3] > .95)[:, None], D['c'][f[:, 0], :3], 0).astype(np.float32)
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    Pu = v[f]; _, inv = np.unique(np.round(Pu.reshape(-1, 3), 2), axis=0, return_inverse=True); g = inv.reshape(-1, 3); t = len(f); lab = connected_components(coo_matrix((np.ones(2 * t), (np.r_[g[:, 0], g[:, 1]], np.r_[g[:, 1], g[:, 2]])), shape=(g.max() + 1,) * 2), False)[1][g[:, 0]]
    n = lab.max() + 1; lo = np.full((n, 3), 1e9); hi = -lo; np.minimum.at(lo, lab, Pu.min(1)); np.maximum.at(hi, lab, Pu.max(1)); c = (lo + hi) / 2; e_ = .35
    den = (lo[:, 0] > -w + e_) & (hi[:, 0] < w - e_) & (lo[:, 2] > -h + e_) & (hi[:, 2] < h - e_); piso = (hi[:, 1] < .08) & (lo[:, 1] > -.6) & (lo[:, 0] > -w - .05) & (hi[:, 0] < w + .05) & (lo[:, 2] > -h - .05) & (hi[:, 2] < h + .05)
    if b == 0: den |= (lo[:, 0] > -w - .7) & (hi[:, 0] < w + .7) & (lo[:, 2] > -h - .7) & (hi[:, 2] < h + .7) & (hi[:, 1] < 17); den &= ~((np.minimum(abs(c[:, 2]) - h, 0) > -.4) & (hi[:, 1] > 1.2) & (hi[:, 0] - lo[:, 0] < 1.2) & (abs(c[:, 0]) < 12))
    alto = (hi[:, 1] > 10) & ((np.abs(c[:, 0]) > w * .5) & (np.maximum(-lo[:, 0], hi[:, 0]) > w - 1) | (np.maximum(-lo[:, 2], hi[:, 2]) > h - 1)) & (b != 0); den &= ~alto
    lejos = ~den & ~piso & ((np.abs(c[:, 0]) > w + 2) | (np.abs(c[:, 2]) > h + 2) | alto); pone = den | piso | lejos
    d = np.zeros((n, 3)); fx = np.abs(c[:, 0]) > w * (.5 if 0 else .98); fx |= alto & (np.maximum(-lo[:, 0], hi[:, 0]) > w - 1); fz = (np.abs(c[:, 2]) > h * .98) | alto & ~fx; k = 1.
    d[:, 0] = np.where(lejos & fx, np.sign(c[:, 0]) * (W - w + 9), 0); d[:, 2] = np.where(lejos & fz, np.sign(c[:, 2]) * (H - h + 9), 0); ok = pone[lab]
    ag = pz == 5 * 10 ** 6; ok |= ag
    if b == 0: ok &= pz < 2 * 10 ** 6   # las rejas de salida no van: las bases quedaron mas lejos
    if b == 2: ok &= ~((hi[lab][:, 0] - lo[lab][:, 0] > 100) & (hi[lab][:, 1] > 8.3) & (lo[lab][:, 1] < .5))
    D['_ok'] = ok; D['_d'] = d[lab]; print('   heredado: adentro', int(den.sum()), 'piso', int(piso.sum()), 'lejos', int(lejos.sum()), 'fuera', int((~pone).sum()), 'tri', int(ok.sum()), '/', t); return D
def main(i):
    global rng, LET, O, Q, m, e, LUCES
    corto = i == 8; m = i if corto else i - 10; rng = np.random.default_rng(700 + i); K.rnd = np.random.default_rng(300 + i); O = K.O = Obra(); LET = []; LUCES = []; NOM.i = 0; q = P.M[m]; Q = dict(q); Q['BW'], Q['BH'] = (q['w'], q['h']) if corto else (q['W'], q['H']); Q['S'] = 28 if corto else q['sitio']; e = E[m]; BW, BH = Q['BW'], Q['BH']
    A = P.corto8() if corto else json.load(open(P.TR + 'g%d.json' % m))['anillo']; dentro = None if corto else (q['w'], q['h'])
    if m == 8 and not corto: dentro = None; todo = A + P.corto8()   # el valle no hereda malla: se vuelve a construir completo
    else: todo = A
    H0 = None if m == 8 else heredar(m, BW, BH)
    suelo(BW, BH, [r for r in todo if r[5] in ('casa', 'carga')], dentro); limite(BW, BH); sitio(-Q['S'], AMBAR); sitio(Q['S'], CIAN)
    for r in todo: {'casa': lambda r: edificio(r, r[4]), 'abierta': abierta, 'carga': carga, 'cosa': cosa, 'muro': muro, 'mirador': mirador, 'pilar': pilar, 'roca': lambda r: roca(*r[:5], 'b8946c', meseta=False)}[r[5]](r)
    luces_calle(todo, BW, BH, dentro)
    if m == 8:
        torneo(); islas(BW, BH); [crater(*c) for c in ((0, -Q['S'], 5.2), (0, Q['S'], 5.2), (-24, 4, 3.4), (24, 4, 3.4), (-46, 34, 3.2), (46, 34, 3.2))]
        for r in todo:
            if r[5] == 'casa' and r[4] > 4: [arbol8(u(r[0] + 2, r[1] - 2), r[4] - .1, u(r[2] + 2, r[3] - 2), u(2.6, 4.6)) for _ in range(int(rng.integers(1, 3)))]
        for _ in range(26):
            x, z = u(-BW + 2, BW - 2), u(-BH + 2, BH - 2)
            if not any(r[0] - 1.5 < x < r[1] + 1.5 and r[2] - 1.5 < z < r[3] + 1.5 for r in todo) and abs(x) + abs(z) > 24: continue
            r = el([r for r in todo if r[5] == 'casa']); s = el([(r[0] - .2, u(r[2], r[3])), (r[1] + .2, u(r[2], r[3]))]); [cristal((s[0] + u(-.3, .3), s[1] + u(-.6, .6))) for _ in range(3)]
    if m == 5: [cj(s * 85.3 - .5, s * 85.3 + .5, -.05, .12, 29.5, 38.5, (ROCA, '6a6a62'), .03, 'y-') for s in (-1, 1)]
    N = {k: np.concatenate(getattr(O, k)) for k in ('v', 'v2', 'n', 'uv', 'c')}; f = np.array(O.f); N.update(f=f, eje=np.array(O.eje), pieza=np.array(O.pieza) + 300000, bis=np.array(O.bis)); c = N['c']; em = c[f[:, 0], 3] > .95; N['emi'] = np.where(em[:, None], c[f[:, 0], :3], 0).astype(np.float32); print(i, 'nuevos', len(f), 'letreros', len(LET), 'piezas', O.np)
    if H0:
        ok = H0.pop('_ok'); d = H0.pop('_d'); F = H0['f'][ok]; k = np.arange(len(F) * 3).reshape(-1, 3); ix = F.ravel(); dd = np.repeat(d[ok], 3, 0).astype(np.float32); B = {a: H0[a][ix] for a in ('v', 'v2', 'n', 'uv', 'c')}; B['v'] = B['v'] + dd; B['v2'] = B['v2'] + dd; B.update({a: H0[a][ok] for a in ('eje', 'pieza', 'bis', 'emi')})
        pz = B['pieza'].astype(np.int64)
        B['pieza'] = pz; nb = len(B['v']); N = {a: np.concatenate([B[a], N[a]]) for a in ('v', 'v2', 'n', 'uv', 'c', 'eje', 'pieza', 'bis', 'emi')}; N['f'] = np.concatenate([k, f + nb])
    D = carpeta(i) + '/'; np.savez(D + 'ocaso/obra.npz', **{a: (x.astype(np.float32) if x.dtype == np.float64 else x) for a, x in N.items()}); print('   total', len(N['f']))
    json.dump(dict(luces=LUCES, abiertas=[r[:5] for r in todo if r[5] == 'abierta']), open(D + 'interior.json', 'w'))
    b = json.load(open(MA + '/m%d/conf.json' % m)) if m not in (0, 8) else dict(sol=[.521, .455, -.722], color=[1, .69, .45], fuerza=2.1, cielo=1.15, neon=15., hdr='x', luces=[], arboles=[]) if m == 0 else dict(sol=(np.array([-.55, .62, -.56]) / np.linalg.norm([-.55, .62, -.56])).round(5).tolist(), color=[1, .84, .60], fuerza=2.3, cielo=1.1, neon=6., hdr='kloofendal_48d_partly_cloudy_puresky', u0=.6, arboles=[], luces=[])
    b.update(mapa=m, nombre=q['nombre'] + ('' if corto else ' grande'), lado=3072 if corto else 4096, w=BW, h=BH); Lz = b.get('luces') or []
    if not corto and Lz: k = BW / q['w']; b['luces'] = [[x, y, z, lx * k, lz, co, L] for x, y, z, lx, lz, co, L in Lz] + [[0, Lz[0][1], s * (q['h'] + a), 2 * BW - 8, 1., co, 12.] for s in (-1, 1) for a, co in ((5, [.8, .95, 1.]), (16, [1., .8, .6]))]
    J = P.J + ('zona8.json' if corto else 'grande%d.json' % m); z = json.load(open(J)); z['signs'] = [s for s in z['signs'] if len(s) < 9] + [s + [1] for s in LET]
    if m == 5: z['trees'] = [t for t in z['trees'] if len(t) < 5]; z['grid'] = [g for g in z['grid'] if len(g) < 10]; pinos(z, todo, BW, BH); b['arboles'] = [t[:4] for t in z['trees']]
    json.dump(z, open(J, 'w'), separators=(',', ':'), ensure_ascii=False); json.dump(b, open(D + 'conf.json', 'w'), indent=1)
    for a in ('cielo_hdr.npy', 'cielo.png'):
        s = (MA + '/../ocaso/' if m == 0 else MA + '/m%d/ocaso/' % m) + a
        if not corto and os.path.exists(s): shutil.copy(s, D + 'ocaso/' + a)
def pinos(z, A, BW, BH):
    w, h = P.M[5]['w'], P.M[5]['h']; n = 0; L = []
    for _ in range(4000):
        if n > 120: break
        x, y = u(-BW + 1, 0), u(-BH + 1, BH - 1)
        if abs(x) < w + .5 and abs(y) < h + .5: continue
        d = min(max(r[0] - x, x - r[1], r[2] - y, y - r[3]) for r in A)
        if d < 1. or d > 2.4 or any((x - a) ** 2 + (y - b) ** 2 < 9 for a, b in L) or abs(x) < 9 and abs(abs(y) - 88) < 9 or any(P.rampa(r)[0] - 1 < x < P.rampa(r)[1] + 1 and P.rampa(r)[2] - 1 < y < P.rampa(r)[3] + 1 for r in A if r[5] == 'mirador'): continue
        L.append((x, y)); n += 2; al, an = round(u(9, 15), 2), round(u(.35, .75), 2)
        for s in (1, -1): z['trees'].append([round(s * x, 2), round(y, 2), al, an, 1]); z['grid'].append([round(s * x, 3), 2.53, round(y, 3), .8, 5.24, .8, 0, 4, 0, 1])
    for s in (-1, 1):   # pinos sobre los riscos del limite
        for t in np.arange(-BW, BW, 7.): z['trees'].append([round(t + u(-2, 2), 2), round(s * (BH + u(9, 16)), 2), round(u(16, 24), 2), .7, 1])
        for t in np.arange(-BH, BH, 7.): z['trees'].append([round(s * (BW + u(9, 16)), 2), round(t + u(-2, 2), 2), round(u(16, 24), 2), .7, 1])
if __name__ == '__main__':
    for i in map(int, sys.argv[1:]): main(i)
