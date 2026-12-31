"""Mapas grandes: el mapa corto queda al centro y se le agrega un anillo de barrios con los puntos A y B y las salidas.
Prueba varias semillas y se queda con la de mejores recorridos y menos vista. uso: plano.py <mapa...> [semillas]   escribe trabajo/g<m>.json y juego/frentes/grande<m>.json"""
import json, math, os, sys, heapq, numpy as np
A_ = os.path.dirname(os.path.abspath(__file__)); J = A_ + '/../../juego/frentes/'; TR = os.environ['MAPAS'] + '/planos/'; os.makedirs(TR, exist_ok=True)
# w,h: mapa corto. W,H: mapa grande. abre: el borde este/oeste del mapa corto tiene su propio porton al medio
M = {
    0: dict(w=90, h=45, W=117, H=75, sitio=60, abre=1, nombre='Puente del Ocaso', t=['Bastión', 'Forja'], l=['Terraza norte', 'Mercado', 'Terraza sur']),
    1: dict(w=75, h=60, W=103, H=88, sitio=74, abre=0, nombre='Puerto de Ceniza', t=['Dique', 'Fundición'], l=['Diques', 'Muelle 09', 'Fundición']),
    2: dict(w=60, h=50, W=88, H=78, sitio=64, abre=0, nombre='Estación Fantasma', t=['Cocheras', 'Bóveda'], l=['Cocheras', 'Transbordo', 'Bóveda']),
    3: dict(w=80, h=70, W=107, H=97, sitio=83, abre=0, nombre='Acrópolis', t=['Tesoro', 'Teatro'], l=['Tesoro', 'Fuente', 'Teatro']),
    4: dict(w=75, h=65, W=103, H=92, sitio=78, abre=0, nombre='Distrito Neón', t=['Azoteas', 'Terminal'], l=['Azoteas', 'Cruce 7', 'Terminal']),
    5: dict(w=85, h=75, W=112, H=101, sitio=88, abre=0, nombre='Bosque Rojo', t=['Mina', 'Campamento'], l=['Mina', 'Sendero', 'Campamento']),
    8: dict(w=74, h=60, W=102, H=88, sitio=74, abre=0, nombre='Valle de los Titanes', t=['Observatorio', 'Cráter'], l=['Mesetas', 'Torneo', 'Cráteres']),
}
for q in M.values(): q['spawn'] = q['W'] - 7; q['D'] = q['H'] - q['h']; q['B'] = q['W'] - q['w']
R = 2
VX, VZ = [24, 34, 21, 43, 40, 28, 0, 0, 999], [-34.5, -17, -43, 38, -46, 9, 0, 0, 999]   # bajadas de la galeria subterranea
CORTO8 = [   # Valle de los Titanes, mitad oeste
 (-3, 0, -2, 2, 3.2, 'roca'), (-11.5, -9.9, -11.5, -9.9, 4.6, 'pilar'), (-11.5, -9.9, 9.9, 11.5, 4.6, 'pilar'), (-8, -5, -14.4, -13.2, 1.3, 'cosa'), (-8, -5, 13.2, 14.4, 1.3, 'cosa'), (-15, -13.8, -4, -1, 1.3, 'cosa'), (-15, -13.8, 1.5, 4.5, 1.3, 'cosa'),
 (-44, -32, -52, -40, 9, 'casa'), (-26, -16, -48, -39, 6.5, 'casa'), (-62, -52, -37, -25, 8, 'casa'), (-41, -31, -29, -18, 7.5, 'casa'), (-23, -13, -24, -17, 5, 'casa'), (-53, -44, -7, 7, 6.5, 'casa'), (-33, -26, -7, 7, 4.5, 'casa'),
 (-61, -49, 18, 29, 8, 'casa'), (-39, -28, 14, 24, 7, 'casa'), (-23, -14, 15, 22, 4.5, 'casa'), (-43, -32, 40, 52, 9, 'casa'), (-20, -10, 45, 53, 6.5, 'casa'), (-4, 0, -44, -38, 5, 'casa'), (-4, 0, 38, 43, 5, 'casa'),
 (-67, -52, -57, -46, 5.5, 'abierta'), (-30, -15, 28, 39, 5.5, 'abierta'), (-68, -53, 41, 52, 5.5, 'abierta'),
 (-9, -6.5, -34, -32, 1.3, 'cosa'), (-6, -3.5, -22, -20.5, 1.3, 'cosa'), (-12, -9.5, 27, 29, 1.3, 'cosa'), (-5, -2.5, 21, 22.4, 1.3, 'cosa'), (-46, -43, -16, -14.6, 1.3, 'cosa'), (-45, -42.6, 12, 13.4, 1.3, 'cosa'), (-64, -61, -14, -12.6, 1.3, 'cosa'), (-64, -61, 12, 13.4, 1.3, 'cosa'), (-49, -46.5, 33, 34.4, 1.3, 'cosa'), (-48, -45.5, -44, -42.6, 1.3, 'cosa'), (-22, -20.6, -2, 1, 1.3, 'cosa')]
