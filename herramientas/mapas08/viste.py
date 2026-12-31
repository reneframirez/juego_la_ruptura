"""Pasa la geometria visible de un mapa al material nuevo: bisela las cajas, asigna capa y color, separa carteles, agua y fuego.
uso: MAPAS=<trabajo> VOLCADO=<volcado> python viste.py <mapa>   sale <trabajo>/m<mapa>/ocaso/obra.npz + sitios.json"""
import json, os, sys, numpy as np
from collections import Counter
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
import piezas as K; from piezas import *; from config import MAPAS, carpeta
M = int(sys.argv[1]); C = MAPAS[M]; D = carpeta(M) + '/'; V = os.environ['VOLCADO'] + '/%d/' % M; O = K.O = Obra(); O.emi = []; O.uvr = []
FUEGO, ROT, cuenta = [], [], Counter(); W, H = C['w'], C['h']
def lee(filtro):
    L = json.load(open(V + 'mapa.json')); B = open(V + 'mapa.bin', 'rb').read()
    for q in L:
        if not filtro(q): continue
        o = int(q['pos']); n = q['v']; v = np.frombuffer(B, np.float32, n * 3, o).reshape(-1, 3); o += n * 12; c = u = None
        if q['c']: c = np.frombuffer(B, np.float32, n * 4, o).reshape(-1, 4); o += n * 16
        if q['u']: u = np.frombuffer(B, np.float32, n * 2, o).reshape(-1, 2); o += n * 8
        i = np.frombuffer(B, np.int32, q['i'], o) if q['i'] else np.arange(n)
        for t in q['t']: yield q, (v @ np.array(t[:9]).reshape(3, 3) + np.array(t[9:])).astype(np.float32), c, u, i.reshape(-1, 3)
def leer(filtro):
    """como lee, pero junta las zonas del mismo tipo: el corte por zonas partia cajas en dos mitades"""
    Z = {}
    for q, v, c, u, f in lee(filtro):
        if not q['nombre'].startswith('Zona') or q['tipo'] == 4: yield q, v, c, u, f; continue
        z = Z.setdefault(q['tipo'], [q, [], [], [], 0]); z[1].append(v); z[2].append(c); z[3].append(f + z[4]); z[4] += len(v)
    for q, v, c, f, _ in Z.values(): yield q, np.concatenate(v), np.concatenate(c), None, np.concatenate(f)
def sat(c, s):
    """color de pintura creible: menos saturado, negros levantados y sin tonos chillones"""
    c = np.clip(np.asarray(c, float), 0, 1); g = c @ np.array([.3, .5, .2]); q = g + (c - g) * s * .80; q = np.clip(q, .006, 1); l = q @ np.array([.3, .5, .2]); q = q * (.80 * l ** .80 / max(l, 1e-4)); return np.clip(q * min(1, .40 / q.max()), .012, .42)
