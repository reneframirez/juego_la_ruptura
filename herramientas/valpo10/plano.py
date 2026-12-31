"""Plano de Valparaiso grande (208 x 144 m). Fuente unica: de aqui salen el dibujo y despues el mapa jugable.
x: oeste-este, z: cerro (-) a puerto (+). Se escribe la mitad oeste y se refleja: ambos equipos recorren lo mismo.
uso: plano.py mide | plano.py json <salida>"""
import json, sys, heapq, numpy as np
W, H = 104, 72; CERRO = 3.4; SITIOS = {'A': (0, -50), 'B': (0, 50)}; BASE = 96; CENTRO = (0, 0)
# x0, x1, z0, z1, alto, tipo   (casa: maciza, abierta: se entra, carga: contenedores, muro, cosa: cobertura baja)
MITAD = [
 # cerro
 (-99, -80, -57, -46, 7, 'casa'), (-75, -58, -56, -43, 5, 'abierta'), (-53, -38, -60.5, -48, 8, 'casa'), (-33, -17, -57, -45, 7, 'casa'),
 (-95, -78, -41, -33, 6, 'casa'), (-73, -60, -39, -33, 7, 'casa'), (-53, -36, -44, -33, 5, 'abierta'), (-31, -16, -40, -33, 6, 'casa'),
 (-104, -66, -72, -62, 9, 'casa'), (-66, -30, -72, -64, 8, 'casa'), (-30, 0, -72, -62, 9, 'casa'),
 (-9, -6, -46, -44, 1.3, 'cosa'), (-11, -9, -55, -52, 1.3, 'cosa'), (-5, -2, -39, -37, 1.3, 'cosa'), (-88, -85, -60, -58, 1.3, 'cosa'), (-77, -73, -62, -59, 6, 'casa'), (-27, -22, -62, -59.6, 5, 'casa'), (-68, -63, -33, -30.6, 6, 'casa'), (-46, -41, -31, -28, 2.6, 'cosa'), (-22, -19, -33, -30.6, 5, 'casa'), (-80, -76, -45, -42.5, 5, 'casa'),
 # casas que cuelgan del muro, y el ascensor al medio
 (-80, -71, -28, -21, 6, 'casa'), (-47, -38, -28, -21, 6, 'casa'), (-29, -21, -28, -21, 6, 'casa'), (-5, 0, -29, -21, 9, 'ascensor'),
 (-83, -80, -31, -28, 2.6, 'cosa'), (-62, -59, -30.8, -28, 2.6, 'cosa'), (-34, -31, -30.8, -28, 2.6, 'cosa'), (-6, 0, 15, 18, 3.3, 'trole'),
 # plan: la ciudad entre el cerro y el puerto
 (-81, -63, -17, -6, 9, 'casa'), (-58, -42, -14, -1, 6, 'abierta'), (-37, -21, -16, -6, 8, 'casa'), (-49, -42, -21, -17, 6, 'casa'), (-82, -78, -21, -19.8, 5, 'casa'),
 (-82, -66, -2, 13, 8, 'casa'), (-61, -45, 4, 15, 9, 'casa'), (-40, -22, -1, 13, 6, 'abierta'),
 (-88, -86, -7, 7, 3, 'muro'), (-94, -90, -19, -17, 2.6, 'cosa'), (-94, -90, 15, 17, 2.6, 'cosa'),
 (-64, -61, 17, 25, 3.2, 'cosa'), (-42, -39, 13, 21, 3.2, 'cosa'), (-20, -17, 17, 25, 3.2, 'cosa'), (-70, -66, -19, -17, 1.5, 'cosa'), (-34, -30, -18, -16, 1.5, 'cosa'),
 (-12, -8, -9, -6, 2.6, 'cosa'), (-13, -10, 5, 8, 1.3, 'cosa'), (-4, 0, -15, -13, 1.4, 'cosa'), (-9, -7, 11, 13, 1.4, 'cosa'),
 # reja del puerto, con porton cada tanto
 (-104, -92, 25, 26, 3, 'muro'), (-84, -58, 25, 26, 3, 'muro'), (-50, -30, 25, 26, 3, 'muro'), (-22, -7, 25, 26, 3, 'muro'),
 # puerto
 (-81, -63, 31, 45, 7, 'abierta'), (-47, -32, 31, 43, 7, 'casa'),
 (-101, -89, 32, 35, 2.7, 'carga'), (-85, -82, 26, 31, 5.4, 'carga'), (-51.5, -48.5, 26, 28.4, 2.7, 'carga'), (-37, -34, 26, 31, 5.4, 'carga'), (-7, -4, 26, 32, 2.7, 'carga'), (-93, -81, 60, 63, 5.4, 'carga'), (-52, -49, 56, 65.5, 2.7, 'carga'), (-98, -95, 40, 52, 5.4, 'carga'), (-90, -87, 44, 56, 2.7, 'carga'), (-57, -54, 31, 43, 5.4, 'carga'),
 (-26, -14, 32, 35, 5.4, 'carga'), (-27, -24, 40, 52, 5.4, 'carga'), (-17, -14, 42, 48, 2.7, 'carga'), (-80, -68, 51, 54, 5.4, 'carga'),
 (-62, -50, 49, 52, 2.7, 'carga'), (-45, -42, 48, 60, 5.4, 'carga'), (-37, -31, 56, 59, 2.7, 'carga'), (-74, -62, 60, 63, 2.7, 'carga'), (-20, -8, 60, 63, 2.7, 'carga'),
 (-9, -6, 44, 46, 1.3, 'cosa'), (-10, -8, 53, 56, 1.3, 'cosa'), (-5, -2, 38, 40, 1.3, 'cosa')]