def corto8(): return [list(c) + [''] if abs(c[1]) > .01 else [c[0], -c[0]] + list(c[2:]) + [''] for c in CORTO8] + [espejo(c) + [''] for c in map(list, CORTO8) if abs(c[1]) > .01]
def base(m):
    """obstaculos del mapa corto sin sus murallas ni suelos grandes"""
    g = json.load(open(J + '../fisica21.json')) if m == 0 else json.load(open(J + 'zona%d.json' % m))['grid']; w, h = M[m]['w'], M[m]['h']; L = []
    for r in g:
        if r[7] == 2 or (r[3] > 100 and r[5] < .7) or (r[5] > 90 and r[3] < .7) or (m == 1 and abs(r[0]) > 76) or (m and r[3] > 100): continue
        if m == 0 and r[3] > 170: continue
        L.append(r)
    return L
def espejo(r): return [-r[1], -r[0]] + r[2:]
def anillo(m, s):
    q = M[m]; w, h, W, H, D, B, S = (q[k] for k in ('w', 'h', 'W', 'H', 'D', 'B', 'sitio')); r = np.random.default_rng(1000 * m + s); L = []; u = r.uniform
    alto = lambda a=6, b=10: round(u(a, b) * 2) / 2
    def choca(x0, x1, z0, z1, e=2.2): return any(x0 < c[1] + e and x1 > c[0] - e and z0 < c[3] + e and z1 > c[2] - e for c in L)
    pon = lambda x0, x1, z0, z1, al, t, **k: L.append([round(x0, 2), round(x1, 2), round(z0, 2), round(z1, 2), al, t, k.get('n', '')])
    for g in (-1, 1):   # bandas norte y sur; v = distancia hacia afuera desde el borde del mapa corto
        Z = lambda a, b: sorted((g * (h + a), g * (h + b)))
        x = -W + u(9, 11); k = 0                                       # fila de afuera, con callejones sin salida
        while x < -1:
            la = u(9, 16); la = min(la, -x) if -x - la > 5 else -x; dep = u(6.5, 9)
            if x > -20: dep = min(dep, D - (S - h) - 8)
            pon(x, x + la, *Z(D - dep, D), alto(), 'casa'); x += la + (u(3.4, 5) if r.random() < .5 and x + la < -6 else 0); k += 1
        x = -w + u(-1, 3); ab = r.integers(2); k = 0                    # fila de adentro: una se puede recorrer por dentro
        while x < -24:
            es = k == ab; la = u(15, 18) if es else u(8, 13); dep = 11. if es else u(7.5, 10.5)
            if x + la > -17: break
            pon(x, x + la, *Z(.6, .6 + dep), 5.5 if es else alto(5, 9), 'abierta' if es else 'casa'); x += la + u(4.4, 6.2); k += 1
        a = max(x + .5, -23); pon(a, -11, *Z(.6, u(3, 5)), 5.5, 'casa') if -11 - a > 4 else None; pon(-5.2, 0, *Z(.4, 1.6), 3.4, 'muro')
        c = -w + u(0, 5); i = s                                        # la calle se quiebra: bloques a un lado y al otro que se tapan entre si
        while c < -24:
            la = u(4.6, 6.2); a, b = (11.7, D - 12.2) if i % 2 else (D - 13., D - 9)
            if not choca(c, c + la, *Z(a, b), -.05 if i % 2 else .0): pon(c, c + la, *Z(a, b), 5.4 if r.random() < .7 else 2.7, 'carga')
            c += la + u(4, 8); i += 1
        for a, b, c, d in ((-14.5, -11.5, S - h - 1.5, S - h + 1.5), (-9.5, -7, S - h - 7.5, S - h - 5), (-8, -5, S - h + 4, S - h + 6), (-3.5, 0, S - h - 5, S - h - 3.8)): pon(a, b, *Z(c, d), 1.3, 'cosa')
        # esquina: mirador con rampa, o casa abierta
        c0 = -W + 10.5 + u(0, 2); v0 = 7 + u(0, 2.5)
        if (s + (g > 0)) % 2: pon(c0, c0 + 7.5, *Z(v0, v0 + 5.5), 2.6, 'mirador', n='x')
        else: pon(c0, c0 + 8, *Z(v0, v0 + 8), alto(5, 8), 'casa')
    for g in (-1, 1):   # bandas oeste
        Zg = lambda a, b: sorted((g * a, g * b))
        z = 14 + u(0, 3)                                               # fila de afuera, deja libre el patio de salida
        while z < h + 8:
            la = u(9, 16); la = la if h + D - 9 - z - la > 4 else h + D - 10 - z
            if la < 5: break
            pon(-W, -W + u(6.5, 8.5), *Zg(z, z + la), alto(), 'casa'); z += la + (u(3.4, 5) if r.random() < .5 else 0)
        z = 8.2 if q['abre'] else 10.5 + u(0, 2); ab = r.integers(2); k = 0
        while z < h - 3:
            es = k == ab; la = u(15, 18) if es else u(8, 13); dep = 11. if es else u(7.5, 10)
            if z + la > h + 1: la = h + 1 - z
            if la < 6: break
            if es and la < 14: es = False
            pon(-w - .6 - dep, -w - .6, *Zg(z, z + la), 5.5 if es else alto(5, 9), 'abierta' if es else 'casa'); z += la + u(4.4, 6.2); k += 1
        c = 13 + u(0, 3); i = s + g
        while c < h + 2:
            la = u(4.6, 6.2); a, b = (-W + 8.7, -W + 12.8) if i % 2 else (-W + 12.2, -w - 11.8)
            if not choca(a, b, *Zg(c, c + la), -.05): pon(a, b, *Zg(c, c + la), 5.4 if r.random() < .7 else 2.7, 'carga')
            c += la + u(4, 8); i += 1
        pon(-W + 12, -W + 14.6, *Zg(6.5, 9.5), 1.3, 'cosa')
    if q['abre']: pon(-w - 16, -w - 13.4, -4.5, 4.5, 3, 'muro')
    else: pon(-w - 9, -w - .6, -6, 6, alto(5, 8), 'casa')
    if m:   # el borde del mapa corto quedaba despejado: se agregan bloques donde no estorban
        BS = [(b[0] - b[3] / 2, b[0] + b[3] / 2, b[2] - b[5] / 2, b[2] + b[5] / 2) for b in base(m) if b[7] in (0, 3, 4) and b[1] - b[4] / 2 < 3]; n = 0
        for _ in range(1500):
            if n > 9: break
            a, b = (u(5, 7.5), u(2.8, 3.6))[::int(r.choice([1, -1]))]; x, z = u(-w + 4, -7), u(-h + 4, h - 4)
            if max(abs(x) / w, abs(z) / h) < .62 or abs(abs(x) - VX[m]) < 9 and abs(z - VZ[m]) < 6 or choca(x - a / 2, x + a / 2, z - b / 2, z + b / 2, 4.5): continue
            if any(x - a / 2 < c[1] + 2.6 and x + a / 2 > c[0] - 2.6 and z - b / 2 < c[3] + 2.6 and z + b / 2 > c[2] - 2.6 for c in BS): continue
            pon(x - a / 2, x + a / 2, z - b / 2, z + b / 2, 5.4 if r.random() < .4 else 2.7, 'carga', n='c'); n += 1
    for _ in range(400):                                               # coberturas sueltas
        if sum(c[5] == 'cosa' for c in L) > 26: break
        x, z = u(-W + 9, -3), u(-H + 9, H - 9); a, b = (u(2, 3.2), u(1.1, 1.5))[::int(r.choice([1, -1]))]
        if abs(x) < w + 1.5 and abs(z) < h + 1.5 or abs(x) > W - 14 and abs(z) < 12 or choca(x - a / 2, x + a / 2, z - b / 2, z + b / 2, 3.1): continue
        if abs(x) < 5 and abs(abs(z) - S) < 5: continue
        pon(x - a / 2, x + a / 2, z - b / 2, z + b / 2, 1.3, 'cosa')
    return [c if abs(c[1]) > .01 else [c[0], -c[0]] + c[2:] for c in L] + [espejo(c) for c in L if abs(c[1]) > .01]
