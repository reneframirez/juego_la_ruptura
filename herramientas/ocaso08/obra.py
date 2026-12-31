import os
"""Puente del ocaso 0.8: viste cada caja de colision con piezas detalladas y prepara UV de material y de luz.
Salida: obra.npz. Coordenadas de Godot (y arriba), metros."""
import json, math, sys, numpy as np
rnd = np.random.default_rng(8)
PIEDRA, SILLAR, LOSA, METAL, HORMIGON, TEJA, MADERA, ROCA, CUBIERTA, EMITE = 0, 1, 2, 3, 4, 5, 6, 7, 8, 15
TESELA = {PIEDRA: 2.6, SILLAR: 3.2, LOSA: 5.2, METAL: 3.0, HORMIGON: 3.6, TEJA: 3.0, MADERA: 2.2, ROCA: 9.0, CUBIERTA: 3.0, EMITE: 1.0}
lin = lambda h: np.array([(int(h[i:i+2], 16) / 255) ** 2.2 for i in (0, 2, 4)], np.float32)

class Obra:
    def __init__(s): s.v, s.n, s.uv, s.c, s.f, s.eje, s.pieza, s.k, s.np = [], [], [], [], [], [], [], 0, 0; s.v2, s.bis = [], []
    def cara(s, P, N, tinte, capa, eje, corre=(0., 0.), P2=None, bis=False):
        """poligono convexo P (k,3) antihorario visto desde fuera; N (k,3); eje 0..5 = proyeccion de UV y carta de luz"""
        P = np.asarray(P, np.float32); a = eje >> 1
        if a == 0: u = np.stack([P[:, 2] * (-1 if eje & 1 == 0 else 1), -P[:, 1]], 1)
        elif a == 1: u = np.stack([P[:, 0], P[:, 2]], 1)
        else: u = np.stack([P[:, 0] * (1 if eje & 1 == 0 else -1), -P[:, 1]], 1)
        s.v2.append(P if P2 is None else np.asarray(P2, np.float32)); s.v.append(P); s.n.append(np.broadcast_to(np.asarray(N, np.float32), P.shape)); s.uv.append(u / TESELA[capa] + np.asarray(corre))
        s.c.append(np.tile(np.r_[tinte, capa / 15.].astype(np.float32), (len(P), 1)))
        for i in range(1, len(P) - 1): s.f.append((s.k, s.k + i, s.k + i + 1)); s.eje.append(eje); s.pieza.append(s.np); s.bis.append(bis)
        s.k += len(P)
    def caja(s, c, m, capa, tinte, b=.03, R=None, sin='', filo=None, corre=None):
        """caja biselada. sin: caras que no se ven, p.ej. 'y-' """
        c = np.asarray(c, float); h = np.asarray(m, float) / 2; b = min(b, h.min() * .6); b = b if b >= .024 else 0.; tinte = lin(tinte) if isinstance(tinte, str) else np.asarray(tinte)
        filo = tinte * (1.55 if capa in (METAL, CUBIERTA) else 1.18) if filo is None else filo
        corre = rnd.random(2) if corre is None else corre
        s.np += 1; Rm = np.eye(3) if R is None else R; ejes = np.eye(3)
        fuera = {{'x+': 0, 'x-': 1, 'y+': 2, 'y-': 3, 'z+': 4, 'z-': 5}[q] for q in sin.split()}
        def p(sg, cual):  # vertice de la cara 'cual' en la esquina sg
            q = np.array(sg) * (h - b); q[cual] = sg[cual] * h[cual]; return q
        W = lambda q: (Rm @ np.asarray(q).T).T + c
        def eje_mundo(n):
            n = Rm @ n; a = int(np.abs(n).argmax()); return a * 2 + (n[a] < 0)
        for a in range(3):
            for g in (1, -1):
                k = a * 2 + (g < 0)
                if k in fuera: continue
                u, w = (a + 1) % 3, (a + 2) % 3; o = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
                if g < 0: o = o[::-1]
                P, Q = [], []
                for x, y in o: sg = [0, 0, 0]; sg[a], sg[u], sg[w] = g, x, y; P.append(p(sg, a)); Q.append(np.array(sg) * h)
                N = ejes[a] * g; s.cara(W(P), Rm @ N, tinte, capa, eje_mundo(N), corre, W(Q))
        if b < .024: return
        for a in range(3):  # aristas paralelas al eje a
            u, w = (a + 1) % 3, (a + 2) % 3
            for x in (1, -1):
                for y in (1, -1):
                    fu, fw = u * 2 + (x < 0), w * 2 + (y < 0)
                    if fu in fuera or fw in fuera: continue
                    q = []
                    for t in (-1, 1): sg = [0, 0, 0]; sg[a], sg[u], sg[w] = t, x, y; q.append((p(sg, u), p(sg, w)))
                    P = np.array([q[0][0], q[1][0], q[1][1], q[0][1]]); N = np.array([ejes[u] * x, ejes[u] * x, ejes[w] * y, ejes[w] * y], float)
                    if np.dot(np.cross(P[1] - P[0], P[2] - P[0]), ejes[u] * x + ejes[w] * y) < 0: P, N = P[::-1], N[::-1]
                    s.cara(W(P), (Rm @ N.T).T, filo, capa, eje_mundo(ejes[u] * x if h[w] < h[u] or a == 1 else ejes[w] * y), corre, None, True)
        for x in (1, -1):
            for y in (1, -1):
                for z in (1, -1):
                    if {0 + (x < 0), 2 + (y < 0), 4 + (z < 0)} & fuera: continue
                    sg = (x, y, z); P = np.array([p(sg, 0), p(sg, 1), p(sg, 2)]); N = np.eye(3) * np.array(sg)[:, None]
                    if x * y * z < 0: P, N = P[::-1], N[::-1]
                    s.cara(W(P), (Rm @ N.T).T, filo, capa, eje_mundo(ejes[1] * y), corre, None, True)
    def hexa(s, P, capa, tinte):
        """8 puntos: 0-3 abajo antihorario visto desde arriba, 4-7 arriba"""
        P = np.asarray(P, float); tinte = lin(tinte) if isinstance(tinte, str) else np.asarray(tinte); s.np += 1; cen = P.mean(0); co = rnd.random(2)
        for q in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            F = P[list(q)]; N = np.cross(F[1] - F[0], F[2] - F[0]); l = np.linalg.norm(N)
            if l < 1e-6: continue
            N /= l
            if np.dot(N, F.mean(0) - cen) < 0: F, N = F[::-1], -N
            a = int(np.abs(N).argmax()); s.cara(F, N, tinte, capa, a * 2 + (N[a] < 0), co)
    def tubo(s, p, q, r0, r1, capa, tinte, n=10, tapas=True):
        p, q = np.asarray(p, float), np.asarray(q, float); tinte = lin(tinte) if isinstance(tinte, str) else np.asarray(tinte); s.np += 1
        e = (q - p) / np.linalg.norm(q - p); a = np.cross(e, [0, 0, 1] if abs(e[2]) < .9 else [1, 0, 0]); a /= np.linalg.norm(a); b = np.cross(e, a)
        d = lambda t: a * math.cos(t) + b * math.sin(t); co = rnd.random(2)
        for i in range(n):
            t, w = math.tau * i / n, math.tau * (i + 1) / n; A, B = d(t), d(w); P = [p + A * r0, p + B * r0, q + B * r1, q + A * r1]; m = (A + B) / 2
            N = np.cross(P[1] - P[0], P[2] - P[0]) if r1 > 1e-4 else np.cross(P[1] - P[0], P[3] - P[0])
            if np.dot(N, m) < 0: P = P[::-1]; Ns = [A, B, B, A][::-1]
            else: Ns = [A, B, B, A]
            k = int(np.abs(m).argmax()); s.cara(P, Ns, tinte, capa, k * 2 + (m[k] < 0), co)
        if tapas:
            for o, r, g in ((p, r0, -1), (q, r1, 1)):
                if r < .001: continue
                P = [o + d(math.tau * i / n) * r for i in range(n)]
                if np.dot(np.cross(P[1] - P[0], P[2] - P[0]), e * g) < 0: P = P[::-1]
                k = int(np.abs(e).argmax()); s.cara(P, e * g, tinte, capa, k * 2 + (e[k] * g < 0), co)

