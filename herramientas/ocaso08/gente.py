# Viste a los personajes: pliegues en la ropa, sombra de contacto por vertice, clase de material y coordenadas de tela.
# uso: $PY gente.py <carpeta>      (entre "gente.gd saca" y "gente.gd arma")
import bpy, sys, os, numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D = sys.argv[1] + '/'
ROPA = ["Arca", "Orco", "Bosque", "Vidente", "Rescate"]
def lee(n):
    b = open(D + n + '.bin', 'rb').read(); v, i, k = np.frombuffer(b, '<u4', 3); o = 12; r = {}
    for c, w, t in (('v', 3, '<f4'), ('n', 3, '<f4'), ('uv', 2, '<f4'), ('c', 4, '<f4'), ('b', k, '<i4'), ('w', k, '<f4')):
        r[c] = np.frombuffer(b, t, v * w, o).reshape(-1, w).copy(); o += v * w * 4
    r['i'] = np.frombuffer(b, '<i4', i, o).reshape(-1, 3).copy(); return r
def lin(h): x = np.array([int(h[j:j+2], 16) for j in (0, 2, 4)]) / 255; return x
rng = np.random.default_rng(4); G = rng.random((48, 48, 48))
def ruido(p):
    p = np.asarray(p) % 47; i = np.minimum(p.astype(int), 46); f = p - i; f = f * f * (3 - 2 * f); r = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                r = r + G[i[:, 0]+a, i[:, 1]+b, i[:, 2]+c] * np.where(a, f[:, 0], 1-f[:, 0]) * np.where(b, f[:, 1], 1-f[:, 1]) * np.where(c, f[:, 2], 1-f[:, 2])
    return r
def normales(v, f):
    k = np.unique(np.round(v, 5), axis=0, return_inverse=True)[1].ravel(); N = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); s = np.zeros((k.max() + 1, 3))
    for j in range(3): np.add.at(s, k[f[:, j]], N)
    s = s[k]; return s / np.maximum(np.linalg.norm(s, axis=1, keepdims=True), 1e-9)
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def arbol(*L):
    V, F, o = [], [], 0
    for v, f in L: V.append(v); F.append(f + o); o += len(v)
    return BVHTree.FromPolygons([Vector(x) for x in np.concatenate(V)], np.concatenate(F).tolist())
def rayos(n=48):
    i = np.arange(n) + .5; z = np.sqrt(1 - i / n); a = i * 2.39996; r = np.sqrt(1 - z * z); return np.stack([r * np.cos(a), r * np.sin(a), z], 1)
R = rayos()
def sombra(v, n, T, L=.35):
    o = np.zeros(len(v)); h = np.where(abs(n[:, 1:2]) < .9, [[0, 1., 0]], [[1., 0, 0]]); t = np.cross(h, n); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9); b = np.cross(n, t)
    for j in range(len(v)):
        p = Vector(v[j] + n[j] * .004); s = 0.
        for d in R @ np.stack([t[j], b[j], n[j]]):
            q = T.ray_cast(p, Vector(d), L)[3]; s += 1. if q is None else min(1., q / L) ** .7
        o[j] = s / len(R)
    return o
def parte(m, extra=()):
    """una proyeccion plana por triangulo: duplica vertices donde cambia el eje"""
    f = m['i']; N = abs(np.cross(m['v'][f[:, 1]] - m['v'][f[:, 0]], m['v'][f[:, 2]] - m['v'][f[:, 0]])); e = N.argmax(1); k = f * 3 + e[:, None]; u, inv = np.unique(k, return_inverse=True); vi, ej = u // 3, u % 3
    for c in ('v', 'n', 'uv', 'c', 'b', 'w') + tuple(extra): m[c] = m[c][vi]
    m['i'] = inv.reshape(-1, 3); v = m['v']; return np.where((ej == 0)[:, None], v[:, [2, 1]], np.where((ej == 1)[:, None], v[:, [0, 2]], v[:, [0, 1]]))
def guarda(n, m):
    with open(D + n + '2.bin', 'wb') as h:
        np.array([len(m['v']), m['i'].size, m['b'].shape[1]], '<u4').tofile(h)
        for c, t in (('v', '<f4'), ('n', '<f4'), ('uv', '<f4'), ('uv2', '<f4'), ('c', '<f4'), ('b', '<i4'), ('w', '<f4'), ('i', '<i4')): m[c].astype(t).tofile(h)