RAMPA = 6.4
def rampa(c):
    """el mirador sube por un lado, hacia el centro del mapa"""
    x0, x1, z0, z1, h = c[:5]; s = 1 if x0 < 0 else -1; zc = (z0 + z1) / 2; return (x1, x1 + RAMPA, zc - 1.4, zc + 1.4, s) if s > 0 else (x0 - RAMPA, x0, zc - 1.4, zc + 1.4, s)
def puertas(r):
    x0, x1, z0, z1, h = r[:5]; t = .5; mx, mz = (x0 + x1) / 2, (z0 + z1) / 2; q = 1.6; L = []
    for z in (z0, z1 - t): L += [(x0, mx - q, z, z + t), (mx + q, x1, z, z + t)]
    for x in (x0, x1 - t): L += [(x, x + t, z0, mz - q), (x, x + t, mz + q, z1)]
    if x1 - x0 >= z1 - z0: c = x0 + (x1 - x0) * (.3 if x0 < 0 else .7); L.append((c - .25, c + .25, z0, mz - 1.5))
    else: c = z0 + (z1 - z0) * (.3 if z0 < 0 else .7); L.append((x0, mx - 1.5, c - .25, c + .25))
    return L
def muebles(r):
    x0, x1, z0, z1 = r[:4]; mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
    return [(mx + 2.4, mx + 4.4, z1 - 3.0, z1 - 1.8, 1.1), (mx - 4.4, mx - 2.4, z0 + 1.8, z0 + 3.0, 1.1)] if x1 - x0 >= z1 - z0 else [(x1 - 3.0, x1 - 1.8, mz + 2.4, mz + 4.4, 1.1), (x0 + 1.8, x0 + 3.0, mz - 4.4, mz - 2.4, 1.1)]