O = Obra()
VAR = lambda t, k=.12: lin(t) * (1 + rnd.uniform(-k, k)) * (1 + rnd.uniform(-.03, .03, 3))
rotz = lambda a: np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
CIAN, AMBAR = '35e0f0', 'ff9a3c'
ACERO, ACERO2, NEGRO, BLINDA = '565f68', '7a858d', '30373e', '7f8782'
PIE1, PIE2, PIE3 = '8d8171', '75695c', 'a39580'
def lados(c, m):
    """las cuatro caras verticales: centro, ancho, direccion a lo largo, normal"""
    x, y, z = c; w, h, d = m
    return [((x + w / 2, z), d, (0, 1), (1, 0)), ((x - w / 2, z), d, (0, -1), (-1, 0)), ((x, z + d / 2), w, (-1, 0), (0, 1)), ((x, z - d / 2), w, (1, 0), (0, -1))]
def pegado(o, t, n, y, u, ancho, alto, grueso, hunde, *a, **k):
    """caja apoyada en una cara: u a lo largo, sobresale 'grueso' menos 'hunde'"""
    c = (o[0] + t[0] * u + n[0] * (grueso / 2 - hunde), y, o[1] + t[1] * u + n[1] * (grueso / 2 - hunde))
    m = (abs(t[0]) * ancho + abs(n[0]) * grueso, alto, abs(t[1]) * ancho + abs(n[1]) * grueso)
    s = 'x' if n[0] else 'z'; g = n[0] + n[1]
    O.caja(c, m, *a, sin=(s + ('-' if g > 0 else '+')), **k)
# ---------------------------------------------------------------- Arca: metal y neon
def arca_bloque(c, m, neon=True, tono=ACERO):
    x, y, z = c; w, h, d = m; y0 = y - h / 2
    O.caja((x, y, z), (w - .16, h - .04, d - .16), METAL, VAR(tono, .06), .02, sin='y-')
    zoc = min(.24, h * .2); tapa = min(.16, h * .14)
    O.caja((x, y0 + zoc / 2, z), (w, zoc, d), METAL, NEGRO, .035, sin='y-')
    O.caja((x, y + h / 2 - tapa / 2, z), (w, tapa, d), HORMIGON, VAR(BLINDA, .06), .035)
    libre = h - zoc - tapa; ym = y0 + zoc + libre / 2
    for o, largo, t, n in lados(c, m):
        o = (o[0] - n[0] * .08, o[1] - n[1] * .08); k = max(1, round((largo - .3) / 1.75)); paso = (largo - .28) / k
        for i in range(k + 1): pegado(o, t, n, ym, -largo / 2 + .14 + paso * i - (.0 if 0 < i < k else 0), .2, libre, .08, .0, METAL, VAR(ACERO2, .08), b=.02)
        franja = neon and h > 1.9 and largo > 2.4
        yf = y0 + h * .74
        for i in range(k):
            u = -largo / 2 + .14 + paso * (i + .5); an = paso - .32; ab, ar = y0 + zoc + .07, y + h / 2 - tapa - .07
            if franja:
                pegado(o, t, n, yf, u, paso - .2, .13, .035, 0, METAL, NEGRO, b=.01); pegado(o, t, n, yf, u, paso - .3, .05, .05, 0, EMITE, CIAN, b=.008); trozos = [(ab, yf - .13), (yf + .13, ar)]
            else: trozos = [(ab, ar)]
            for a0, a1 in trozos:
                al = a1 - a0
                if al < .16: continue
                if rnd.random() < .27 and al > .5:
                    q = max(3, int(al / .15))
                    for j in range(q): pegado(o, t, n, a0 + al * (j + .5) / q, u, an * .8, al / q * .55, .045, 0, METAL, NEGRO if j % 2 else ACERO, b=.012)
                else:
                    pegado(o, t, n, (a0 + a1) / 2, u, an, al, .05, 0, METAL, VAR(tono, .14), b=.022)
                    if al > .6 and rnd.random() < .5: pegado(o, t, n, a1 - .16, u + an * .3, .22, .1, .07, 0, METAL, 'b98330' if rnd.random() < .5 else ACERO2, b=.012)
