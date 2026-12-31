"""Valparaiso: conserva el dibujo y los colores de cada casa; quita la luz pintada en los vertices y prepara la carta de luz.
uso: MAPAS= VOLCADO= valpo.py viste | OCASO=<trabajo>/m6 valpo.py malla"""
import json, os, sys, numpy as np
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
from config import MAPAS, carpeta
D = carpeta(6) + '/'
# lo que el artista pinto como sol y sombra en cada direccion: x+ x- y+ y- z+ z-
CARA = np.array([[.80, .73, .68], [.50, .57, .75], [1.05, 1.0, .95], [.48, .55, .75], [.84, .81, .84], [.51, .57, .66]])
def viste():
    V = os.environ['VOLCADO'] + '/6/'; L = json.load(open(V + 'mapa.json')); B = open(V + 'mapa.bin', 'rb').read(); R = {k: [] for k in ('v', 'n', 'uv', 'c', 'w', 'eje', 'pieza', 'nodo')}; nombres = []; pz = 0
    for q in L:
        if not ('Bahia' in q['mat'] or q['nombre'] in ('Ropa', 'Palmeras')) or not q.get('w'): continue
        o = int(q['pos']); n = q['v']; g = lambda k, t=np.float32: np.frombuffer(B, t, n * k, o).reshape(-1, k)
        v = g(3); o += 12 * n; c = g(4); o += 16 * n; u = g(2); o += 8 * n; i = np.frombuffer(B, np.int32, q['i'], o) if q['i'] else np.arange(n); o += 4 * q['i']; w = g(2); f = i.reshape(-1, 3)[:, ::-1]
        P = v[f]; N = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); l = np.linalg.norm(N, axis=1); ok = l > 1e-7; f, P, N = f[ok], P[ok], N[ok] / l[ok][:, None]; T = len(f)
        a = np.abs(N).argmax(1); e = a * 2 + (N[np.arange(T), a] < 0); C = c[f].astype(np.float32).copy(); t = np.round(w[f[:, 0], 0]).astype(int); base = t % 20
        if q['nombre'] not in ('Porteno', 'Lanchas', 'Ropa', 'Palmeras'):
            m = np.isin(base, (0, 3, 5)); C[m, :, :3] = np.clip(C[m, :, :3] / CARA[e[m]][:, None], 0, 1)
        g_ = C[..., :3].mean(2, keepdims=True); C[..., :3] = np.clip((g_ + (C[..., :3] - g_) * .86) * .80, .015, .72); C[..., 3] = 0
        # una pieza de luz por cada parche plano conectado: ventana y muro no comparten recorte
        W_, inv = np.unique(np.c_[np.round(P.reshape(-1, 3), 3), np.repeat(np.round(N, 1), 3, 0)], axis=0, return_inverse=True); h = inv.ravel().reshape(-1, 3); m2 = coo_matrix((np.ones(T * 2), (np.r_[h[:, 0], h[:, 1]], np.r_[h[:, 1], h[:, 2]])), shape=(len(W_),) * 2); lab = connected_components(m2, False)[1][h[:, 0]]
        nombres.append(q['nombre']); R['v'].append(P.reshape(-1, 3)); R['n'].append(np.repeat(N, 3, 0)); R['uv'].append(u[f].reshape(-1, 2)); R['c'].append(C.reshape(-1, 4)); R['w'].append(w[f].reshape(-1, 2)); R['eje'].append(e); R['pieza'].append(10 ** 6 + pz + lab); pz += lab.max() + 1; R['nodo'].append(np.full(T, len(nombres) - 1))
    A = {k: np.concatenate(x) for k, x in R.items()}; T = len(A['eje']); f = np.arange(T * 3).reshape(-1, 3); t = np.round(A['w'][f[:, 0], 0]).astype(int) % 20; c = A['c'].copy()
    c[np.repeat(t == 2, 3)] = (.03, .07, .08, 0); c[np.repeat(np.isin(t, (1, 8)), 3), :3] *= .45; c[np.repeat(t == 7, 3)] = (.10, .11, .12, 0)
    np.savez(D + 'ocaso/obra.npz', v=A['v'], v2=A['v'], bis=np.zeros(T, bool), n=A['n'], uv=A['uv'], c=c, f=f, eje=A['eje'], pieza=A['pieza'], emi=np.zeros((T, 3), np.float32), pinta=A['c'], w=A['w'], nodo=A['nodo'], nombres=np.array(nombres)); print('triangulos', T, nombres)
def malla():
    O = D + 'ocaso/bruto/'; Q = np.load(D + 'ocaso/obra2.npz'); T = np.load(D + 'ocaso/luz_todo.npy').astype(np.float32); f = Q['f']; uv2 = Q['uv2'].copy(); H = len(T); m = uv2[f].mean(1); i = np.clip((m * H).astype(int), 0, H - 1); cen = Q['v'][f].mean(1)
    neg = (T[i[:, 1], i[:, 0]].max(1) < .02) & ((cen[:, 1] > 9) | (abs(cen[:, 0]) > 60)); uv2[f[neg]] = .4 / 1024; print('sin luz', neg.sum()); col = np.c_[np.sqrt(Q['pinta'][:, :3]), np.ones(len(uv2))]
    L = []; B = open(O + 'malla.bin', 'wb')
    for k, nom in enumerate(Q['nombres']):
        F = f[Q['nodo'] == k].ravel(); A = np.c_[Q['v'], Q['n'], Q['uv'], Q['w'], col, uv2][F].astype(np.float32); r = A.round(4) + 0.
        _, i0, inv = np.unique(np.ascontiguousarray(r).view(np.dtype((np.void, r.dtype.itemsize * r.shape[1]))).ravel(), return_index=True, return_inverse=True); A = A[i0]; idx = inv.ravel().reshape(-1, 3)[:, ::-1].ravel().astype(np.int32)
        L.append(dict(z=str(nom), v=len(A), i=len(idx), pos=B.tell(), carta=1)); [B.write(A[:, a:b].tobytes()) for a, b in ((0, 3), (3, 6), (6, 8), (8, 10), (10, 14))]; B.write(idx.tobytes()); B.write(A[:, 14:16].tobytes())
    json.dump(L, open(O + 'malla.json', 'w')); print(len(L), 'mallas')
{'viste': viste, 'malla': malla}[sys.argv[1]]()