ESCALERAS = [(-92, -84), (-57, -51), (-14, -8)]  # suben de z -21 a -28
def espejo(r): return (-r[1], -r[0]) + r[2:]
OBRA = MITAD + [espejo(r) for r in MITAD]; ESC = ESCALERAS + [(-b, -a) for a, b in ESCALERAS]
def puertas(r):
    """una casa abierta tiene muros de .4, puerta en las cuatro caras y un tabique con paso"""
    x0, x1, z0, z1, h, _ = r; t = .5; mx, mz = (x0 + x1) / 2, (z0 + z1) / 2; q = 1.6; L = []
    for z in (z0, z1 - t): L += [(x0, mx - q, z, z + t), (mx + q, x1, z, z + t)]
    for x in (x0, x1 - t): L += [(x, x + t, z0, mz - q), (x, x + t, mz + q, z1)]
    c = x0 + (x1 - x0) * (.3 if x0 < 0 else .7); L.append((c - .25, c + .25, z0, mz - 1.5 if (x1 - x0) < 17.5 else mz + 1)); return [l + (h, 'pared') for l in L]
def solidos():
    L = []
    for r in OBRA: L += puertas(r) if r[5] == 'abierta' else [r]
    return L
def suelo(x, z):
    n = np.where(z < -28, CERRO, 0.); s = np.zeros_like(x, bool)
    for a, b in ESC: s |= (x > a) & (x < b)
    return np.where((z >= -28) & (z <= -21), np.where(s, CERRO * (-21 - z) / 7, CERRO), n)
R = 2  # celdas por metro
def rejilla(w=W, h=H, S=None, f=suelo, valla=True):
    x, z = np.meshgrid((np.arange(2 * w * R) + .5) / R - w, (np.arange(2 * h * R) + .5) / R - h); g = f(x, z); top = g.copy(); no = np.zeros_like(g, bool)
    for a, b, c, d, al, *_ in S if S is not None else solidos():
        m = (x > a) & (x < b) & (z > c) & (z < d); top[m] = g[m] + al; n = (x > a - .45) & (x < b + .45) & (z > c - .45) & (z < d + .45); no |= n
    if valla:  # el muro de contencion y el agua no se cruzan
        s = np.zeros_like(no)
        for a, b in ESC: s |= (x > a + .4) & (x < b - .4)
        no |= (z > -28.4) & (z < -20.6) & ~s; no |= z > 65.5
    no |= (abs(x) > w - .5) | (abs(z) > h - .5); return x, z, g, top, no
