import os
"""obra2.npz + luces -> bruto para Godot. uso: OCASO=<trabajo>/m<n> sale.py malla luz | OCASO=<trabajo> sale.py tex"""
import sys, json, math, numpy as np
from PIL import Image
S = os.environ['OCASO'] + '/'; OUT = S + 'ocaso/bruto/'; os.makedirs(OUT, exist_ok=True); que = sys.argv[1:]; C = json.load(open(S + 'conf.json')) if os.path.exists(S + 'conf.json') else {}
def limpia(ind, B):
    """suaviza el ruido dentro de cada carta: el color con radio amplio y la claridad con uno corto que respeta los bordes de sombra"""
    y = ind.mean(2); ok = y > 1e-4; col = ind / np.maximum(y, 1e-4)[..., None]; ly = np.log(y + .01); M = 6; n = len(y)
    den = np.zeros(y.shape, np.float32); num = np.zeros(ind.shape, np.float32); d2 = den.copy(); n2 = den.copy(); P = lambda a: np.pad(a, [(M, M), (M, M)] + [(0, 0)] * (a.ndim - 2)); pb, pok, pi, py, pl = P(B), P(ok), P(ind), P(y), P(ly)
    for dy in range(-M, M + 1):
        for dx in range(-M, M + 1):
            r = dx * dx + dy * dy
            if r > M * M: continue
            s = (slice(M + dy, M + dy + n), slice(M + dx, M + dx + n)); w = ((pb[s] == B) & pok[s]).astype(np.float32); g = w * math.exp(-r / 14.); den += g; num += pi[s] * g[..., None]
            if r <= 9: g = w * math.exp(-r / 4.) * np.exp(-((pl[s] - ly) / .55) ** 2); d2 += g; n2 += py[s] * g
    c = num / np.maximum(num.mean(2, keepdims=True), 1e-6); return np.where((ok & (den > 0))[..., None], c * (n2 / np.maximum(d2, 1e-6))[..., None], ind).astype(np.float32)
def derecho(A):
    """Da vuelta los carteles que se leen al reves: visto de frente, u debe crecer hacia la derecha"""
    T = A.reshape(-1, 3, A.shape[1]); n = T[:, 0, 3:6]; d = np.cross(-n, [0, 1, 0]); e = T[:, 1:, :3] - T[:, :1, :3]; w = T[:, 1:, 6:8] - T[:, :1, 6:8]
    x = np.einsum('ijk,ik->ij', e, d); y = e[:, :, 1]; q = x[:, 0] * y[:, 1] - x[:, 1] * y[:, 0]; du = (w[:, 0, 0] * y[:, 1] - w[:, 1, 0] * y[:, 0]) * np.sign(q)
    mal = (np.abs(n[:, 1]) < .3) & (du < -1e-6); u = T[mal, :, 6]; T[mal, :, 6] = u.min(1, keepdims=True) + u.max(1, keepdims=True) - u; print('carteles al reves', mal.sum(), 'de', len(T)); return T.reshape(A.shape)
