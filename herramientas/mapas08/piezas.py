import os
"""Constructor de mallas compartido por los mapas 1 a 6 (nacio en ocaso08/obra.py)."""
import json, math, sys, numpy as np
rnd = np.random.default_rng(8)
PIEDRA, SILLAR, LOSA, METAL, HORMIGON, TEJA, MADERA, ROCA, CUBIERTA, CHAPA, ASFALTO, YESO, AZULEJO, TIERRA, CESPED, EMITE = range(16)
TESELA = {PIEDRA: 2.6, SILLAR: 3.2, LOSA: 5.2, METAL: 3.0, HORMIGON: 3.6, TEJA: 3.0, MADERA: 2.2, ROCA: 9.0, CUBIERTA: 3.0, CHAPA: 2.6, ASFALTO: 4.0, YESO: 3.4, AZULEJO: 1.7, TIERRA: 3.4, CESPED: 3.2, EMITE: 1.0}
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

O = None
VAR = lambda t, k=.12: lin(t) * (1 + rnd.uniform(-k, k)) * (1 + rnd.uniform(-.03, .03, 3))
rotz = lambda a: np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
CIAN, AMBAR = '35e0f0', 'ff9a3c'
ACERO, ACERO2, NEGRO, BLINDA = '565f68', '7a858d', '30373e', '7f8782'
PIE1, PIE2, PIE3 = '8d8171', '75695c', 'a39580'
def repetidas(v, f, pieza, pares=60000):
    """caras tapadas por otra igual en el mismo plano (el mapa viejo dibujaba dos veces algunas piezas): se queda la primera"""
    P = v[f].astype(np.float64); N = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); l = np.linalg.norm(N, axis=1); N /= np.maximum(l, 1e-12)[:, None]; d = (N * P[:, 0]).sum(1); fuera = np.zeros(len(f), bool)
    from collections import defaultdict
    G = defaultdict(list); kn = np.round(N * 50).astype(int); kd = np.round(d / .02).astype(int)
    for i in np.flatnonzero(l > 1e-9): G[(*kn[i], kd[i])].append(i)
    W = np.array([[1, 1, 1], [.9, .05, .05], [.05, .9, .05], [.05, .05, .9]]) / np.array([[3.], [1], [1], [1]])
    for (a, b, c, e), I in G.items():
        J = np.array(sorted(I + G.get((a, b, c, e - 1), []) + G.get((a, b, c, e + 1), []))) if True else None
        if len(J) < 2: continue
        ej = [z for z in range(3) if z != int(np.abs(N[I[0]]).argmax())]; Q = P[J][:, :, ej]; lo, hi = Q.min(1), Q.max(1); cel = defaultdict(list)
        for i in sorted(I):
            q = P[i][:, ej]; s = W @ q; m = (lo <= q.max(0) - 1e-3).all(1) & (hi >= q.min(0) + 1e-3).all(1) & (J < i) & (pieza[J] != pieza[i]) & ~fuera[J] & (np.abs(d[J] - d[i]) < .006)
            if not m.any(): continue
            T = Q[m]; A, B, C = T[:, 0], T[:, 1], T[:, 2]; x = lambda p, q_, r: (q_[..., 0] - p[..., 0]) * (r[..., 1] - p[..., 1]) - (q_[..., 1] - p[..., 1]) * (r[..., 0] - p[..., 0])
            s1 = s[:, None]; w0, w1, w2 = x(A[None], B[None], s1), x(B[None], C[None], s1), x(C[None], A[None], s1); t = 1e-4; den = ((w0 >= -t) & (w1 >= -t) & (w2 >= -t)) | ((w0 <= t) & (w1 <= t) & (w2 <= t))
            if den.any(1).all(): fuera[i] = True
    return fuera