def distancias(no, p, w=W, h=H):
    D = np.full(no.shape, np.inf); i = (int((p[1] + h) * R), int((p[0] + w) * R)); assert not no[i], ('punto tapado', p); D[i] = 0; q = [(0, i)]; P = {}
    while q:
        d, (a, b) = heapq.heappop(q)
        if d > D[a, b]: continue
        for u, v in ((0, 1), (1, 0), (0, -1), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            r, s = a + u, b + v
            if 0 <= r < no.shape[0] and 0 <= s < no.shape[1] and not no[r, s] and not no[a, s] and not no[r, b]:
                e = d + (1.4142 if u and v else 1) / R
                if e < D[r, s] - 1e-6: D[r, s] = e; P[r, s] = (a, b); heapq.heappush(q, (e, (r, s)))
    return D, P
def camino(P, p, w=W, h=H):
    i = (int((p[1] + h) * R), int((p[0] + w) * R)); L = [i]
    while L[-1] in P: L.append(P[L[-1]])
    return [((b + .5) / R - w, (a + .5) / R - h) for a, b in L][::-1]
def vista(G, n=150, w=W, h=H, sem=3):
    """area de suelo visible y tiro mas largo desde puntos al azar, con ojos a 1.55 m"""
    x, z, g, top, no = G; r = np.random.default_rng(sem); lib = np.argwhere(~no); L = []; A = np.linspace(0, 2 * np.pi, 180, endpoint=False); s = np.arange(1, 480)[:, None] * .5
    for a, b in lib[r.integers(0, len(lib), n)]:
        X, Z = x[a, b] + s * np.cos(A), z[a, b] + s * np.sin(A); i = ((Z + h) * R).astype(int); j = ((X + w) * R).astype(int); fuera = (i < 0) | (j < 0) | (i >= x.shape[0]) | (j >= x.shape[1]); i = i.clip(0, x.shape[0] - 1); j = j.clip(0, x.shape[1] - 1)
        ojo = g[a, b] + 1.55; pend = np.maximum.accumulate(np.where(fuera, 9, (top[i, j] - ojo) / s), 0); ve = ((g[i, j] + 1.3 - ojo) / s > np.vstack([np.full((1, 180), -9), pend[:-1]])) & ~no[i, j] & ~fuera
        k = np.unravel_index((ve * s).argmax(), ve.shape); L.append(((ve * s * .5 * 2 * np.pi / 180).sum(), (ve * s).max(), x[a, b], z[a, b], X[k], Z[k]))
    return np.array(L)
if __name__ == '__main__':
    if sys.argv[1] == 'json': json.dump(dict(w=W, h=H, sitios=SITIOS, base=BASE, obra=OBRA, escaleras=ESC), open(sys.argv[2], 'w'), indent=1); sys.exit()
    G = rejilla(); no = G[4]; D, P = distancias(no, (-BASE, 0)); 
    print('libre %.0f m2  sin acceso %.0f m2' % ((~no).sum() / R / R, (~no & np.isinf(D)).sum() / R / R))
    for k, p in dict(SITIOS, centro=CENTRO, rival=(BASE, 0)).items(): i = (int((p[1] + H) * R), int((p[0] + W) * R)); print('base -> %-7s %.0f m' % (k, D[i]))
    D2, _ = distancias(no, SITIOS['A']); print('A -> B %.0f m' % D2[int((50 + H) * R), W * R])
    v = vista(G, 400); print('nuevo  area vista media %.0f  p90 %.0f m2   tiro p50 %.0f  p90 %.0f  max %.0f' % (v[:, 0].mean(), np.percentile(v[:, 0], 90), np.median(v[:, 1]), np.percentile(v[:, 1], 90), v[:, 1].max()))
    for q in v[np.argsort(-v[:, 1])][:10]: print('   tiro %.0f m  de (%.0f,%.0f) a (%.0f,%.0f)' % tuple(q[1:]))
    z = json.load(open('juego/frentes/zona6.json')); S = [(r[0] - r[3] / 2, r[0] + r[3] / 2, r[2] - r[5] / 2, r[2] + r[5] / 2, r[4]) for r in z['grid'] if r[7] == 0 and r[1] < 3.6 or r[1] > 3.7 and r[7] == 0]
    G = rejilla(52, 36, [s for s in S if not s[3] < -19.9], lambda x, y: 3.4 * np.clip((-y - 20) / 7, 0, 1), False); v = vista(G, w=52, h=36); print('actual area vista media %.0f  p90 %.0f m2   tiro p50 %.0f  p90 %.0f  max %.0f' % (v[:, 0].mean(), np.percentile(v[:, 0], 90), np.median(v[:, 1]), np.percentile(v[:, 1], 90), v[:, 1].max()))