def material(tipo, A, c, N, lo, hi, cen):
    """-> capa, tinte lineal. A es la clase de material del mapa viejo (alfa del color de vertice)"""
    c = np.asarray(c[:3], float); r, g, b = c; m = np.sort(hi - lo); plano = abs(N[1]) > .7; sube = N[1] > .2; grande = m[1] > 1.6; lum = c @ np.array([.3, .5, .2]); cal = r > b * 1.35
    if A > .954 or (tipo == 0 and A > .8):
        if m[1] > .42 and m[2] > 2.5 and tipo != 3: return METAL, sat(c, .5) * .45 + .01   # placas grandes: metal con dos tubos de luz en los bordes
        return EMITE, np.clip(c, .03, 1)
    if .80 < A <= .88: return METAL, sat(c, .7) * .6
    if A > .88: return YESO, sat(c, .8) * .9
    if .16 < A < .24:
        if N[1] > .8 and m[1] > 4: return 'AGUA', c
        return CUBIERTA, np.array([.035, .05, .06])
    if .26 < A < .38: return MADERA, sat(c * 1.1, .52)
    if .68 < A < .80:
        if M == 1 and grande and not plano: return CHAPA, sat(c, .82) * .95
        if M == 1 and grande and sube: return CHAPA, sat(c, .82) * .8
        if M == 3 and tipo in (-1, 2): return (TEJA if sube else METAL), sat(c, .5) * .8
        if M == 5 and grande: return (TEJA if sube else CHAPA), sat(c, .6) * .8
        if M == 4 and grande and m[1] > 3: return HORMIGON, sat(c * 1.4, .5) + .03
        return METAL, sat(c * 1.25, .7) + .012
    if .40 < A < .62:
        if M == 1: return HORMIGON, sat(c, .5) * .62
        if M == 2:
            if not plano and grande and lum > .06: return AZULEJO, sat(c, .45) * 1.15 + .03
            return HORMIGON, sat(c, .5) * .9 + .03
        if M == 3: return ((PIEDRA if m[2] > 2.2 else SILLAR), sat(c, .62) * .72)
        if M == 4: return HORMIGON, sat(c * 1.2, .5) + .03
        if M == 5:
            if tipo == 3: return CESPED, sat(c, .8)
            return (ROCA if m[1] > .8 else SILLAR), sat(c, .55) * .8 + .01
    if A < .16:
        if M == 1:
            if cal and lum > .30 and grande: return YESO, sat(c, .5) * .72
            if r > g * 1.7 and grande: return CHAPA, sat(c, .72) * .85
            return METAL, sat(c, .75) * .9 + .01
        if M == 2: return METAL, sat(c, .72) * .9 + .012
        if M == 3:
            if r > g * 2.2: return (TEJA if sube else YESO), sat(c, .7) * (1. if sube else .9)
            if m[1] > 3 and not plano: return (YESO if (int(cen[0] // 9) + int(cen[2] // 9)) % 3 else SILLAR), sat(c, .6) * .70
            if m[0] < .12 and not cal: return METAL, sat(c, .7) + .01
            return PIEDRA, sat(c, .55) * .75
        if M == 4: return (HORMIGON if m[1] > 3 else METAL), sat(c * 1.4, .5) + .025
        if M == 5:
            if r > b * 1.6: return MADERA, sat(c, .5) * .8
            return METAL, sat(c, .6) + .012
    return PIEDRA, sat(c, .6) * .7
JUEGO = lambda cen: abs(cen[0]) < W + 14 and abs(cen[2]) < H + 14 and -6 < cen[1] < 15
def caja_de(P, w8):
    """componente de 8 esquinas -> (centro, medidas, R, caras que faltan) o None"""
    n = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); L = np.linalg.norm(n, axis=1); n = n[L > 1e-9] / L[L > 1e-9][:, None]; e = []
    for q in n:
        if all(abs(q @ k) < .02 for k in e): e.append(q)
        elif not any(abs(q @ k) > .999 for k in e): return None
    if len(e) == 2: e.append(np.cross(*e))
    if len(e) != 3: return None
    R = np.zeros((3, 3)); usado = []
    for a in range(3):
        k = max((i for i in range(3) if i not in usado), key=lambda i: abs(e[i][a])); usado.append(k); R[:, a] = e[k] * (np.sign(e[k][a]) or 1)
    if np.linalg.det(R) < 0: return None
    q = w8 @ R; lo, hi = q.min(0), q.max(0); m = hi - lo
    if m.min() < .004 or not np.all(np.minimum(abs(q - lo), abs(q - hi)) < .004): return None
    s = n @ R; sin = ' '.join('xyz'[a] + '+-'[g < 0] for a in range(3) for g in (1, -1) if not np.any(s[:, a] * -g > .99))   # indices horarios: normal invertida
    return R @ ((lo + hi) / 2), m, R, sin
for q, v, c, u, f in leer(lambda q: not any(w in q['ruta'] for w in ('Camera3D', 'Skeleton', 'Brigada', 'SuperHero')) and q['c'] and (q['nombre'].startswith('Zona') or 'arte' in q['ruta'] or q['nombre'] in ('Galeria', 'Entradas', 'GaleriaAlta', 'Arquitectura04') or q['mat'].endswith('Cartel.gdshader'))):
    if q['tipo'] == 4 or q['nombre'] == 'SueloDePasos': continue
    sh = q['mat'].split('/')[-1]
    if sh in ('Fachada.gdshader', 'Cartel.gdshader'):
        k = 0 if sh.startswith('Cartel') else 1
        for F in f:
            P = v[F][::-1]; N = np.cross(P[1] - P[0], P[2] - P[0]); l = np.linalg.norm(N)
            if l < 1e-7: continue
            N /= l; a = int(np.abs(N).argmax()); O.np = 3 * 10 ** 6 + k * 10 ** 5; s0 = O.k; O.cara(P, N, (.3, .3, .3), YESO, a * 2 + (N[a] < 0)); O.uv[-1] = u[F][::-1].copy(); ROT.append((len(O.f) - 1, k, c[F][:, 3].mean(), u[F].mean(0)))
        continue
    via = sh in ('Via01.gdshader', 'Obra02.gdshader')
    w, inv = np.unique(np.round(v, 3), axis=0, return_inverse=True); g = inv.ravel()[f]; ok = (g[:, 0] != g[:, 1]) & (g[:, 1] != g[:, 2]) & (g[:, 0] != g[:, 2]); f, g = f[ok], g[ok]
    # dos cajas que se tocan en un punto no se unen: se separa por orden de emision (24 vertices por caja) cuando se puede
    def comps(g, n): _, lab = connected_components(coo_matrix((np.ones(len(g) * 2), (np.r_[g[:, 0], g[:, 1]], np.r_[g[:, 1], g[:, 2]])), shape=(n, n)), False); return lab[g[:, 0]]
    lab = comps(g, len(w)); orden = np.argsort(lab, kind='stable'); cortes = np.flatnonzero(np.diff(lab[orden])) + 1; pend = list(np.split(orden, cortes))
    while pend:
        I = pend.pop(); P = v[f[I]]; pts = np.unique(g[I])
        if len(pts) > 8 and len(I) >= 24:   # separar por color si mezcla piezas
            kc = np.unique(np.round(c[f[I][:, 0]], 2), axis=0, return_inverse=True)[1].ravel()
            if kc.max() > 0:
                for z in range(kc.max() + 1):
                    J = I[kc == z]; l2 = comps(g[J], len(w)); pend += [J[l2 == y] for y in np.unique(l2)]
                continue
        lo, hi = P.min((0, 1)), P.max((0, 1)); cen = (lo + hi) / 2; ca = c[f[I]].mean(1); A = float(np.median(ca[:, 3])); tipo = q['tipo']; ar = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1); col = (ca * ar[:, None]).sum(0) / max(ar.sum(), 1e-9)
        if via: A = .45 if not (max(col[:3]) > .6 and max(col[:3]) > 2.5 * min(col[:3]) + .1) else 1.
        if tipo > 0 and .61 < A < .66 and M in (3,): FUEGO.append([*cen.round(2).tolist(), float((hi - lo)[1])]); cuenta['fuego'] += 1; continue
        cj = caja_de(P, w[pts]) if len(pts) == 8 and len(I) <= 12 and np.ptp(ca, axis=0).max() < .03 else None
        Nf = -np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); Nf /= np.maximum(np.linalg.norm(Nf, axis=1, keepdims=True), 1e-9)
        if cj:
            ce, m, R, sin = cj; juego = JUEGO(cen); k0 = len(O.f); k = {}
            if min(m) > .45 and juego and lo[1] < .06 and 'y-' not in sin: sin += ' y-'
            cap, t = material(tipo, A, col, np.array([0, 0, 1.]), lo, hi, cen)   # cara vertical
            cat, tt = material(tipo, A, col, np.array([0, 1., 0]), lo, hi, cen)  # cara superior
            if cap == 'AGUA' or cat == 'AGUA': cap = 'AGUA'
            else:
                b = 0. if not juego or min(m) < .07 else (.012 if min(m) < .2 else (.022 if min(m) < .5 else .035)); t = t * (1 + rnd.uniform(-.09, .09)); n0 = len(O.c)
                bb = b if b >= .024 or b == 0 else .0241
                O.caja(ce, m, cap, t, bb if min(m) > .1 else 0., R if np.abs(R - np.eye(3)).max() > 1e-4 else None, sin, filo=np.clip(t * (1.5 if cap in (METAL, CHAPA) else 1.2), 0, .7))
                if (A > .954 or (tipo == 0 and A > .8)) and cap == METAL and np.abs(R - np.eye(3)).max() < 1e-4:
                    m_ = np.asarray(m, float); fino_ = int(np.argmin(m_)); lat = [z for z in range(3) if z != fino_ and z != 1]; ej = lat[0] if lat else 2
                    if fino_ != 1:
                        for s_ in (-1, 1):
                            ce2 = np.asarray(ce, float).copy(); ce2[ej] += s_ * (m_[ej] / 2 - .10); mm = m_.copy(); mm[ej] = .07; mm[1] *= .94; mm[fino_] += .05; O.caja(ce2, mm, EMITE, np.clip(col[:3], .03, 1), 0., None, '')
                if cat != cap:
                    for z in range(n0, len(O.c)):
                        if O.n[z][:, 1].min() > .7: O.c[z] = O.c[z].copy(); O.c[z][:, 3] = cat / 15.; O.c[z][:, :3] = tt; O.uv[z] = O.uv[z] * TESELA[cap] / TESELA[cat]
                if not juego:
                    for z in range(n0, len(O.c)): O.uv[z] = O.uv[z] * .5
                cuenta['caja' if b else 'caja lejos'] += 1; continue
        O.np = 10 ** 6 + len(cuenta) * 0 + (O.np + 1 if O.np >= 10 ** 6 and O.np < 3 * 10 ** 6 else 10 ** 6) - 10 ** 6; cuenta['otra'] += 1; co = rnd.random(2); var = 1 + rnd.uniform(-.09, .09)
        clave = np.c_[np.round(Nf, 1), np.round(ca[:, 3], 1)]; _, gr = np.unique(clave, axis=0, return_inverse=True); gr = gr.ravel(); cm = np.stack([np.bincount(gr, ca[:, k] * ar) for k in range(4)], 1) / np.maximum(np.bincount(gr, ar), 1e-9)[:, None]; ca = cm[gr]   # un solo color por cara: sin costura en la diagonal
        for j in range(len(I)):
            N = Nf[j]; T = P[j][::-1]; cap, t = material(tipo, A if not via else A, ca[j] if not via else col, N, lo, hi, cen); a = int(np.abs(N).argmax())
            if cap == 'AGUA':
                if N[1] < .5: continue
                O.np, viejo = 5 * 10 ** 6, O.np; O.cara(T, N, (.05, .09, .10), CUBIERTA, 2); O.np = viejo; continue
            O.cara(T, N, np.clip(t * var, .01, 1) if cap != EMITE else t, cap, a * 2 + (N[a] < 0), co)
            if not JUEGO(cen) and cap != EMITE: O.uv[-1] = O.uv[-1] * .5