C = lee('SuperHero_Male'); A = {n: lee(n) for n in ROPA}
v, n = C['v'].copy(), C['n']; x, y = abs(v[:, 0]), v[:, 1]
print('cuerpo', v.min(0).round(2), v.max(0).round(2))
# 1. ropa holgada con pliegues, salvo cara y manos y donde una placa ya tapa el cuerpo
cab = sm(1.47, 1.53, y) * (1 - sm(.13, .19, x)); mano = sm(.66, .69, x); pie = 1 - sm(.06, .13, y); libre = (1 - cab) * (1 - mano) * (1 - pie)
T = arbol(*[(A[q]['v'], A[q]['i']) for q in ('Arca', 'Orco', 'Bosque')])
hol = np.ones(len(v))
for j in range(len(v)):
    d = T.ray_cast(Vector(v[j]), Vector(n[j]), .06)[3]
    if d is not None: hol[j] = np.clip((d - .006) / .05, 0, 1)
pierna = y < .95; a1 = np.where(pierna, y, x)                    # eje del miembro
arr = ruido(np.stack([a1 * 26 + ruido(v * 9) * 3.2, ruido(v * 5 + 7) * 5 + np.arctan2(v[:, 2], np.where(pierna, x - .1, y - 1.4)) * .7, np.full(len(v), 3.)], 1)) - .5
junta = np.exp(-((y - .50) / .09) ** 2) * pierna + np.exp(-((x - .45) / .07) ** 2) * ~pierna + np.exp(-((y - .17) / .08) ** 2) * pierna + np.exp(-((y - .95) / .1) ** 2) * .7
mueve = libre * hol * (np.where(pierna, .013, .008) + arr * (.012 + .016 * np.clip(junta, 0, 1)))
C['v'] = v + n * mueve[:, None]; C['n'] = np.where((libre > .02)[:, None], normales(C['v'], C['i']), n)
# 2. sombra de contacto del cuerpo (con el equipo de Arca puesto, el mas usado) y mancha de camuflaje
T = arbol((C['v'], C['i']), (A['Arca']['v'], A['Arca']['i'])); ao = sombra(C['v'], C['n'], T)
cam = ruido(v * [13, 9, 13] + 2) * .65 + ruido(v * [31, 22, 31]) * .35; C['c'] = np.stack([cam, mano, cab, ao], 1)
C['uv2'] = parte(C); guarda('SuperHero_Male', C); print('cuerpo ao', ao.mean().round(2))
# 3. equipo: clase de material (capa de pulido.res), color sobrio y zona con color de equipo
TABLA = {'171b21': (4, '57594f'), '485365': (1, '4b5155'), 'a0b5ba': (1, '7c8078'), '422b22': (3, '56402f'), '193043': (4, '4c5355'), 'bb7828': (0, '8a6a3c')}
for q in ROPA:
    m = A[q]; c = m['c'][:, :3]; v = m['v']; x, y = abs(v[:, 0]), v[:, 1]; hx = np.array(['%02x%02x%02x' % tuple(t) for t in np.round(c * 255).astype(int)]); cap = np.zeros(len(v)); col = c.copy(); eq = np.zeros(len(v))
    for h in np.unique(hx):
        k = hx == h; z = lin(h)
        if h == '00ffff': cap[k] = 15; continue
        if h in TABLA: cap[k] = TABLA[h][0]; col[k] = lin(TABLA[h][1]); continue
        g = z.mean(); cap[k] = 3 if z[0] > z[2] * 1.5 and g < .45 else (0 if g > .52 else 4); col[k] = (g + (z - g) * .62) * (.62 if g > .5 else .85)
    bota = (hx == '171b21') & ((y < .13) | (x > .66)); cap[bota] = 3; col[bota] = lin('37312b')
    tela = (cap == 4) & ~bota; mc = ruido(v * [13, 9, 13] + 2) * .65 + ruido(v * [31, 22, 31]) * .35; col[tela] *= (.80 + .30 * sm(.42, .52, mc[tela]))[:, None]
    cl = (hx == 'a0b5ba') | (hx == '485365')
    eq[cl & (y > 1.33) & (x > .16)] = 1                            # hombreras
    eq[(hx == 'a0b5ba') & (y > 1.6)] = 1                           # casco
    T = arbol((C['v'], C['i']), (v, m['i'])); a = sombra(v, m['n'], T); m['cap'] = cap[:, None]; m['eq'] = eq[:, None]; m['c'] = np.concatenate([col, a[:, None]], 1)
    m['uv'] = parte(m, ('cap', 'eq')); m['uv2'] = np.concatenate([m['cap'], m['eq']], 1); guarda(q, m); print(q, len(m['v']), 'ao', a.mean().round(2))