TECHO = 3.6
def solidos(A):
    L = []
    for r in A:
        if r[5] == 'abierta': L += [p + (TECHO,) for p in puertas(r)] + muebles(r)
        else:
            L.append(tuple(r[:5]))
            if r[5] == 'mirador': a = rampa(r); L.append(a[:4] + (1.3,))
    return L
def rejilla(m, A, corto=False):
    q = M[m]; W, H = (q['w'], q['h']) if corto else (q['W'], q['H']); x, z = np.meshgrid((np.arange(2 * W * R) + .5) / R - W, (np.arange(2 * H * R) + .5) / R - H); top = np.zeros_like(x); no = np.zeros_like(x, bool)
    S = [(b[0] - b[3] / 2, b[0] + b[3] / 2, b[2] - b[5] / 2, b[2] + b[5] / 2, b[1] + b[4] / 2) for b in base(m) if b[7] in (0, 4) and b[1] - b[4] / 2 < 1.5 and b[1] + b[4] / 2 > .3]
    for a, b, c, d, al in S + ([] if corto else solidos(A)):
        k = (x > a) & (x < b) & (z > c) & (z < d); top[k] = np.maximum(top[k], al); no |= (x > a - .45) & (x < b + .45) & (z > c - .45) & (z < d + .45)
    if m == 0:   # galerias alta y baja: solo se sale por sus tramos a nivel
        f = (abs(x) > 10) & (abs(x) < 65); no |= f & (abs(abs(z) - 45.3) < .8); top[f & (abs(z + 38) < 7)] = 4.5
    no |= (abs(x) > W - .5) | (abs(z) > H - .5); return x, z, top, no
