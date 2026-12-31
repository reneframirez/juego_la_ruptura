"""Quita los pinos agregados que encierran suelo sin salida (misma cuadricula que Mundo.navegar). uso: bolsillos.py; corre despues de vestir.py 15"""
import json, math, os, numpy as np
from collections import deque
J = os.path.dirname(os.path.abspath(__file__)) + '/../../juego/frentes/grande5.json'; z = json.load(open(J)); W, H = z['w'], z['h']
def malla(G):
    s = np.zeros((2 * W + 1, 2 * H + 1), bool); s[[0, -1]] = True; s[:, [0, -1]] = True
    for g in G:
        if g[7] in (1, 3): continue
        a, b, c, d = math.ceil(g[0] - g[3] / 2 - .54), math.floor(g[0] + g[3] / 2 + .54), math.ceil(g[2] - g[5] / 2 - .54), math.floor(g[2] + g[5] / 2 + .54); s[max(0, a + W):b + W + 1, max(0, c + H):d + H + 1] = True
    return s
def bolsas(s):
    v = s.copy(); q = deque([(W - z['spawn'], H)]); v[q[0]] = True
    while q:
        x, y = q.popleft()
        for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if not v[a, b]: v[a, b] = True; q.append((a, b))
    return np.argwhere(~v) - (W, H)
fuera = 0
for _ in range(40):
    B = bolsas(malla(z['grid']))
    if not len(B): break
    N = [i for i, g in enumerate(z['grid']) if len(g) == 10]; d = [min((B[:, 0] - z['grid'][i][0]) ** 2 + (B[:, 1] - z['grid'][i][2]) ** 2) for i in N]
    if not N or min(d) > 9: print('quedan', len(B), 'del mapa corto', B[:3].tolist()); break
    g = z['grid'][N[int(np.argmin(d))]]; p = (abs(g[0]), g[2]); es = lambda x, y: abs(abs(x) - p[0]) < .02 and abs(y - p[1]) < .02
    z['grid'] = [q for q in z['grid'] if not (len(q) == 10 and es(q[0], q[2]))]; z['trees'] = [t for t in z['trees'] if not (len(t) == 5 and es(t[0], t[1]))]; fuera += 2
json.dump(z, open(J, 'w'), separators=(',', ':'), ensure_ascii=False); f = os.environ['MAPAS'] + '/m15/conf.json'; C = json.load(open(f)); C['arboles'] = [t[:4] for t in z['trees']]; json.dump(C, open(f, 'w'), indent=1); print('pinos fuera', fuera, 'bolsas', len(B))