def arca_columna(c, m):
    x, y, z = c; w, h, d = m; y0 = y - h / 2
    O.caja(c, (w - .5, h, d - .5), METAL, ACERO, .05, sin='y- y+')
    for sx in (-1, 1):
        for sz in (-1, 1): O.caja((x + sx * (w / 2 - .22), y, z + sz * (d / 2 - .22)), (.4, h - .1, .4), METAL, VAR(ACERO2, .08), .05, sin='y- y+')
    O.caja((x, y0 + .3, z), (w + .12, .6, d + .12), HORMIGON, BLINDA, .08, sin='y-'); O.caja((x, y0 + .7, z), (w, .2, d), METAL, NEGRO, .03)
    O.caja((x, y + h / 2 - .22, z), (w + .1, .44, d + .1), METAL, ACERO2, .07)
    for o, largo, t, n in lados(c, (w - .5, h, d - .5)):
        pegado(o, t, n, y + .1, 0, .16, h - 2.0, .06, 0, METAL, NEGRO, b=.01); pegado(o, t, n, y + .1, 0, .055, h - 2.2, .085, 0, EMITE, CIAN, b=.01)
        for yy in np.arange(y0 + 1.5, y + h / 2 - .8, 1.6): pegado(o, t, n, yy, 0, w - .62, .12, .12, 0, METAL, NEGRO, b=.02)
def arca_losa(c, m, R=None, barandas=()):
    """cubierta de acero: planchas arriba, vigas abajo, canto con luz"""
    R = np.eye(3) if R is None else R; w, h, d = m; P = lambda x, y, z: np.asarray(c) + R @ np.array([x, y, z])
    O.caja(P(0, -.05, 0), (w - .1, h * .55, d - .1), METAL, NEGRO, .02, R)
    nx, nz = max(1, round(w / 2.5)), max(1, round(d / 2.5))
    for i in range(nx):
        for j in range(nz): O.caja(P(-w / 2 + w * (i + .5) / nx, h / 2 - .06, -d / 2 + d * (j + .5) / nz), (w / nx - .025, .12, d / nz - .025), CUBIERTA, VAR('5d666e', .1), .014, R, sin='y-')
    for g in (-1, 1):
        O.caja(P(0, -h * .12, g * (d / 2 - .09)), (w, h * .6, .18), METAL, ACERO2, .03, R)
        O.caja(P(0, -h * .1, g * (d / 2 + .004)), (w - .5, .05, .03), EMITE, CIAN, .006, R)
    for x in np.linspace(-w / 2 + .4, w / 2 - .4, max(2, round(w / 2.4))): O.caja(P(x, -h * .38, 0), (.2, h * .5, d - .3), METAL, ACERO, .03, R)
def caja_militar(c, m, tono=None):
    x, y, z = c; w, h, d = m; n = max(1, round(h / 1.05)); a = h / n
    for i in range(n):
        t = VAR(tono or ['4b5145', '45494c', '5a5646'][int(rnd.integers(3))], .08); yc = y - h / 2 + a * (i + .5); g = rnd.uniform(-.012, .012, 2) if i else (0, 0); cx, cz = x + g[0], z + g[1]; W, D = w - .1 - .05 * i, d - .1 - .05 * i
        O.caja((cx, yc - a * .13, cz), (W, a * .70, D), METAL, t, .05); O.caja((cx, yc + a * .34, cz), (W, a * .27, D), METAL, t * .92, .05)
        for o, largo, tt, nn in lados((cx, yc, cz), (W, a, D)):
            for u in (-largo * .33, 0, largo * .33): pegado(o, tt, nn, yc, u, .15, a - .09, .055, .005, METAL, t * .72, b=.022)
            for u in (-largo * .17, largo * .17): pegado(o, tt, nn, yc + a * .21, u, .13, .2, .05, .0, METAL, ACERO2, b=.012)
            pegado(o, tt, nn, yc - a * .12, largo * .17, .36, .09, .07, 0, METAL, NEGRO, b=.02)
            pegado(o, tt, nn, yc - a * .1, -largo * .17, .34, .2, .012, 0, METAL, 'b9b39b', b=.003)
        for sx in (-1, 1):
            for sz in (-1, 1):
                for yy in (yc - a * .42, yc + a * .42): O.caja((cx + sx * (W / 2 - .07), yy, cz + sz * (D / 2 - .07)), (.2, a * .15, .2), METAL, NEGRO, .035)
# ---------------------------------------------------------------- Ruptura: silleria, madera y hierro
def hilada(c, m, alto, largo, capa, tono, b=.03, salto=.02):
    """cinta de sillares que rodea una caja; c centro de la hilada"""
    x, y, z = c; w, d = m
    for eje, L, P in ((0, w, d), (2, d, w)):
        k = max(1, round(L / largo)); cortes = np.linspace(-L / 2, L / 2, k + 1); cortes[1:-1] += rnd.uniform(-.12, .12, k - 1) * L / k
        for g in (-1, 1):
            for i in range(k):
                u = (cortes[i] + cortes[i + 1]) / 2; an = cortes[i + 1] - cortes[i] - .012; f = rnd.uniform(0, salto); gr = .3
                if eje == 0: O.caja((x + u, y, z + g * (P / 2 - gr / 2 + f)), (an, alto - .012, gr), capa, VAR(tono), b)
                else: O.caja((x + g * (P / 2 - gr / 2 + f), y, z + u), (gr, alto - .012, an), capa, VAR(tono), b)