def distancias(no, p, W, H):
    D = np.full(no.shape, np.inf); i = (int((p[1] + H) * R), int((p[0] + W) * R)); assert not no[i], ('punto tapado', p); D[i] = 0; q = [(0, i)]; N, K = no.shape; no = no.tolist(); E = D.tolist()
    while q:
        d, (a, b) = heapq.heappop(q)
        if d > E[a][b]: continue
        for u, v, e in ((0, 1, .5), (1, 0, .5), (0, -1, .5), (-1, 0, .5), (1, 1, .7071), (1, -1, .7071), (-1, 1, .7071), (-1, -1, .7071)):
            y, s = a + u, b + v
            if 0 <= y < N and 0 <= s < K and not no[y][s] and not no[a][s] and not no[y][b] and d + e < E[y][s] - 1e-6: E[y][s] = d + e; heapq.heappush(q, (d + e, (y, s)))
    return np.array(E)
def vista(G, W, H, n=150, sem=3):
    x, z, top, no = G; r = np.random.default_rng(sem); lib = np.argwhere(~no); L = []; A = np.linspace(0, 2 * np.pi, 120, endpoint=False); s = np.arange(1, 420)[:, None] * .5
    for a, b in lib[r.integers(0, len(lib), n)]:
        X, Z = x[a, b] + s * np.cos(A), z[a, b] + s * np.sin(A); i = ((Z + H) * R).astype(int); j = ((X + W) * R).astype(int); fuera = (i < 0) | (j < 0) | (i >= x.shape[0]) | (j >= x.shape[1]); i = i.clip(0, x.shape[0] - 1); j = j.clip(0, x.shape[1] - 1)
        pend = np.maximum.accumulate(np.where(fuera, 9, (top[i, j] - 1.55) / s), 0); ve = ((1.3 - 1.55) / s > np.vstack([np.full((1, len(A)), -9), pend[:-1]])) & ~no[i, j] & ~fuera; L.append(((ve * s * .5 * 2 * np.pi / len(A)).sum(), (ve * s).max()))
    return np.array(L)
def nota(m, s, n=70):
    q = M[m]; A = anillo(m, s); G = rejilla(m, A); W, H = q['W'], q['H']
    try: D = distancias(G[3], (-q['spawn'], 0), W, H); E = distancias(G[3], (0, -q['sitio']), W, H)
    except AssertionError: return 1e9, A, None
    at = lambda D, x, z: D[int((z + H) * R), int((x + W) * R)]; v = vista(G, W, H, n); dA, dB, riv, ab = at(D, 0, -q['sitio']), at(D, 0, q['sitio']), at(D, q['spawn'], 0), at(E, 0, q['sitio'])
    solo = (~G[3] & np.isinf(D)).sum() / (~G[3]).sum(); inf = dict(A=dA, B=dB, rival=riv, AB=ab, aislado=round(float(solo), 4), area=v[:, 0].mean(), p90=np.percentile(v[:, 1], 90), largo=v[:, 1].max())
    if not all(np.isfinite([dA, dB, riv, ab])): return 1e9, A, inf
    return v[:, 0].mean() + 4 * np.percentile(v[:, 1], 90) + 3 * abs(dA - dB) + 3 * max(0, ab - 175) + 4e4 * max(0, solo - .004), A, inf
def tapas(m, A, solo=False):
    T = []; t = lambda x0, x1, y0, y1, z0, z1: T.append([round(v, 2) for v in ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, x1 - x0 - .4, y1 - y0 - .2, z1 - z0 - .4)])
    for r in A:
        x0, x1, z0, z1, h, k = r[:6]
        if k == 'abierta':
            t(x0, x1, TECHO, h, z0, z1)
            for a, b, c, d in puertas(r)[:-1]: T.append([round(v, 2) for v in ((a + b) / 2, TECHO / 2, (c + d) / 2, b - a, TECHO, d - c)])
        elif h >= 2.6 and max(x1 - x0, z1 - z0) >= 4 and k != 'mirador': t(x0, x1, 0, h, z0, z1)
    for b in [] if solo else base(m):
        if b[7] == 0 and abs(b[6]) < .005 and b[4] >= 2.8 and max(b[3], b[5]) >= 5 and min(b[3], b[5]) >= .45: T.append([b[0], b[1], b[2], *[round(v * .8, 2) for v in b[3:6]]])
    return T