if 'malla' in que:
    D = np.load(S + 'ocaso/obra2.npz'); v, f, n, uv, uv2, c, pz = (D[k] for k in ('v', 'f', 'n', 'uv', 'uv2', 'c', 'pieza')); P = v[f]; cen = P.mean(1)
    capa = np.round(c[f[:, 0], 3] * 15).astype(int)
    T = np.load(S + 'ocaso/luz_todo.npy', mmap_mode='r'); H = len(T); q2 = np.concatenate([uv2[f].mean(1), uv2[f].mean(1) * .5 + uv2[f[:, 0]] * .5]); i = np.clip((q2 * H).astype(int), 0, H - 1)
    negra = np.asarray(T[i[:, 1], i[:, 0]]).astype(np.float32).max(1).reshape(2, -1).max(0) < .012; negra &= C['cielo'] > .5; negra &= (cen[:, 1] > 6) | (abs(cen[:, 0]) > C['w'] + 4) | (abs(cen[:, 2]) > C['h'] + 4); uv2 = uv2.copy(); uv2[f[negra]] = .4 / 1024; print('caras sin luz corregidas', negra.sum())
    u, g = np.unique(pz, return_inverse=True); lo = np.full((len(u), 3), 1e9); hi = -lo; np.minimum.at(lo, g, P.min(1)); np.maximum.at(hi, g, P.max(1)); m = np.sort(hi - lo, axis=1); fino = (((m[:, 1] < .3) & (u < 10 ** 6)) | ((m[:, 2] < 1.2) & (m[:, 1] < .4)) | ((m[:, 2] < 2.5) & (m[:, 1] < .25)))[g] & (capa != 15) & (pz < 2 * 10 ** 6); pc = ((lo + hi) / 2)[g]
    v2, bis = D['v2'], D['bis']; W, H = C['w'] + 14, C['h'] + 14; juego = (np.abs(pc[:, 0]) < W) & (np.abs(pc[:, 2]) < H) & (pc[:, 1] > -7) & (pz < 2 * 10 ** 6); reja = pz >= 3 * 10 ** 6
    CX, CZ = max(25., W / 5), max(25., H / 5); celda = np.floor((cen[:, 0] + W) / CX).astype(int).clip(0, 9) * 10 + np.floor((cen[:, 2] + H) / CZ).astype(int).clip(0, 9); lejos = 1000 + np.floor((np.arctan2(cen[:, 0], -cen[:, 2]) / 6.2832 + .5) * 7.99).astype(int)
    grupos = [(100 + celda, juego & ~fino, v), (300 + celda, juego & fino, v), (500 + celda, juego & ~fino & ~bis, v2), (lejos, ~juego & ~reja & ~bis, v2), (7000 + (pz - 3 * 10 ** 6) // 10 ** 5, reja, v)]  # cerca, detalle fino, version simple para lejos, fondo, rejas
    L = []; B = open(OUT + 'malla.bin', 'wb'); col = np.c_[np.sqrt(np.clip(c[:, :3], 0, 1)), c[:, 3]]
    for clave, cual, V in grupos:
      for z in np.unique(clave[cual]):
        F = f[cual & (clave == z)].ravel(); A = np.c_[V, n, uv, uv2, col][F].astype(np.float32); A = derecho(A) if z >= 7000 else A; r = A.copy(); r[:, :3] = r[:, :3].round(3); r[:, 3:6] = r[:, 3:6].round(2); r[:, 6:8] = r[:, 6:8].round(4); r[:, 8:10] = (r[:, 8:10] * 4096 * 4).round() / 16384; r[:, 10:] = r[:, 10:].round(3)
        _, i0, inv = np.unique(np.ascontiguousarray(r).view(np.dtype((np.void, r.dtype.itemsize * r.shape[1]))).ravel(), return_index=True, return_inverse=True)
        orden = np.empty(len(i0), int); q = np.argsort(i0); orden[q] = np.arange(len(q)); A = A[i0[q]]; idx = orden[inv.ravel()].reshape(-1, 3)[:, ::-1].ravel().astype(np.int32)  # Godot: horario
        L.append(dict(z=int(z), v=len(A), i=len(idx), pos=B.tell())); [B.write(A[:, a:b].astype(np.float32).tobytes()) for a, b in ((0, 3), (3, 6), (6, 8), (8, 10), (10, 14))]; B.write(idx.tobytes())
    json.dump(L, open(OUT + 'malla.json', 'w')); print(len(L), 'mallas', {k: sum(q['i'] for q in L if a <= q['z'] < b) // 3 for k, a, b in (('cerca', 100, 300), ('fino', 300, 500), ('simple', 500, 1000), ('fondo', 1000, 9000))})
if 'luz' in que:
    sol = np.load(S + 'ocaso/luz_sol.npy').astype(np.float32).mean(2); todo = np.load(S + 'ocaso/luz_todo.npy').astype(np.float32); ind = np.clip(todo - sol[..., None] * np.array(C['color']) * C['fuerza'], 0, 8)
    from scipy.ndimage import median_filter
    ind = np.stack([median_filter(ind[..., i], 3) for i in range(3)], 2)
    if C.get('luces'): ind = limpia(ind, (lambda B: B[::len(B) // len(ind), ::len(B) // len(ind)])(np.load(S + 'ocaso/bloques.npy')))
    e = max(1, len(sol) // 1024); ind[:e, :e] = np.array({0: (.42, .34, .44), 8: (.52, .50, .50), 1: (.46, .46, .48), 2: (.05, .07, .08), 3: (.50, .48, .50), 4: (.14, .10, .22), 5: (.40, .44, .42), 6: (.50, .54, .60), 7: (.50, .54, .60)}[C['mapa']]); sol[:e, :e] = .15 if C['fuerza'] > 1 else 0
    a = np.dstack([np.sqrt(np.clip(ind / 4, 0, 1)), np.sqrt(np.clip(sol, 0, 1))]); (np.clip(a * 255 + .5, 0, 255).astype(np.uint8)).tofile(OUT + 'luz.rgba'); print('luz', ind.mean((0, 1)), sol.mean())
if 'tex' in que:
    T = S + 'tex/'; capas = [('castle_wall_slates', .5), ('rock_face_03', .35), ('rock_tile_floor_02', .28), ('blue_metal_plate', .3), ('concrete_wall_008', .5), ('clay_roof_tiles_02', .5), ('weathered_brown_planks', .6), ('rock_wall_08', .4), ('metal_plate', .3), ('box_profile_metal_sheet', .15), ('asphalt_02', .4), ('painted_plaster_wall', .4), ('long_white_tiles', .5), ('forest_ground_04', .8), ('leafy_grass', 1.05)]
    A = open(OUT + 'color.rgb', 'wb'); N = open(OUT + 'relieve.rgba', 'wb'); lin = lambda x: (np.asarray(x, np.float32) / 255) ** 2.2
    for nom, sat in capas:
        d = lin(Image.open(T + nom + '_d.jpg').convert('RGB').resize((1024, 1024))); g = d.mean(2, keepdims=True); d = g + (d - g) * sat; d /= d.mean((0, 1)); lum = d.mean(2); print(nom, 'pct99', np.percentile(d, 99).round(2)); d = np.clip(d / 3, 0, 1) ** (1 / 2.2); A.write((d * 255 + .5).astype(np.uint8).tobytes())
        n = np.asarray(Image.open(T + nom + '_n.jpg').convert('RGB').resize((1024, 1024))); a = np.asarray(Image.open(T + nom + '_a.jpg').convert('RGB').resize((1024, 1024))); h = np.asarray(Image.open(T + nom + '_h.jpg').convert('L').resize((1024, 1024)), np.float32); h = (h - np.percentile(h, 1)) / max(1, np.percentile(h, 99) - np.percentile(h, 1)); N.write(np.dstack([n[..., :2], a[..., 1], (np.clip(h, 0, 1) * 255).astype(np.uint8)]).tobytes())
