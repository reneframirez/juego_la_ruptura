"""Luz de las casas abiertas, calculada texel por texel con sus lamparas. Va despues de luz.py todo. uso: interior.py <id>"""
import json, os, sys, numpy as np
D = os.environ['MAPAS'] + '/m%s/' % sys.argv[1]; o = D + 'ocaso/luz_todo0.npy'; n = D + 'ocaso/luz_todo.npy'
if not os.path.exists(o) or os.path.getmtime(n) > os.path.getmtime(D + 'ocaso/marca') if os.path.exists(D + 'ocaso/marca') else True: os.replace(n, o)
T = np.load(o).astype(np.float32); I = json.load(open(D + 'interior.json')); m = json.load(open(D + 'conf.json'))['mapa']; Q = np.load(D + 'ocaso/obra2.npz'); v, f, u, N_ = Q['v'].astype(float), Q['f'], Q['uv2'].astype(float) * len(T), Q['n']; c = v[f].mean(1); lam = np.array(I['luces']); tot = 0; em = Q['c'][f[:, 0], 3] > .95
cal, amb, fu = {0: ((1., .80, .54), (.20, .17, .14), 2.2), 2: ((.80, .96, 1.), (.12, .15, .17), 1.9), 4: ((1., .78, .72), (.13, .11, .18), 1.7), 5: ((1., .78, .48), (.20, .17, .12), 2.2)}.get(m, ((1., .86, .66), (.26, .25, .23), 2.4)); cal, amb = np.array(cal), np.array(amb); TE = 3.6
for x0, x1, z0, z1, h in I['abiertas']:
    a, b = np.array((x0 + .5, 0, z0 + .5)), np.array((x1 - .5, TE, z1 - .5)); L = lam[(lam[:, 0] > x0) & (lam[:, 0] < x1) & (lam[:, 2] > z0) & (lam[:, 2] < z1)]
    for t in np.flatnonzero(((c > a - .06) & (c < b + .02)).all(1) & ~em):
        U = u[f[t]]; M = np.c_[U, np.ones(3)]
        if abs(np.linalg.det(M)) < 1e-3: continue
        A = np.linalg.solve(M, v[f[t]]); N = N_[f[t, 0]]; lo = np.floor(U.min(0) - 1).astype(int).clip(0); hi = np.ceil(U.max(0) + 1).astype(int).clip(0, len(T)); X, Y = np.meshgrid(np.arange(lo[0], hi[0]) + .5, np.arange(lo[1], hi[1]) + .5); p = np.stack([X, Y, np.ones_like(X)], -1) @ A; e = 0.
        for q in L: d = q - np.array((0, .25, 0)) - p; k = (d ** 2).sum(-1) + .35; g = d / np.sqrt(k)[..., None]; e = e + fu * (g @ N).clip(0) * (g[..., 1].clip(0) * .88 + .12) / k
        ao = 1.
        for i in range(3):
            for r in (p[..., i] - a[i], b[i] - p[..., i]):
                if abs(N[i]) < .5: ao = ao * (1 - .42 * np.exp(-r.clip(0) / .45))
        z = T[lo[1]:hi[1], lo[0]:hi[0]]; z[:] = np.maximum(z, 0) * .8 + (e[..., None] * cal + amb) * ao[..., None]; tot += 1
np.save(n, T.astype(np.float16)); open(D + 'ocaso/marca', 'w').close(); print('interiores', sys.argv[1], tot)