def mapa(m, A, corto=False):
    q = M[m]; W, H, w, h = q['W'], q['H'], q['w'], q['h']
    if corto: W, H = w, h
    G = [] if corto else [list(r) + [0] * (9 - len(r)) for r in base(m)]; c = lambda x0, x1, y0, y1, z0, z1, k=0: G.append([round(v, 3) for v in ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0)] + [0, k, 0])
    if m: c(-W, W, -.42, 0, -H, H, 1)
    else:
        for a in ((-W, W, -.88, 0, -H, -h), (-W, W, -.88, 0, h, H), (-W, -w, -.88, 0, -h, h), (w, W, -.88, 0, -h, h)): c(*a, 1)
        for s in (-1, 1):
            for x0, x1 in ((-65, -10), (10, 65)): c(x0, x1, -4.6, 5.5 if s < 0 else 1.05, s * 45.3 - .3, s * 45.3 + .3)
    for r in A:
        x0, x1, z0, z1, al, t = r[:6]
        if t == 'abierta':
            for p in puertas(r): c(p[0], p[1], 0, TECHO, p[2], p[3])
            for p in muebles(r): c(p[0], p[1], 0, p[4], p[2], p[3])
            c(x0, x1, TECHO, al, z0, z1, 1)
        else: c(x0, x1, 0, al, z0, z1)
        if t == 'mirador':
            a = rampa(r); an = math.atan2(al, RAMPA); la = math.hypot(al, RAMPA); e = .3; s = a[4]; G.append([round(v, 4) for v in ((a[0] + a[1]) / 2 - s * math.sin(an) * e / 2, al / 2 - math.cos(an) * e / 2, (a[2] + a[3]) / 2, la, e, a[3] - a[2], -s * an)] + [3, 0])
            for z in (z0, z1 - .2): c(x0, x1, al, al + 1, z, z + .2)
            e = (x0, x0 + .2) if s > 0 else (x1 - .2, x1); c(*e, al, al + 1, z0, z1)
            G.append([(a[0] + a[1]) / 2, .3, (a[2] + a[3]) / 2, RAMPA - 2.2, .1, 2.2, 0, 0, 0])   # los bots la rodean; no asoma
    for x in (-W - .23, W + .23): c(x - .23, x + .23, 0, 26, -H, H, 2)
    for z in (-H - .23, H + .23): c(-W, W, 0, 26, z - .23, z + .23, 2)
    if corto: return dict(name=q['nombre'], w=W, h=H, z=[-28, 28], spawn=67, home=58, targets=['Mirador', 'Cúpulas'], lanes=['Mesetas', 'Torneo', 'Cúpulas'], grid=G, tapas=tapas(m, A, True), signs=[], boards=[], surfaces=[], trees=[])
    try: b = json.load(open(J + 'zona%d.json' % m))
    except FileNotFoundError: b = dict(boards=[], surfaces=[], trees=[], signs=[])
    S = [s for s in b['signs'] if not str(s[0]).startswith(('A   ', 'B   ', 'A R C A', 'R U P T U R A'))]
    for i, g in enumerate((-1, 1)):
        for k in (-1, 1): S.append(['AB'[i] + '   /   ' + q['t'][i].upper(), k * 5.25 if 0 else 0, 2.7, g * (h + 1.6 + .02) if k * g > 0 else g * (h + .38), 0 if k > 0 else math.pi, .009, 'ffd682' if i == 0 else '29e9ff', 45])
    S[-4:] = [[t, x, y, round(z, 3), a, e, c_, v] for t, x, y, z, a, e, c_, v in S[-4:]]
    return dict(name=q['nombre'], w=W, h=H, z=[-q['sitio'], q['sitio']], spawn=q['spawn'], home=q['spawn'] - 14, targets=q['t'], lanes=q['l'], grid=G, tapas=tapas(m, A), signs=S, boards=b['boards'], surfaces=b['surfaces'], trees=b['trees'])