def rup_bloque(c, m, tono=PIE1):
    x, y, z = c; w, h, d = m; y0 = y - h / 2
    O.caja((x, y, z), (w - .08, h - .1, d - .08), PIEDRA, VAR(tono, .05), .01, sin='y-', filo=lin(tono))
    alb = min(.26, h * .24); zoc = min(.36, h * .26)
    if w < 1.6 or d < 1.6:
        L = max(w, d); k = max(1, round(L / .95)); cort = np.linspace(-L / 2, L / 2, k + 1); cort[1:-1] += rnd.uniform(-.1, .1, k - 1)
        for i in range(k):
            u = (cort[i] + cort[i + 1]) / 2; an = cort[i + 1] - cort[i] - .014; f = rnd.uniform(-.012, .012)
            O.caja((x + u, y + h / 2 - alb / 2 + f, z) if w >= d else (x, y + h / 2 - alb / 2 + f, z + u), (an, alb, d + .05) if w >= d else (w + .05, alb, an), SILLAR, VAR(PIE3), .04)
    else:
        O.caja((x, y + h / 2 - alb / 2 - .02, z), (w - .3, alb, d - .3), LOSA, VAR(PIE2, .05), .02, sin='y-'); hilada((x, y + h / 2 - alb / 2, z), (w, d), alb, .95, SILLAR, PIE3, .04, .03)
    hilada((x, y0 + zoc / 2, z), (w, d), zoc, 1.15, SILLAR, PIE2, .035, .035)
    libre = h - alb - zoc; k = max(1, round(libre / .42)); a = libre / k
    if libre > .3:
        for i in range(k):
            for sx in (-1, 1):
                for sz in (-1, 1):
                    A, B = (.62, .36) if i % 2 else (.36, .62); O.caja((x + sx * (w / 2 - A / 2 + .012), y0 + zoc + a * (i + .5), z + sz * (d / 2 - B / 2 + .012)), (A, a - .012, B), SILLAR, VAR(PIE3), .03)
def rup_columna(c, m, tono=PIE1):
    x, y, z = c; w, h, d = m; y0 = y - h / 2; O.caja((x, y0 + .22, z), (w + .16, .44, d + .16), SILLAR, VAR(PIE2), .07, sin='y-'); O.caja((x, y0 + .55, z), (w + .04, .22, d + .04), SILLAR, VAR(PIE3), .06)
    O.caja((x, y + h / 2 - .16, z), (w + .16, .32, d + .16), SILLAR, VAR(PIE3), .06); O.caja((x, y + h / 2 - .42, z), (w + .04, .2, d + .04), SILLAR, VAR(PIE2), .05)
    k = max(1, round((h - 1.18) / .55)); a = (h - 1.18) / k
    for i in range(k): f = rnd.uniform(-.02, .02); O.caja((x, y0 + .66 + a * (i + .5), z), (w - .14 + f, a - .01, d - .14 + f), SILLAR, VAR(tono, .14), .045)
def rup_losa(c, m, R=None):
    R = np.eye(3) if R is None else R; w, h, d = m; P = lambda x, y, z: np.asarray(c) + R @ np.array([x, y, z])
    k = round(w / .46)
    for i in range(k): O.caja(P(-w / 2 + w * (i + .5) / k, h / 2 - .05 + rnd.uniform(-.008, .004), 0), (w / k - .015, .1, d - .5), MADERA, VAR('6d5138', .2), .014, R, sin='y-', corre=rnd.random(2))
    for g in (-1, 1): O.caja(P(0, 0, g * (d / 2 - .15)), (w, h, .3), MADERA, VAR('4c3626'), .04, R)
    for g in (-1, 1):
        for x in np.linspace(-w / 2 + .5, w / 2 - .5, max(2, round(w / 2.2))): O.caja(P(x, .04, g * (d / 2 + .004)), (.12, h * .8, .05), METAL, NEGRO, .012, R)
    for z in np.linspace(-d / 2 + .9, d / 2 - .9, max(2, round(d / 2.2))): O.caja(P(0, -h * .1, z), (w - .1, h * .55, .26), MADERA, VAR('4a3524'), .03, R)
def cajon(c, m):
    x, y, z = c; w, h, d = m; n = max(1, round(h / 1.1)); a = h / n
    for i in range(n):
        yc = y - h / 2 + a * (i + .5); W, D = w - .06 - .06 * i, d - .06 - .06 * i; O.caja((x, yc, z), (W - .1, a - .04, D - .1), MADERA, VAR('7a5a3b'), .02)
        for o, largo, t, nn in lados((x, yc, z), (W - .1, a, D - .1)):
            for g in (-1, 1): pegado(o, t, nn, yc + g * (a / 2 - .1), 0, largo + .08, .17, .06, 0, MADERA, VAR('5f442b'), b=.016); pegado(o, t, nn, yc, g * (largo / 2 - .06), .17, a - .4, .055, 0, MADERA, VAR('5f442b'), b=.016)
            pegado(o, t, nn, yc, 0, .15, a - .4, .05, 0, MADERA, VAR('5f442b'), b=.016)
        for sx in (-1, 1):
            for sz in (-1, 1):
                for g in (-1, 1): O.caja((x + sx * (W / 2 - .09), yc + g * (a / 2 - .1), z + sz * (D / 2 - .09)), (.2, .19, .2), METAL, '2b2a29', .02)