# suelo: los cinco rectangulos del piso (dejan abiertas las bajadas a la galeria), en cuadros con su propio recorte de luz
B = getattr(K, C['suelo']); tono = {1: '77746c', 2: '5f6468', 3: '8d8576', 4: '4a4d55', 5: '7a6a4c'}[M]; paso = 2.5 if M == 5 else 10.
def pasto(x, z):  # bosque: 0 sendero de tierra, 1 pasto. Los senderos siguen a los del mapa anterior
    d = min(abs(z + 32), abs(z), abs(z - 49), abs(abs(x) - 38.5)); r = math.sin(x * .31 + z * .17) * .8 + math.sin(x * .13 - z * .29 + 2) * .9; return float(np.clip((d + r - 1.6) / 3.2, 0, 1))
for q, v, c, u, f in lee(lambda q: q['nombre'] == 'SueloDePasos'):
    for r in range(0, len(f), 2):
        P = v[f[r:r + 2]]; (x0, _, z0), (x1, _, z1) = P.min((0, 1)), P.max((0, 1)); X = np.linspace(x0, x1, max(1, round((x1 - x0) / paso)) + 1); Z = np.linspace(z0, z1, max(1, round((z1 - z0) / paso)) + 1)
        for a in range(len(X) - 1):
            for b in range(len(Z) - 1):
                O.np = 2 * 10 ** 5 + r * 10 ** 4 + int(X[a] // 10 + 20) * 100 + int(Z[b] // 10 + 20); T = [(X[a], 0, Z[b]), (X[a], 0, Z[b + 1]), (X[a + 1], 0, Z[b + 1]), (X[a + 1], 0, Z[b])]; O.cara(T, (0, 1, 0), lin(tono), B, 2)
                if M == 5: O.uv[-1] = np.array([(pasto(t[0], t[2]), 0) for t in T], np.float32)
f = np.array(O.f); c = np.concatenate(O.c); emi = np.zeros((len(f), 3), np.float32); cap = np.round(c[f[:, 0], 3] * 15).astype(int); e = cap == 15; emi[e] = c[f[e, 0], :3]
if ROT:  # carteles: color medio del atlas para rebotar luz; de noche tambien emiten
    from PIL import Image
    at = [np.asarray(Image.open(os.environ['ATLAS'] + '/' + n + '.png').convert('RGB').resize((64, 64), 3), np.float32) / 255 for n in ('atlas', 'placas')]; fuera = c.copy(); em_r = np.zeros(len(f), bool)
    for i, k, a, (uu, vv) in ROT:
        t = at[k][int(np.clip(vv, 0, .999) * 64), int(np.clip(uu, 0, .999) * 64)] ** 2.2; c[f[i], :3] = t.clip(.02, .6); c[f[i], 3] = YESO / 15.
        if M == 4: emi[i] = t * .30
        elif M == 2: emi[i] = t * .12
v_ = np.concatenate(O.v); pieza_ = np.array(O.pieza); fuera = K.repetidas(v_, f, pieza_) & ~((pieza_ >= 3 * 10 ** 6) | (cap == 15)); q_ = ~fuera; print('repetidas', int(fuera.sum())); O.bis = np.array(O.bis)[q_]; O.eje = np.array(O.eje)[q_]; O.pieza = pieza_[q_]; f = f[q_]; emi = emi[q_]; cap = cap[q_]
np.savez(D + 'ocaso/obra.npz', v=np.concatenate(O.v), v2=np.concatenate(O.v2), bis=np.array(O.bis), n=np.concatenate(O.n), uv=np.concatenate(O.uv), c=c, f=f, eje=np.array(O.eje), pieza=np.array(O.pieza), emi=emi)
json.dump(dict(fuego=FUEGO), open(D + 'sitios.json', 'w')); print(C['nombre'], dict(cuenta), 'triangulos', len(f), 'biselados', int(np.sum(O.bis)), 'por capa', dict(Counter(cap.tolist())))
