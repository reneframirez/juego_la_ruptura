import os
"""obra2.npz + luces -> bruto para Godot (mallas por zonas, carta de luz, texturas por capas)"""
import sys, json, numpy as np
from PIL import Image
S = os.environ['OCASO'] + '/'; OUT = S + 'ocaso/bruto/'; os.makedirs(OUT, exist_ok=True); que = sys.argv[1:]
if 'malla' in que:
    D = np.load(S + 'ocaso/obra2.npz'); v, f, n, uv, uv2, c, pz = (D[k] for k in ('v', 'f', 'n', 'uv', 'uv2', 'c', 'pieza')); P = v[f]; cen = P.mean(1)
    q = (cen[:, 1] > 13) & (abs(cen[:, 0]) < 4) & (abs(cen[:, 2] + 39) < 2) & (np.round(c[f[:, 0], 3] * 15) == 15); f, pz, P, cen = f[~q], pz[~q], P[~q], cen[~q]  # aro viejo medio hundido en el fronton
    capa = np.round(c[f[:, 0], 3] * 15).astype(int)
    T = np.load(S + 'ocaso/luz_todo.npy', mmap_mode='r'); H = len(T); q2 = np.concatenate([uv2[f].mean(1), uv2[f].mean(1) * .5 + uv2[f[:, 0]] * .5]); i = np.clip((q2 * H).astype(int), 0, H - 1)
    negra = np.asarray(T[i[:, 1], i[:, 0]]).astype(np.float32).max(1).reshape(2, -1).max(0) < .012; negra &= (cen[:, 1] > 6) | (abs(cen[:, 0]) > 94) | (abs(cen[:, 2]) > 48); uv2 = uv2.copy(); uv2[f[negra]] = .4 / 1024; print('caras sin luz corregidas', negra.sum())
    u, g = np.unique(pz, return_inverse=True); lo = np.full((len(u), 3), 1e9); hi = -lo; np.minimum.at(lo, g, P.min(1)); np.maximum.at(hi, g, P.max(1)); m = np.sort(hi - lo, axis=1); fino = (m[:, 1] < .3)[g] & (capa != 15) & (pz < 10 ** 6); pc = ((lo + hi) / 2)[g]
    v2, bis = D['v2'], D['bis'][~q]; juego = (np.abs(pc[:, 0]) < 95) & (np.abs(pc[:, 2]) < 48) & (pc[:, 1] > -7) & (pz < 2 * 10 ** 6); reja = pz >= 2 * 10 ** 6
    celda = np.floor((pc[:, 0] + 96) / 24).astype(int) * 10 + np.floor((pc[:, 2] + 48) / 24).astype(int); lejos = 1000 + np.floor((np.arctan2(cen[:, 0], -cen[:, 2]) / 6.2832 + .5) * 7.99).astype(int)
    grupos = [(100 + celda, juego & ~fino, v), (300 + celda, juego & fino, v), (500 + celda, juego & ~fino & ~bis, v2), (lejos, ~juego & ~reja & ~bis, v2), (9000 + (pz >= 2 * 10 ** 6 + 10 ** 5), reja, v)]  # cerca, detalle fino, version simple para lejos, fondo, rejas
    L = []; B = open(OUT + 'malla.bin', 'wb'); col = np.c_[np.sqrt(np.clip(c[:, :3], 0, 1)), c[:, 3]]
    for clave, cual, V in grupos:
      for z in np.unique(clave[cual]):
        F = f[cual & (clave == z)].ravel(); A = np.c_[V, n, uv, uv2, col][F].astype(np.float32); r = A.copy(); r[:, :3] = r[:, :3].round(3); r[:, 3:6] = r[:, 3:6].round(2); r[:, 6:8] = r[:, 6:8].round(4); r[:, 8:10] = (r[:, 8:10] * 4096 * 4).round() / 16384; r[:, 10:] = r[:, 10:].round(3)
        _, i0, inv = np.unique(np.ascontiguousarray(r).view(np.dtype((np.void, r.dtype.itemsize * r.shape[1]))).ravel(), return_index=True, return_inverse=True)
        orden = np.empty(len(i0), int); q = np.argsort(i0); orden[q] = np.arange(len(q)); A = A[i0[q]]; idx = orden[inv.ravel()].reshape(-1, 3)[:, ::-1].ravel().astype(np.int32)  # Godot: horario
        L.append(dict(z=int(z), v=len(A), i=len(idx), pos=B.tell())); [B.write(A[:, a:b].astype(np.float32).tobytes()) for a, b in ((0, 3), (3, 6), (6, 8), (8, 10), (10, 14))]; B.write(idx.tobytes())
    json.dump(L, open(OUT + 'malla.json', 'w')); print(len(L), 'mallas', {k: sum(q['i'] for q in L if a <= q['z'] < b) // 3 for k, a, b in (('cerca', 100, 300), ('fino', 300, 500), ('simple', 500, 1000), ('fondo', 1000, 9000))})
if 'luz' in que:
    sol = np.load(S + 'ocaso/luz_sol.npy').astype(np.float32).mean(2); todo = np.load(S + 'ocaso/luz_todo.npy').astype(np.float32); ind = np.clip(todo - sol[..., None] * np.array([1, .69, .45]) * 2.1, 0, 8)
    from scipy.ndimage import median_filter
    ind = np.stack([median_filter(ind[..., i], 3) for i in range(3)], 2); e = len(sol) // 1024; ind[:e, :e] = (.42, .34, .44); sol[:e, :e] = .15
    a = np.dstack([np.sqrt(np.clip(ind / 4, 0, 1)), np.sqrt(np.clip(sol, 0, 1))]); (np.clip(a * 255 + .5, 0, 255).astype(np.uint8)).tofile(OUT + 'luz.rgba'); print('luz', ind.mean((0, 1)), sol.mean())
if 'tex' in que:
    T = S + 'tex/'; capas = [('castle_wall_slates', .5), ('rock_face_03', .35), ('rock_tile_floor_02', .28), ('blue_metal_plate', .3), ('concrete_wall_008', .5), ('clay_roof_tiles_02', .5), ('weathered_brown_planks', .6), ('rock_wall_08', .4), ('metal_plate', .3)]
    A = open(OUT + 'color.rgb', 'wb'); N = open(OUT + 'relieve.rgba', 'wb'); lin = lambda x: (np.asarray(x, np.float32) / 255) ** 2.2
    for nom, sat in capas:
        d = lin(Image.open(T + nom + '_d.jpg').convert('RGB').resize((1024, 1024))); g = d.mean(2, keepdims=True); d = g + (d - g) * sat; d /= d.mean((0, 1)); lum = d.mean(2); print(nom, 'pct99', np.percentile(d, 99).round(2)); d = np.clip(d / 3, 0, 1) ** (1 / 2.2); A.write((d * 255 + .5).astype(np.uint8).tobytes())
        n = np.asarray(Image.open(T + nom + '_n.jpg').convert('RGB').resize((1024, 1024))); a = np.asarray(Image.open(T + nom + '_a.jpg').convert('RGB').resize((1024, 1024))); h = np.asarray(Image.open(T + nom + '_h.jpg').convert('L').resize((1024, 1024)), np.float32); h = (h - np.percentile(h, 1)) / max(1, np.percentile(h, 99) - np.percentile(h, 1)); N.write(np.dstack([n[..., :2], a[..., 1], (np.clip(h, 0, 1) * 255).astype(np.uint8)]).tobytes())
if 'manchas' in que:
    r = np.random.default_rng(5); F = np.fft.fftfreq(256) * 256; k = np.hypot(*np.meshgrid(F, F)); k[0, 0] = 1e9; o = []
    for pot, lim in ((1.35, 90), (1.9, 60)):
        a = np.fft.ifft2(np.fft.fft2(r.normal(size=(256, 256))) * k ** -pot * (k < lim)).real; a = (a - a.mean()) / a.std(); o.append(np.clip(.5 + a * .19, 0, 1))
    Image.fromarray((np.dstack([*o, o[0]]) * 255).astype(np.uint8)).save(S + 'ocaso/manchas.png')
for cual in ('fusil', 'armas'):
    if cual not in que: continue
    D = np.load(S + 'ocaso/%s2.npz' % cual); L = []; B = open(OUT + cual + '.bin', 'wb')
    for k, (a, b) in zip(D['nombres'], D['cortes']):
        F = D['f'][a:b].ravel(); c = D['c']; r = np.c_[D['v'], D['n'], D['uv'], D['uv2'], np.sqrt(np.clip(c[:, :3], 0, 1)), c[:, 3]][F].astype(np.float32); q = np.round(r, 4) + 0.
        if k == 'panel': r[:, 6] = (r[:, 2] + .026) / .092; r[:, 7] = (r[:, 1] - .004) / .044; q = r
        _, i0, inv = np.unique(np.ascontiguousarray(q).view(np.dtype((np.void, q.dtype.itemsize * q.shape[1]))).ravel(), return_index=True, return_inverse=True); A = r[i0]; idx = inv.ravel().reshape(-1, 3)[:, ::-1].ravel().astype(np.int32)
        L.append(dict(z=str(k), v=len(A), i=len(idx), pos=B.tell())); [B.write(A[:, x:y].tobytes()) for x, y in ((0, 3), (3, 6), (6, 8), (8, 10), (10, 14))]; B.write(idx.tobytes())
    json.dump(L, open(OUT + cual + '.json', 'w')); print(cual, sum(q['v'] for q in L), 'vert')
if 'fusil' in que or 'pulido' in que:
    T = S + 'tex/'; h = lambda n: np.asarray(Image.open(T + n).convert('RGB').resize((512, 512)))
    N = open(OUT + 'pulido.rgba', 'wb'); r = np.random.default_rng(2)
    from scipy.ndimage import gaussian_filter
    def granulo(s, k): x = gaussian_filter(r.normal(size=(512, 512)), s, mode='wrap'); x /= x.std(); gx, gy = np.roll(x, -1, 1) - np.roll(x, 1, 1), np.roll(x, -1, 0) - np.roll(x, 1, 0); return np.dstack([np.clip(128 - gx * k, 0, 255), np.clip(128 + gy * k, 0, 255)]), x
    m = h('blue_metal_plate_n.jpg'); ma = h('blue_metal_plate_a.jpg'); ra = gaussian_filter(r.normal(size=(512, 512)), (.4, 14), mode='wrap'); ra = np.clip(ra / ra.std() * .5 + .5, 0, 1)
    N.write(np.dstack([m[..., 0], m[..., 1], np.clip(ma[..., 1] * .55 + ra * 40, 0, 255), 120 + ra * 80]).astype(np.uint8).tobytes())
    for s_, k_, ro in ((.9, 26, 165), (1.4, 22, 205)): g, x = granulo(s_, k_); N.write(np.dstack([g, np.full((512, 512), ro) + x * 6, 150 + x * 14]).clip(0, 255).astype(np.uint8).tobytes())
    cu = h('brown_leather_n.jpg'); ca = h('brown_leather_a.jpg'); N.write(np.dstack([cu[..., 0], cu[..., 1], ca[..., 1], np.full((512, 512), 150)]).astype(np.uint8).tobytes())
    yy, xx = np.mgrid[:512, :512]; t = np.sin(xx / 512 * 2 * np.pi * 64); u = np.sin(yy / 512 * 2 * np.pi * 64); w = np.where(((xx // 4 + yy // 4) % 2) == 0, t, u); g, x = granulo(9, 160); N.write(np.dstack([np.clip(128 + t * 34 + (g[..., 0] - 128) * .6, 0, 255), np.clip(128 + u * 34 + (g[..., 1] - 128) * .6, 0, 255), np.full((512, 512), 225), 140 + w * 30 + x * 12]).clip(0, 255).astype(np.uint8).tobytes())
    wd = h('american_walnut_veneer_d.jpg').astype(np.float32); wn = h('american_walnut_veneer_n.jpg'); wa = h('american_walnut_veneer_a.jpg'); wl = wd.mean(2); wl = (wl / wl.mean()) ** 1.8; N.write(np.dstack([wn[..., 0], wn[..., 1], np.clip(wa[..., 1] * .75, 60, 255), np.clip((wl - .62 + .0) / .75 * 255 * 1.0 + 0, 0, 255)]).astype(np.uint8).tobytes())   # 5 nogal