def arco(x, z0, z1, y0, grosor, tope, tono=PIE1):
    """arco de medio punto a lo largo de z entre dos pilares; relleno hasta 'tope'"""
    zc, r = (z0 + z1) / 2, abs(z1 - z0) / 2 - grosor / 2; n = 17; g = .62; h = grosor / 2
    for i in range(n):
        a, b = math.pi * i / n + .006, math.pi * (i + 1) / n - .006; f = rnd.uniform(-.02, .03); e = h + .05 + rnd.uniform(0, .03); R = r + g + (.16 if i == n // 2 else 0)
        q = lambda ang, rr, xx: (xx, y0 + math.sin(ang) * rr, zc + math.cos(ang) * rr)
        O.hexa([q(a, r + f, x - e), q(b, r + f, x - e), q(b, r + f, x + e), q(a, r + f, x + e), q(a, R, x - e), q(b, R, x - e), q(b, R, x + e), q(a, R, x + e)], SILLAR, VAR(PIE3, .16))
    R = r + g; ang = np.linspace(0, math.pi, 15); L = abs(z1 - z0) / 2 + h
    for i in range(14):  # timpano sobre el arco
        a, b = ang[i], ang[i + 1]; za, zb = math.cos(a) * R, math.cos(b) * R; ya, yb = y0 + math.sin(a) * R, y0 + math.sin(b) * R
        for s in (1, -1):
            xx = x + s * h * .86; P = np.array([[xx, ya, zc + za], [xx, tope, zc + za], [xx, tope, zc + zb], [xx, yb, zc + zb]]); N = np.array([s, 0, 0.])
            if np.dot(np.cross(P[1] - P[0], P[2] - P[0]), N) < 0: P = P[::-1]
            O.np += 0; O.cara(P, N, lin(tono), PIEDRA, 0 if s > 0 else 1)
    for s in (1, -1):
        O.caja((x, (y0 + tope) / 2, zc + s * (R + (L - R) / 2)), (grosor * .86, tope - y0, max(.02, L - R)), PIEDRA, lin(tono), .01)
def dintel(c, m, piedra=True):
    x, y, z = c; w, h, d = m
    if piedra:
        O.caja(c, (w - .1, h - .1, d - .1), PIEDRA, lin(PIE1), .02); hilada((x, y + h / 2 - .15, z), (w + .16, d + .1), .3, 1.0, SILLAR, PIE3, .04); hilada((x, y - h / 2 + .14, z), (w + .06, d), .28, 1.2, SILLAR, PIE2, .035)
        for u in np.arange(-d / 2 + .45, d / 2 - .2, 1.15): O.caja((x, y + h / 2 + .24, z + u), (w + .02, .48, .62), SILLAR, VAR(PIE1), .05, sin='y-')
    else:
        O.caja(c, (w - .3, h - .16, d), METAL, ACERO, .05); O.caja((x, y + h / 2 - .1, z), (w, .2, d + .1), METAL, ACERO2, .05); O.caja((x, y - h / 2 + .1, z), (w, .2, d + .1), METAL, ACERO2, .05)
        for g in (-1, 1):
            O.caja((x + g * (w / 2 - .13), y, z), (.04, .07, d - .6), EMITE, CIAN, .01)
            for u in np.arange(-d / 2 + .8, d / 2 - .3, 1.5): O.caja((x + g * (w / 2 - .12), y, z + u), (.14, h - .34, .2), METAL, NEGRO, .03)
G = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../juego/fisica21.json'))); usadas = set()
def hacer():
    for i, r in enumerate(G):
        x, y, z, w, h, d, a, t = r; c, m = (x, y, z), (w, h, d); arca = x < -.5 or (abs(x) <= .5 and z > 5); usadas.add(i)
        fuste = abs(w - 1.72) < .02 and abs(d - 1.72) < .02
        if abs(x) > 90 or abs(z) > 45 or (h == .88 and abs(a) < .001 and t == 1 and d in (62, 14)): usadas.discard(i) if t == 2 else None; continue
        if -4 < y < -2.9 and t == 1 and abs(z) < 31 and z > 25: usadas.discard(i); continue
        if h == .88 and t == 1 and d == 14: continue  # rampas laterales: van con el suelo
        if abs(a) > .01 and d < 5: (arca_losa if arca else rup_losa)(c, m, rotz(a)); continue
        if t == 0 and abs(y - .49) < .01 or abs(y + 1.76) < .01 or (abs(y + .12) < .01): usadas.discard(i); muro_borde(c, m, arca); continue
        if fuste: (arca_columna if arca and abs(z) < 30 else rup_columna)(c, m); continue
        if t == 1 and w == 1.85 and h == 2:
            dintel(c, m); pil = [q for q in G if abs(q[0] - x) < .1 and q[3] == 1.72 and q[5] == 1.72 and abs(abs(q[2] - z) - (d / 2 - 0)) < 1.3]
            zs = sorted(q[2] for q in pil); arco(x, zs[0], zs[-1], pil[0][1] + pil[0][4] / 2, 1.72, y - h / 2); continue
        if t == 1 and abs(x) in (30, 12): dintel(c, m, not arca); continue
        if t == 1 and x == 0 and y == 11: fronton(c, m); continue
        if t == 1 and h in (1.06, 1.18): (arca_losa if arca else rup_losa)(c, m); continue
        if t == 1: (arca_bloque if arca else rup_bloque)(c, m); continue
        if abs(x) == 83: porton(c, m, arca); continue
        if abs(x) == 88: torre_salida(c, m, arca); continue
        if x == 0 and abs(z) == 20: pedestal(c, m, z > 0); continue
        if x == 0 and z == 0: obelisco(c, m); continue
        if abs(w - 2.23) < .02: (caja_militar if arca else cajon)(c, m); continue
        (arca_bloque if arca else rup_bloque)(c, m)
def muro_borde(c, m, arca):
    x, y, z = c; w, h, d = m; n = 1 if z < 0 else -1  # la cara vista mira al puente
    O.caja(c, (w, h, d - .06), PIEDRA, lin(PIE2), .01, corre=(0, 0))
    ya = y + h / 2
    for u in np.arange(-w / 2 + .5, w / 2, 1.0): O.caja((x + u, ya - .13, z), (.985, .28, d + .14), SILLAR, VAR(PIE3), .04)
    for u in np.arange(-w / 2 + 1.5, w / 2 - .5, 4.0): O.caja((x + u, y, z), (.7, h - .3, d + .3), SILLAR, VAR(PIE1), .05)
def fronton(c, m):
    x, y, z = c; w, h, d = m; O.caja((x, y - h * .28, z), (w, h * .44, d), SILLAR, lin(PIE1), .05); O.caja((x, y - h * .02, z), (w + .5, .24, d + .5), SILLAR, lin(PIE3), .06); O.caja((x, y + h * .12, z), (w + .3, .2, d + .3), SILLAR, lin(PIE2), .05)
    b = y + h * .2; t = b + 3.4; L, D = w / 2 + .4, d / 2 + .3
    O.hexa([(x - L, b, z - D), (x + L, b, z - D), (x + L, b, z + D), (x - L, b, z + D), (x - .02, t, z - D), (x + .02, t, z - D), (x + .02, t, z + D), (x - .02, t, z + D)], SILLAR, PIE1)
    for s in (-1, 1):
        an = math.atan2(3.4, L) * -s; O.caja((x + s * L / 2, (b + t) / 2 + .12, z), (math.hypot(L, 3.4) + .3, .26, d + 1.0), TEJA, '7a3a2c', .05, rotz(an))
def pedestal(c, m, cian):
    x, _, z = c; col = CIAN if cian else AMBAR
    for r, y0, y1, t in ((3.3, 0, .1, NEGRO), (2.3, .1, .24, ACERO2), (1.25, .24, .46, ACERO)): O.tubo((x, y0, z), (x, y1, z), r, r - .06, CUBIERTA if y0 else HORMIGON, t, 32)
    for r in (2.75, 1.75):
        for i in range(24):
            a = math.tau * i / 24; b = math.tau * (i + .72) / 24; yy = .102 if r > 2.4 else .242; q = lambda t, rr: (x + math.cos(t) * rr, yy + .006, z + math.sin(t) * rr); P = np.array([q(a, r), q(a, r + .07), q(b, r + .07), q(b, r)]); P = P if np.cross(P[1] - P[0], P[2] - P[0])[1] > 0 else P[::-1]; O.np += 1; O.cara(P, (0, 1, 0), lin(col), EMITE, 2)
    for i in range(6):
        a = math.tau * i / 6 + .3; R = np.array([[math.cos(a), 0, -math.sin(a)], [0, 1, 0], [math.sin(a), 0, math.cos(a)]]); R = R @ rotz(.55); O.caja((x + math.cos(a) * 1.42, .55, z + math.sin(a) * 1.42), (.28, .95, .34), METAL, ACERO2, .05, R); O.caja((x + math.cos(a) * 1.30, .68, z + math.sin(a) * 1.30), (.05, .62, .08), EMITE, col, .01, R)
def obelisco(c, m):
    x, y, z = c; w, h, d = m; rup_bloque((x, .9, z), (w, 1.8, d)); O.caja((x, 2.05, z), (w - .7, .5, d - .7), SILLAR, PIE3, .08)
    for i in range(4):
        s = 1 - i * .13; O.caja((x, 2.3 + .56 * (i + .5), z), ((w - 1.3) * s, .55, (d - 1.3) * s), SILLAR, VAR(PIE1), .05)
    for o, L, t, n in lados((x, 3.4, z), (w - 1.72, 2, d - 1.72)): pegado(o, t, n, 3.2, 0, .12, 1.7, .2, .02, EMITE, CIAN if n[0] < 0 or n[1] > 0 else AMBAR, b=.01)
def porton(c, m, arca):
    x, y, z = c; w, h, d = m; s = 1 if x > 0 else -1
    if y > 7:  # techo de la salida
        O.caja(c, (w - .1, h - .1, d - .1), METAL if arca else PIEDRA, NEGRO if arca else PIE2, .04)
        if arca:
            for u in np.linspace(-w / 2 + .5, w / 2 - .5, 7): O.caja((x + u, y - h / 2 - .1, z), (.34, .5, d - 2.4), METAL, ACERO, .05); 
            for zz in (-3.4, 3.4): O.caja((x, y - h / 2 - .06, zz), (w - 1.2, .06, .16), EMITE, 'bfeff5', .01)
        else:
            for u in np.linspace(-w / 2 + .5, w / 2 - .5, 9): O.caja((x + u, y - h / 2 - .12, z), (.36, .5, d - 2.4), MADERA, VAR('4a3524'), .04)
        return
    g = 1 if z > 0 else -1; zi = z - g * d / 2  # cara interior
    if arca:
        O.caja(c, (w, h, d - .1), METAL, NEGRO, .04, sin='y-')
        for u in np.arange(-w / 2 + 1.0, w / 2, 1.95):
            for y0, a in ((.95, 1.7), (2.95, 2.0), (5.2, 2.1)): O.caja((x + u, y0, zi - g * .02), (1.82, a, .12), METAL, VAR(ACERO, .16), .045)
            O.caja((x + u + .97, h / 2, zi - g * .09), (.24, h, .26), METAL, ACERO2, .06, sin='y-')
        O.caja((x, 1.93, zi - g * .1), (w - .4, .06, .04), EMITE, CIAN, .01); O.caja((x, .14, zi - g * .12), (w, .28, .3), HORMIGON, BLINDA, .06, sin='y-')
        O.tubo((x - w / 2, 6.6, zi - g * .34), (x + w / 2, 6.6, zi - g * .34), .13, .13, METAL, 'a15f2a', 10); O.tubo((x - w / 2, 6.25, zi - g * .3), (x + w / 2, 6.25, zi - g * .3), .09, .09, METAL, ACERO2, 10)
    else:
        O.caja(c, (w, h, d - .1), PIEDRA, PIE2, .02, sin='y-')
        for u in np.arange(-w / 2 + .8, w / 2, 3.1): O.caja((x + u, h / 2, zi - g * .1), (.75, h, .34), SILLAR, VAR(PIE1), .06, sin='y-')
        for u in np.arange(-w / 2 + .5, w / 2, 1.0): O.caja((x + u, .2, zi - g * .07), (.985, .4, .22), SILLAR, VAR(PIE2), .05, sin='y-')
    xb = x - s * (w / 2 + .02)  # marco que da al puente
    if arca:
        for yy, a in ((1.1, 2.2), (3.4, 2.2), (5.7, 2.2)): O.caja((xb, yy, z - g * .1), (.55, a - .06, d + .5), METAL, VAR(ACERO2, .08), .1)
        O.caja((xb - s * .28, 3.4, zi - g * .02), (.06, 3.6, .16), EMITE, CIAN, .02); O.caja((xb, 7.6, g * 3.9), (.62, 1.0, 8.3), METAL, ACERO, .1); O.caja((xb - s * .32, 7.55, g * 3.6), (.05, .1, 6.4), EMITE, CIAN, .01)
    else: rup_columna((xb, h / 2, z), (.7, h, d + .4)); O.caja((xb, 7.75, g * 4.0), (.8, 1.2, 8.4), SILLAR, PIE1, .08)
def torre_salida(c, m, arca):
    x, y, z = c; w, h, d = m
    if arca:
        arca_columna(c, m)
        for yy in (3.2, 6.6, 10): O.caja((x, yy, z), (w + .1, .3, d + .1), METAL, NEGRO, .05)
    else:
        rup_bloque(c, m)
        for yy in (4.2, 8.4): hilada((x, yy, z), (w + .1, d + .1), .3, 1.1, SILLAR, PIE3, .05)
        for u in np.arange(-2, 2.1, 1.33):
            for g in (-1, 1): O.caja((x + u, y + h / 2 + .4, z + g * 2.2), (.75, .8, .5), SILLAR, VAR(PIE1), .05); O.caja((x + g * 2.2, y + h / 2 + .4, z + u), (.5, .8, .75), SILLAR, VAR(PIE1), .05)
def suelos():
    """losas grandes del puente, cubierta metalica en la orilla del Arca y rampas de las orillas"""
    def plano(P, capa, tinte, corre=(0, 0)):
        P = np.asarray(P, float); N = np.cross(P[1] - P[0], P[2] - P[0]); N /= np.linalg.norm(N)
        if N[1] < 0: P, N = P[::-1], -N
        O.np += 1; O.cara(P, N, lin(tinte), capa, 2, corre)
    X = [-90, -80, -70, -60, -50, -40, -30, -20, -10, 0, 10, 20, 30, 40, 50, 60, 70, 80, 90]; Zs = np.linspace(-31, 31, 8)
    for i in range(len(X) - 1):
        for j in range(7): a = X[i] < -56; plano([(X[i], 0, Zs[j]), (X[i + 1], 0, Zs[j]), (X[i + 1], 0, Zs[j + 1]), (X[i], 0, Zs[j + 1])], CUBIERTA if a else LOSA, '5a636a' if a else '877d70')
    for r in G:
        x, y, z, w, h, d, a, t = r
        if h != .88 or t != 1 or d != 14: continue
        R = rotz(a)
        for k in range(max(1, round(w / 8))):
            n = max(1, round(w / 8)); u0, u1 = -w / 2 + w * k / n, -w / 2 + w * (k + 1) / n
            for z0, z1 in ((-7, 0), (0, 7)): plano([np.array([x, y, z]) + R @ np.array(q) for q in ((u0, .44, z0), (u1, .44, z0), (u1, .44, z1), (u0, .44, z1))], CUBIERTA if x < -65 else LOSA, '5a636a' if x < -65 else '7d7468')
    # junta entre mundos: borde de acero y canaletas
    O.caja((-56, .012, 0), (.7, .05, 62), METAL, 'a07427', .012, sin='y-')
    for x in (-56.6, -55.4): O.caja((x, .02, 0), (.12, .06, 62), METAL, NEGRO, .015, sin='y-')
    for z in (-6.7, 6.7):
        for x in np.arange(-54.5, 89, 2.0): O.caja((x, .006, z), (1.94, .035, .5), METAL, VAR('3a3835', .15), .01, sin='y-')
    for x in range(-86, -57, 5):
        for g in (-1, 1): R = np.array([[math.cos(g * .5), 0, math.sin(g * .5)], [0, 1, 0], [-math.sin(g * .5), 0, math.cos(g * .5)]]); O.caja((x, .012, g * 2.3), (2.2, .03, .16), EMITE, CIAN, .008, R, sin='y-')
    for z in (-30.6, 30.6):
        for x in np.arange(-89.4, 90, 1.2):
            if abs(abs(x) - 57) > 9 and abs(abs(x) - 17) > 8: pass
def viejo():
    """lo que no se rehace (castillo, torres, viaducto, acantilados) pasa al material nuevo"""
    from base import mapa
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    nuevas = [G[i] for i in usadas]; suelo = [r for r in G if r[4] == .88]; n0 = 0; q0 = 0
    for q, v, c, u, f in mapa(lambda q: 'SuperHero' not in q['ruta'] and 'Rastrillo' not in q['nombre'] and q['mat'].split('/')[-1] in ('Ocaso.gdshader', 'Fachada.gdshader', 'Via01.gdshader', 'Estratos.gdshader') and q['nombre'] != 'Zona_0_4_'):
        w, inv = np.unique(np.round(v, 3), axis=0, return_inverse=True); g = inv.ravel()[f]; m = coo_matrix((np.ones(len(g) * 2), (np.r_[g[:, 0], g[:, 1]], np.r_[g[:, 1], g[:, 2]])), shape=(len(w), len(w))); _, lab = connected_components(m, False); lf = lab[g[:, 0]]
        sh = q['mat'].split('/')[-1]; extra = q['tipo'] in (1, 2, 3, 5, 6) or q['nombre'] in ('Viaducto',) or q['nombre'].startswith('@') or 'arte' in q['ruta']
        for k in np.unique(lf):
            F = f[lf == k]; P = v[F]; lo, hi = P.min((0, 1)), P.max((0, 1)); q0 += len(F); cen = (lo + hi) / 2
            if sh == 'Ocaso.gdshader':
                dentro = any(abs(r[6]) < .01 and all(lo[a] >= r[a] - r[3 + a] / 2 - .5 and hi[a] <= r[a] + r[3 + a] / 2 + .5 for a in range(3)) for r in nuevas)
                rampa = any(abs(r[6]) > .01 and r[5] < 5 and abs(cen[0] - r[0]) < r[3] / 2 + .5 and abs(cen[2] - r[2]) < r[5] / 2 + .6 and abs(cen[1] - (r[1] + (cen[0] - r[0]) * math.tan(r[6]))) < 1.1 and hi[1] - lo[1] < 5.2 for r in nuevas)
                piso = hi[1] - lo[1] < 1.3 and any(abs(cen[0] - r[0]) <= r[3] / 2 + .1 and abs(cen[2] - r[2]) <= r[5] / 2 + .1 and abs(cen[1] - (r[1] + .44 + (cen[0] - r[0]) * math.tan(r[6]))) < (.7 if abs(r[6]) > .01 else .34) for r in suelo) and abs(cen[2]) < 44.3 and hi[1] - lo[1] < .8
                portico = 75.8 < abs(cen[0]) < 91 and abs(cen[2]) < 17 and hi[1] < 14 and q['tipo'] in (0, 6)
                if dentro or rampa or piso or portico: continue
            nn = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); L = np.linalg.norm(nn, axis=1); ok = L > 1e-7
            col = c[F].mean(1) if c is not None else np.tile([.3, .27, .24, .5], (len(F), 1))
            for i in np.where(ok)[0]:
                N = -nn[i] / L[i]; T = P[i][::-1]; C = col[i]; a = int(np.abs(N).argmax()); r, gg, b = C[:3]; A = C[3]; lum = max(r, gg, b)
                if sh == 'Estratos.gdshader' : capa, t = ROCA, lin('6d625c')
                elif sh == 'Fachada.gdshader': capa, t = (TEJA, lin('46505c')) if .25 < N[1] < .97 and cen[1] > 12 else (PIEDRA, lin('70675e'))
                elif sh == 'Via01.gdshader': capa, t = METAL, lin(ACERO)
                elif (extra and (A > .954 or .61 < A < .66)) or (not extra and A > .8): capa, t = EMITE, (lin(CIAN) if b > r else lin(AMBAR))
                elif b > r + .01: capa, t = METAL, np.clip(C[:3] * .8, .02, .3)
                elif r > gg * 2.1 and lum < .4: capa, t = (TEJA if N[1] > .15 else PIEDRA), lin('6a2f26') if N[1] > .15 else lin(PIE2)
                elif extra and .268 < A < .36: capa, t = MADERA, lin('5f452e')
                elif cen[1] < -8: capa, t = ROCA, lin('5b524d')
                else: capa, t = (SILLAR if hi[1] - lo[1] < 1.2 else PIEDRA), np.clip(lin(PIE1) * (.7 + .6 * lum / .5), .03, .5)
                O.np = 10 ** 6 + n0; O.cara(T, N, t, capa, a * 2 + (N[a] < 0)); lej = abs(cen[0]) > 94 or abs(cen[2]) > 48
                if lej and capa != EMITE: O.uv[-1] = O.uv[-1] * (.34 if capa in (PIEDRA, ROCA, SILLAR) else .6)
            n0 += 1
    print('viejo: componentes', n0, 'de triangulos', q0)