def elige(m, n):
    L = sorted(((nota(m, s)[0], s) for s in range(n))); r = [(nota(m, s, 400), s) for _, s in L[:4]]; (c, A, i), s = min(r, key=lambda q: q[0][0]); q = M[m]
    b = vista(rejilla(m, [], True), q['w'], q['h'], 400); print('%d %-20s semilla %d nota %.0f  ' % (m, q['nombre'], s, c) + '  '.join('%s %.4g' % k for k in i.items()) + '   corto: area %.0f p90 %.0f' % (b[:, 0].mean(), np.percentile(b[:, 1], 90)), flush=True)
    json.dump(dict(mapa=m, semilla=s, anillo=A), open(TR + 'g%d.json' % m, 'w')); json.dump(mapa(m, A), open(J + 'grande%d.json' % m, 'w'), separators=(',', ':'), ensure_ascii=False)
def dibuja(ms):
    from PIL import Image, ImageDraw
    O = Image.new('RGB', (1500, 1450), (12, 16, 20)); C = dict(casa=(112, 124, 132), abierta=(190, 150, 80), carga=(150, 86, 60), cosa=(90, 130, 110), muro=(160, 160, 160), mirador=(90, 150, 190))
    for i, m in enumerate(ms):
        q = M[m]; A = json.load(open(TR + 'g%d.json' % m))['anillo']; k = 490 / (2 * q['W']); ox, oy = 5 + 500 * (i % 3), 5 + 480 * (i // 3); d = ImageDraw.Draw(O); f = lambda a, b, c, e: [ox + (a + q['W']) * k, oy + (c + q['H']) * k, ox + (b + q['W']) * k, oy + (e + q['H']) * k]
        d.rectangle(f(-q['W'], q['W'], -q['H'], q['H']), fill=(38, 46, 52)); d.rectangle(f(-q['w'], q['w'], -q['h'], q['h']), fill=(50, 60, 66))
        for b in base(m):
            if b[7] in (0, 4) and b[4] > .5: d.rectangle(f(b[0] - b[3] / 2, b[0] + b[3] / 2, b[2] - b[5] / 2, b[2] + b[5] / 2), fill=(84, 98, 104))
        for r in A:
            if r[5] == 'abierta':
                for p in puertas(r) + [p[:4] for p in muebles(r)]: d.rectangle(f(*p[:4]), fill=C['abierta'])
            else: d.rectangle(f(*r[:4]), fill=C[r[5]])
            if r[5] == 'mirador': d.rectangle(f(*rampa(r)[:4]), fill=(60, 100, 130))
        for g, c in ((-1, (255, 180, 70)), (1, (70, 220, 240))): d.ellipse(f(-3, 3, g * q['sitio'] - 3, g * q['sitio'] + 3), fill=c); d.ellipse(f(g * q['spawn'] - 2, g * q['spawn'] + 2, -2, 2), fill=(240, 240, 240))
        d.text((ox + 6, oy + 4), q['nombre'], fill=(255, 255, 255))
    O.save(TR + 'planos.png')
if __name__ == '__main__' and sys.argv[1] == 'corto8':
    A = corto8(); json.dump(mapa(8, A, True), open(J + 'zona8.json', 'w'), separators=(',', ':'), ensure_ascii=False); json.dump(dict(mapa=8, anillo=A), open(TR + 'c8.json', 'w')); q = M[8]; G = rejilla(8, [], True); D = distancias(G[3], (-67, 0), 74, 60); v = vista(G, 74, 60, 300)
    print('corto 8  A %.0f B %.0f rival %.0f aislado %d area %.0f p90 %.0f' % (D[64, 148], D[176, 148], D[120, 282], (~G[3] & np.isinf(D)).sum(), v[:, 0].mean(), np.percentile(v[:, 1], 90))); sys.exit()
if __name__ == '__main__' and sys.argv[1] == 'dibuja': dibuja(list(map(int, sys.argv[2:]))); sys.exit()
if __name__ == '__main__':
    for m in map(int, sys.argv[2:]): elige(m, int(sys.argv[1]))