def adornos():
    """detalle sin colision: escombro al pie de los muros, estandartes y braseros en el lado Ruptura"""
    for i in range(190):
        x = rnd.uniform(-52, 88); g = rnd.choice([-1, 1]); z = g * (30.45 - abs(rnd.normal(0, .35)))
        if abs(abs(x) - 57) < 9 or abs(abs(x) - 17) < 8: continue
        e = rnd.uniform(.10, .34); a, b = rnd.uniform(0, 3.1, 2); R = np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]]) @ rotz(b * .25)
        O.caja((x, e * .22, z), (e * 1.3, e * .7, e), SILLAR, VAR(PIE1), .03, R)
    def tela(x, y, z, w, h, eje):
        n = 5
        for lado in (1, -1):
            for j in range(n):
                y0, y1 = y - h * j / n, y - h * (j + 1) / n; f = lambda k: .10 * math.sin(k * 1.7 + x); w0 = w; q = []
                for u, yy, k in ((-w0 / 2, y0, j), (w0 / 2, y0, j), (w0 / 2, y1, j + 1), (-w0 / 2, y1, j + 1)): q.append((x + f(k), yy, z + u) if eje == 0 else (x + u, yy, z + f(k)))
                N = np.array([lado, 0, 0]) if eje == 0 else np.array([0, 0, lado]); P = np.array(q)
                if np.dot(np.cross(P[1] - P[0], P[2] - P[0]), N) < 0: P = P[::-1]
                O.np += 1; O.cara(P + N * .01, N, lin('6b1d18') * (1 - .1 * (j % 2)), MADERA, (0 if eje == 0 else 4) + (lado < 0))
        O.caja((x, y + .04, z), (.10, .10, w + .3) if eje == 0 else (w + .3, .10, .10), MADERA, '3c2a1d', .03)
    for x, z in ((8.98, -8.98), (8.98, -31.02)): pass
    for x in (26, 47):
        for z in (-32.45, -43.15): tela(x - .98, 7.0, z, 1.1, 2.6, 0)
    for x, z in ((-7, -39.3), (7, -39.3), (-2.3, -39.3), (2.3, -39.3)): tela(x, 9.6, z, 1.3, 3.4, 2)
    for x, z in ((74.9, -9.6), (74.9, 9.6), (11.0, -11.6), (11.0, -28.4), (-11, -11.6)):
        O.tubo((x, 0, z), (x, 1.0, z), .05, .05, METAL, '2a2724', 8); O.tubo((x, 1.0, z), (x, 1.32, z), .14, .34, METAL, '35302b', 10)
        for i in range(5): a = 1.256 * i; O.caja((x + math.cos(a) * .13, 1.33, z + math.sin(a) * .13), (.17, .12, .15), EMITE, 'ff7a24', .0, rotz(a * .3))
def rejas():
    """compuertas moviles de las dos salidas; origen en su centro, se guardan con pieza >= 2e6"""
    a = O.k, len(O.f)
    for s in (-1, 1):
        O.np = 2 * 10 ** 6 + (s > 0) * 10 ** 5; x = s * 76.6
        if s < 0:
            O.caja((x, 3.6, 0), (.3, 7.2, 13.6), METAL, NEGRO, .04)
            for z in np.arange(-5.95, 6, 1.7):
                for y, h in ((1.15, 2.1), (3.5, 2.4), (5.9, 2.2)): O.caja((x, y, z), (.44, h, 1.58), METAL, VAR(ACERO, .14), .05)
            for y in (2.27, 4.77): O.caja((x, y, 0), (.47, .07, 13.4), EMITE, CIAN, .01)
        else:
            for z in np.arange(-6.6, 6.7, .55): O.caja((x, 3.6, z), (.13, 7.2, .13), METAL, '2f2b28', .03)
            for y in np.arange(.5, 7.2, .95): O.caja((x, y, 0), (.2, .16, 13.5), METAL, '3a332d', .03)
if __name__ == '__main__':
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    suelos(); hacer(); adornos(); print('nuevo triangulos', len(O.f)); a = len(O.f); viejo(); print('viejo triangulos', len(O.f) - a, 'total', len(O.f), 'vertices', O.k)
    rejas(); np.savez(os.environ['OCASO'] + '/ocaso/obra.npz', v=np.concatenate(O.v), v2=np.concatenate(O.v2), bis=np.array(O.bis), n=np.concatenate(O.n), uv=np.concatenate(O.uv), c=np.concatenate(O.c), f=np.array(O.f), eje=np.array(O.eje), pieza=np.array(O.pieza))
