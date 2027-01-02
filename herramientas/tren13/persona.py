# Personajes de El Ultimo Tren (0.13): convierte fotos de frente (y espalda) en mallas con el esqueleto de Brigada.
# Silueta de la foto -> se lleva al cuerpo del juego con una deformacion suave -> volumen -> malla -> pesos del cuerpo -> pose de reposo.
# uso: $PY persona.py <carpeta con SuperHero_Male.bin y hueso.json> <criatura|habitante|soldado|centinela> [revisar]
import sys, json, numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
from scipy.interpolate import RBFInterpolator
from scipy.spatial import cKDTree
from skimage.measure import marching_cubes
D = sys.argv[1] + '/'; Q = sys.argv[2]; REV = len(sys.argv) > 3
import os; F = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../docs/ultimo_tren/personajes/')
A60 = np.radians(60.4)
# articulaciones en la foto (x, y): coronilla, menton, base del cuello, hombro, codo, muneca, cadera, rodilla, tobillo, suela (lado izquierdo de la imagen; el otro es espejo)
GENTE = dict(alto=157, menton=412, cuello=480, hombro=(474, 532), codo=(338, 757), muneca=(216, 965), cadera=(575, 1120), rodilla=(541, 1430), tobillo=(517, 1775), suela=(512, 1862), eje=667)
CASCO = dict(alto=232, menton=493, cuello=527, hombro=(484, 575), codo=(356, 782), muneca=(253, 975), cadera=(572, 1085), rodilla=(540, 1430), tobillo=(520, 1735), suela=(512, 1838), eje=667)
INFO = {
    'criatura': dict(frente='visor_frente', espalda='visor_espalda', j=GENTE, alto=1.885, tela=.024, mano=(.052, .040, .028)),
    'habitante': dict(frente='habitante_frente', espalda=None, j=GENTE, alto=1.865, tela=.024, mano=(.46, .29, .21)),
    'soldado': dict(frente='soldado_frente', espalda=None, j=CASCO, alto=1.90, tela=.030, mano=(.035, .036, .036)),
    'centinela': dict(frente='soldado_frente', espalda=None, j=CASCO, alto=1.90, tela=.030, mano=(.012, .012, .014)),
}[Q]
def lee(n):
    b = open(D + n + '.bin', 'rb').read(); v, i, k = np.frombuffer(b, '<u4', 3); o = 12; r = {}
    for c, w, t in (('v', 3, '<f4'), ('n', 3, '<f4'), ('uv', 2, '<f4'), ('c', 4, '<f4'), ('b', k, '<i4'), ('w', k, '<f4')):
        r[c] = np.frombuffer(b, t, v * w, o).reshape(-1, w).copy(); o += v * w * 4
    r['i'] = np.frombuffer(b, '<i4', i, o).reshape(-1, 3).copy(); return r
H = json.load(open(D + 'hueso.json'))['h']; NH = {h[0]: k for k, h in enumerate(H)}; PH = np.array([h[2:] for h in H])
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
# --- cuerpo del juego con los brazos abajo, como en la foto
C = lee('SuperHero_Male'); M = np.tile(np.eye(4), (len(H), 1, 1))
for l, s in (('_l', -1), ('_r', 1)):
    p = PH[NH['upperarm' + l]]; c, z = np.cos(A60), np.sin(A60) * s; R = np.array([[c, -z, 0], [z, c, 0], [0, 0, 1.]])
    T = np.eye(4); T[:3, :3] = R; T[:3, 3] = p - R @ p
    for k, h in enumerate(H):
        q = k
        while q >= 0:
            if q == NH['upperarm' + l]: M[k] = T; break
            q = H[q][1]
def mezcla(b, w): return np.einsum('nk,nkij->nij', w, M[b])
W = C['w'] / C['w'].sum(1, keepdims=True); MB = mezcla(C['b'], W)
BV = np.einsum('nij,nj->ni', MB, np.c_[C['v'], np.ones(len(W))])[:, :3]
def punto(n): k = NH[n]; return (M[k] @ np.r_[PH[k], 1])[:3]
# --- deformacion: cuerpo (x, y) -> foto (u, v)
J = INFO['j']; e = J['eje']; par = [((0, INFO['alto']), (e, J['alto'])), ((0, 1.612), (e, J['menton'])), ((0, 1.52), (e, J['cuello']))]
for s, l in ((1, '_l'), (-1, '_r')):
    for n, q in (('upperarm', 'hombro'), ('lowerarm', 'codo'), ('hand', 'muneca'), ('thigh', 'cadera'), ('calf', 'rodilla'), ('foot', 'tobillo')):
        p = punto(n + l); par.append(((p[0], p[1]), (e + s * (e - J[q][0]), J[q][1])))
    par.append(((s * .114, 0), (e + s * (e - J['suela'][0]), J['suela'][1])))
RB = RBFInterpolator(np.array([p[0] for p in par]), np.array([p[1] for p in par], float), kernel='thin_plate_spline', smoothing=2e-5)
# --- silueta
def foto(n): return np.asarray(Image.open(F + n + '.jpg').convert('RGB')).astype(np.float32) / 255
def silueta(a, oscuro=False):
    h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; X = (x / w * 2 - 1); Y = (y / h * 2 - 1)
    sirve = np.zeros((h, w), bool); sirve[:130] = 1; sirve[:, :80] = 1; sirve[:, -80:] = 1; sirve[:450, :480] = 1; sirve[:450, -480:] = 1; sirve[1200:, :400] = 1; sirve[1200:, -400:] = 1; sirve[1300:1700, 630:700] = 1; sirve[1930:] = 1
    s = np.zeros_like(sirve); s[::6, ::6] = 1; s &= sirve; B = lambda X, Y: np.stack([X**i * Y**k for i in range(7) for k in range(7 - i)], -1)
    f = np.stack([(B(X[::4, ::4], Y[::4, ::4]) @ np.linalg.lstsq(B(X[s], Y[s]), a[s][:, c], rcond=None)[0]) for c in range(3)], -1)
    f = np.stack([nd.zoom(f[..., c], 4, order=1)[:h, :w] for c in range(3)], -1); f = np.pad(f, ((0, h - f.shape[0]), (0, w - f.shape[1]), (0, 0)), 'edge')
    d = a - f; L = d.mean(-1); cr = abs(a - a.mean(-1, keepdims=True)).max(-1)
    if oscuro:                                                # soldado: gris oscuro sobre gris
        from skimage.segmentation import watershed
        g = nd.gaussian_filter(a.mean(-1), 1.2); k = np.zeros((h, w), int); k[nd.binary_erosion((g < np.where(y > 1700, .2, .27)) & (abs(x - 667) < 500) & (y > 220) & (y < 1850), iterations=3)] = 1
        k[(y < 215) | (y > 1872) | (x < 150) | (x > 1183)] = 2; k[(abs(x - 667) > 330) & ((y < 560) | (y > 1200))] = 2; k[(abs(x - 667) > 130) & (y < 470)] = 2
        for u, v, r in ((206, 850, 14), (200, 930, 22), (0, 1290, 10), (0, 1500, 50), (0, 1700, 60), (270, 1500, 50), (270, 1750, 30)):
            for z in (1, -1): k[np.hypot(x - 667 - u * z, y - v) < r] = 2
        m = watershed(nd.gaussian_gradient_magnitude(a.mean(-1), 1.5), k) == 1; m = nd.binary_fill_holes(m | (m[:, ::-1] & (abs(L) > .06))) & (k != 2)
    else: m = (cr > .055) | ((L < -.22) & (y < 1560)) | ((L > .12) & (y < 1560)) | ((a.mean(-1) < .16) & (y > 1500))
    m = nd.binary_opening(nd.binary_closing(m, iterations=3), iterations=3); g, n = nd.label(~m); z = nd.sum(~m, g, range(1, n + 1)); m |= np.isin(g, 1 + np.flatnonzero(z < 9000) ) & ~((abs(x - 667) < 60) & (y > 1150))
    g, n = nd.label(m); m = g == (1 + np.argmax(nd.sum(m, g, range(1, n + 1)))); return m
def rellena(a, m, er=3):
    """extiende el color de la figura hacia el fondo para que no se vea gris en los bordes"""
    i = nd.distance_transform_edt(~nd.binary_erosion(m, iterations=er), return_distances=False, return_indices=True); return a[i[0], i[1]]
fr = foto(INFO['frente']); mf = silueta(fr, INFO['j'] is CASCO)
if INFO['j'] is CASCO: mf &= ~((np.mgrid[0:2000, 0:1333][0] > 1868))
mf = nd.binary_opening(mf, iterations=2)
if REV:
    o = fr.copy(); o[~mf] = o[~mf] * .25 + [0, .35, .5]; im = Image.fromarray((o * 255).astype(np.uint8)); d = ImageDraw.Draw(im)
    for p, q in par: d.ellipse([q[0] - 8, q[1] - 8, q[0] + 8, q[1] + 8], outline=(255, 0, 0), width=4)
    im.resize((666, 1000)).save(D + 'rev_%s.png' % Q)
# --- volumen
V = .0085; xs = np.arange(-.72, .72 + V, V); ys = np.arange(-.02, INFO['alto'] + .05, V); zs = np.arange(-.30, .33, V)
gx, gy = np.meshgrid(xs, ys); uv = RB(np.c_[gx.ravel(), gy.ravel()]).reshape(gx.shape + (2,))
dent = nd.distance_transform_edt(mf) - nd.distance_transform_edt(~mf); dpx = nd.map_coordinates(nd.gaussian_filter(dent, 2), [uv[..., 1], uv[..., 0]], order=1, mode='nearest')
esc = np.hypot(*np.gradient(uv[..., 1], V)) ; ds = dpx / np.maximum(esc, 400); ds = np.where(gy < 0.002, np.minimum(ds, gy - .002), ds)
brazo = np.zeros_like(gx)                                     # avance a lo largo del brazo: se corta en la muneca, la mano es la del cuerpo
for s, l in ((1, '_l'), (-1, '_r')):
    a, b = punto('upperarm' + l), punto('hand' + l); u = (b - a)[:2]; L = np.hypot(*u); u /= L; t = (gx - a[0]) * u[0] + (gy - a[1]) * u[1]; lado = (gx * s > .2)
    brazo = np.where(lado, t / L, brazo); ds = np.where(lado & (gy < 1.35), np.minimum(ds, L + .004 - t), ds)
dz = nd.distance_transform_edt(ds > 0) * V; dz = np.minimum(dz, np.maximum(ds, 0) * 1.05 + .002)
# radio local: el mayor circulo que contiene a cada punto
Rl = np.zeros_like(dz); orden = np.argwhere(dz > 0); val = dz[dz > 0]; o = np.argsort(val)
for k in o:
    y, x = orden[k]; r = val[k]; n = int(r / V); y0, y1, x0, x1 = max(0, y - n), y + n + 1, max(0, x - n), x + n + 1
    yy, xx = np.ogrid[y0:min(y1, dz.shape[0]), x0:min(x1, dz.shape[1])]; z = ((yy - y)**2 + (xx - x)**2) * V * V <= r * r; Rl[y0:y1, x0:x1][z] = np.maximum(Rl[y0:y1, x0:x1][z], r)
Rl = np.maximum(nd.gaussian_filter(Rl, 1.2), .012)
import bpy; from mathutils import Vector; from mathutils.bvhtree import BVHTree
T = BVHTree.FromPolygons([Vector(v) for v in BV], C['i'].tolist())
zf = np.full(gx.shape, np.nan); zb = zf.copy()
for y, x in np.argwhere(ds > -.03):
    a = T.ray_cast(Vector((gx[y, x], gy[y, x], 1)), Vector((0, 0, -1)))[0]
    if a is not None: zf[y, x] = a.z; zb[y, x] = T.ray_cast(Vector((gx[y, x], gy[y, x], -1)), Vector((0, 0, 1)))[0].z
ok = ~np.isnan(zf); mid = np.where(ok, (zf + zb) / 2, 0); med = np.where(ok, (zf - zb) / 2, 0)
def difunde(a, peso, s): return nd.gaussian_filter(a * peso, s) / np.maximum(nd.gaussian_filter(peso * 1., s), 1e-6)
eje = ok & (dz > Rl * .55); mid2 = difunde(mid, eje * 1. + ok * .02, [3, 7]); med2 = difunde(med, eje * 1. + ok * .02, [3, 7])
pie = 1 - sm(.10, .19, gy); cabeza = sm(1.50, 1.60, gy) * (abs(gx) < .25)
E = np.sqrt(np.maximum(1 - (1 - np.clip(dz / Rl, 0, 1))**2, 0))
esp = np.maximum(med2 + INFO['tela'], Rl * np.where(abs(gx) > .24, .96, .78)); esp = np.where(brazo > .1, Rl * .97, esp)
faldon = np.exp(-((gy - .88) / .10)**2) * (abs(gx) < .26) * (INFO['j'] is GENTE); esp = esp + faldon * .022
zc = mid2
if Q in ('soldado', 'centinela'): esp = esp + .030 * np.exp(-((gy - 1.25) / .16)**2) * (abs(gx) < .2)
if cabeza.max() > 0:
    rh = {'criatura': .155, 'habitante': .118, 'soldado': .145, 'centinela': .145}[Q]; zc = zc * (1 - cabeza) + cabeza * {'criatura': .005, 'habitante': .012}.get(Q, .02); esp = esp * (1 - cabeza) + cabeza * rh
F1 = zc + esp * E; B1 = zc - esp * E
lum = nd.gaussian_filter(fr.mean(-1), 2.5) - nd.gaussian_filter(fr.mean(-1), 22); rel = nd.map_coordinates(lum, [uv[..., 1], uv[..., 0]], order=1, mode='nearest')
F1 = F1 + np.clip(rel, -.12, .12) * (.075 if INFO['j'] is GENTE else .11) * np.clip(dz / .03, 0, 1) * (1 - pie)
if Q == 'habitante':                                          # cara: relieve del cuerpo del juego
    c = np.exp(-((gx / .078)**4)) * sm(1.605, 1.64, gy) * (1 - sm(1.80, 1.85, gy)) * ok; F1 = F1 * (1 - c) + c * (nd.gaussian_filter(nd.median_filter(np.where(ok, zf, mid2), 5), .9) + .008)
if Q == 'criatura':                                           # capucha con la calavera adentro
    u, v = uv[..., 0], uv[..., 1]; r = np.hypot((u - 667) / 88, (v - 318) / 138); dentro = 1 - sm(.92, 1.10, r)
    cara = .088 - .030 * (np.clip(r, 0, 1))**2 * 1.5 + np.exp(-((u - 667) / 26)**2 - ((v - 350) / 60)**2) * .012; ojo = np.exp(-((abs(u - 667) - 38) / 20)**2 - ((v - 300) / 17)**2); cara = cara - ojo * .012
    F1 = F1 * (1 - dentro) + dentro * cara + np.exp(-((r - 1.18) / .10)**2) * .020 * (v < 470)
piem = pie * ok; F1 = F1 * (1 - piem) + piem * (np.nan_to_num(zf) + .016); B1 = B1 * (1 - piem) + piem * (np.nan_to_num(zb) - .014)
F1 = nd.gaussian_filter(F1, .6); B1 = nd.gaussian_filter(B1, .8)
Z = zs[None, None, :]; campo = np.minimum(np.minimum(F1[..., None] - Z, Z - B1[..., None]), np.clip(ds, -.03, .03)[..., None] * 1.4)
v, f, _, _ = marching_cubes(campo, 0); P = np.c_[xs[0] + v[:, 1] * V, ys[0] + v[:, 0] * V, zs[0] + v[:, 2] * V]
g = P[f]; n = np.cross(g[:, 1] - g[:, 0], g[:, 2] - g[:, 0]); vol = np.einsum('ij,ij->i', g[:, 0], n).sum()
if vol < 0: f = f[:, ::-1]
# --- simplifica
me = bpy.data.meshes.new('m'); me.from_pydata(P.tolist(), [], f.tolist()); ob = bpy.data.objects.new('m', me); bpy.context.scene.collection.objects.link(ob)
s = ob.modifiers.new('s', 'SMOOTH'); s.factor = .5; s.iterations = 2
d = ob.modifiers.new('d', 'DECIMATE'); d.ratio = min(1, 9000 / len(f)); d.use_collapse_triangulate = True
ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); ev.calc_loop_triangles()
P = np.array([x.co for x in ev.vertices]); f = np.array([t.vertices for t in ev.loop_triangles]); lab = nd.label  # una sola pieza
import scipy.sparse as sp; from scipy.sparse.csgraph import connected_components as cc
n, q = cc(sp.coo_matrix((np.ones(len(f) * 2), (np.r_[f[:, 0], f[:, 1]], np.r_[f[:, 1], f[:, 2]])), shape=(len(P),) * 2)); big = np.bincount(q).argmax(); f = f[q[f[:, 0]] == big]
print(Q, 'malla', len(f), 'triangulos, silueta', mf.mean().round(3), 'cuerpo', BV.min(0).round(2), BV.max(0).round(2))
# --- pesos: los del punto mas cercano del cuerpo
ar = np.cross(P[f[:, 1]] - P[f[:, 0]], P[f[:, 2]] - P[f[:, 0]]); N = np.zeros_like(P)
for k in range(3): np.add.at(N, f[:, k], ar)
N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
nh = len(H); PW = np.zeros((len(P), nh)); BW = np.zeros((len(BV), nh)); np.add.at(BW, (np.repeat(np.arange(len(BV)), C['b'].shape[1]), C['b'].ravel()), W.ravel())
kd = cKDTree(BV); dd, ii = kd.query(P, 12); pe = 1 / (dd + .012)**2; pe /= pe.sum(1, keepdims=True); PW = np.einsum('nk,nkh->nh', pe, BW[ii])
dedos = [k for k, h in enumerate(H) if any(z in h[0] for z in ('index', 'middle', 'ring', 'pinky', 'thumb'))]
for l in '_l', '_r':
    k = [q for q in dedos if H[q][0].endswith(l)]; PW[:, NH['hand' + l]] += PW[:, k].sum(1); PW[:, k] = 0
if INFO['j'] is GENTE:                                        # el faldon sigue a las dos piernas y a la cadera
    t = np.exp(-((P[:, 1] - .86) / .09)**2)[:, None] * .5; z = PW.copy(); z[:] = 0; z[:, NH['pelvis']] = 1; PW = PW * (1 - t) + z * t
for c, r in ((('Head', 'neck_01'), sm(1.60, 1.64, P[:, 1]) * (abs(P[:, 0]) < .2)),): z = np.zeros_like(PW); z[:, NH['Head']] = 1; PW = PW * (1 - r[:, None]) + z * r[:, None]
k4 = np.argsort(-PW, 1)[:, :4]; w4 = np.take_along_axis(PW, k4, 1); w4 /= w4.sum(1, keepdims=True)
Mi = np.linalg.inv(mezcla(k4, w4)); R = np.einsum('nij,nj->ni', Mi, np.c_[P, np.ones(len(P))])[:, :3]
Nr = np.einsum('nji,nj->ni', np.linalg.inv(Mi)[:, :3, :3], N); Nr /= np.linalg.norm(Nr, axis=1, keepdims=True)
# --- coordenadas: frente a la izquierda del atlas, espalda a la derecha. La altura se corrige por la perspectiva de la camara (pies)
CAJA = (105, 130, 1228, 1905)
def coord(P, atras):
    z = P[:, 2] - .0; y = P[:, 1] - np.where(atras, -z, z) * np.clip(1.15 - P[:, 1], 0, 2) / 4.2
    q = RB(np.c_[np.where(atras, P[:, 0], P[:, 0]), y]); u = (q[:, 0] - CAJA[0]) / (CAJA[2] - CAJA[0]); w = (q[:, 1] - CAJA[1]) / (CAJA[3] - CAJA[1]); return np.c_[np.clip(u, .002, .998) * .5 + np.where(atras, .5, 0), np.clip(w, .002, .998)]
z0 = nd.map_coordinates((F1 + B1) / 2, [(P[:, 1] - ys[0]) / V, (P[:, 0] - xs[0]) / V], order=1, mode='nearest')
nz = N[:, 2] + np.clip((P[:, 2] - z0) * 4, -.5, .5); mz = 1 - sm(-.30, .30, nz)      # 0 frente, 1 espalda: el shader mezcla las dos fotos
S = dict(v=R, n=Nr, uv=coord(P, np.zeros(len(P), bool)), uv2=coord(P, np.ones(len(P), bool)), c=mz[:, None], b=k4, w=w4)
# --- manos del cuerpo del juego
m = (abs(C['v'][:, 0]) > .655); t = m[C['i']].all(1); usa = np.unique(C['i'][t]); re = -np.ones(len(m), int); re[usa] = np.arange(len(usa)) + len(S['v'])
hv = C['v'][usa]; hb = C['b'][usa]; hw = W[usa]; o = np.argsort(-hw, 1)[:, :4]; hb = np.take_along_axis(hb, o, 1); hw = np.take_along_axis(hw, o, 1); hw /= hw.sum(1, keepdims=True)
gr = {'criatura': .002, 'habitante': 0}.get(Q, .004); hv = hv + C['n'][usa] * gr
hu = np.c_[.455 + .035 * np.clip((abs(hv[:, 0]) - .65) / .28, 0, 1), .02 + .09 * np.clip(hv[:, 2] * 3 + .6, 0, 1)]
S = {k: np.concatenate([S[k], q]) for k, q in (('v', hv), ('n', C['n'][usa]), ('uv', hu), ('uv2', hu), ('c', np.zeros((len(hv), 1))), ('b', hb), ('w', hw))}; f = np.concatenate([f, re[C['i'][t]][:, ::-1]])
# --- atlas
back = foto(INFO['espalda']) if INFO['espalda'] else None
luz = np.zeros(fr.shape[:2]); luzb = luz.copy(); yy, xx = np.mgrid[0:2000, 0:1333]
def limpia(a, m): return rellena(a, m)
AF = limpia(fr, mf)
if Q == 'criatura':
    AB = limpia(back, silueta(back))[:, ::-1]; luz = np.clip((AF[..., 0] - AF[..., 2] - .25) * 5, 0, 1) * (np.hypot((abs(xx - 667) - 38) / 16, (yy - 302) / 13) < 1)
elif Q == 'habitante':
    vb = foto('visor_espalda'); AB = limpia(vb, silueta(vb))[:, ::-1]; es = limpia(fr, mf)
    bz = sm(200, 235, abs(xx - 667) - 20 * sm(480, 560, yy)) * (yy < 1060); AB = AB * (1 - bz[..., None]) + es * bz[..., None]
    pz = sm(1130, 1160, yy) * (1 - sm(1600, 1640, yy)); AB = AB * (1 - pz[..., None]) + es * pz[..., None]
    rp = np.random.default_rng(8); h1 = nd.gaussian_filter(rp.random((2000, 1333)), [26, 1.6]); h2 = nd.gaussian_filter(rp.random((2000, 1333)), [60, 7]); h1 = (h1 - h1.mean()) / h1.std() * .22 + (h2 - h2.mean()) / h2.std() * .16
    z = np.array([.215, .155, .115]) * np.clip(1 + h1, .35, 1.9)[..., None]; c = (1 - sm(388, 425, yy + 10 * h1))[..., None]; AB = AB * (1 - c) + z * c
    cap = sm(395, 430, yy) * (1 - sm(470, 490, yy)) * (abs(xx - 667) < 190); AB = AB * (1 - cap[..., None]) + np.roll(limpia(vb, silueta(vb))[:, ::-1], 170, 0) * cap[..., None]
else:
    AB = AF.copy(); ca = AF[250:330, 560:640]; ca = np.concatenate([ca, ca[:, ::-1]], 1); ca = np.concatenate([ca, ca[::-1]]); z = np.tile(ca, (3, 3, 1)); k = AB.copy(); k[255:575, 427:907] = z[:320, :480]
    c = (1 - sm(.80, 1.0, np.hypot((xx - 667) / 118, (yy - 385) / 150)))[..., None]; AB = AB * (1 - c) + k * c
    ca = np.exp(-((xx - 667) / 34)**4 - ((yy - 285) / 40)**4)[..., None] * 1.; AB = AB * (1 - ca) + k * ca
if Q == 'soldado':
    luz = np.clip((AF[..., 0] - AF[..., 2] - .2) * 2.2, 0, 1) * (yy < 400) * (yy > 320)
if Q == 'centinela':
    G = 2; im = Image.new('L', (1333 * G, 2000 * G)); d = ImageDraw.Draw(im); ib = Image.new('L', im.size); db = ImageDraw.Draw(ib)
    def tr(p, g=9, lados=2, d=d):
        for s in (1, -1)[:lados]:
            q = [(667 + s * (x - 667), y) for x, y in p]; d.line([(x * G, y * G) for x, y in q], fill=255, width=int(g * G), joint='curve')
            for x, y in q: d.ellipse([(x - g / 2) * G, (y - g / 2) * G, (x + g / 2) * G, (y + g / 2) * G], fill=255)
    for dd in (d, db):
        tr([(667, 236), (667, 300)], 11, 1, dd); tr([(560, 332), (600, 322), (667, 318)], 8, 2, dd)        # cresta y ceja
        tr([(478, 536), (430, 580), (404, 640)], 10, 2, dd); tr([(404, 640), (470, 648)], 8, 2, dd)            # hombrera
        tr([(296, 806), (226, 934)], 9, 2, dd); tr([(226, 934), (282, 950)], 8, 2, dd)                        # antebrazo
        tr([(596, 590), (620, 700), (667, 714)], 9, 2, dd); tr([(667, 714), (667, 905)], 8, 1, dd)              # pecho
        tr([(520, 940), (620, 944)], 7, 2, dd)                                                                 # cinturon
        tr([(545, 1010), (528, 1180), (488, 1300)], 9, 2, dd); tr([(488, 1300), (560, 1334), (606, 1300)], 8, 2, dd)  # muslo
        tr([(490, 1400), (540, 1372), (590, 1400)], 7, 2, dd); tr([(536, 1520), (530, 1680)], 10, 2, dd); tr([(470, 1690), (530, 1712), (580, 1690)], 8, 2, dd)  # canilla
        tr([(440, 1846), (510, 1856), (560, 1838)], 8, 2, dd)                                                   # bota
    tr([(667, 400), (612, 418), (576, 466)], 8); tr([(590, 400), (620, 396)], 6)                                # mascara
    db.line([(x * G, y * G) for x, y in [(667, 300), (667, 500)]], fill=255, width=10 * G); db.line([(x * G, y * G) for x, y in [(590, 470), (667, 500), (744, 470)]], fill=255, width=9 * G)
    L1, L2 = (np.asarray(i.resize((1333, 2000), Image.LANCZOS)) / 255. for i in (im, ib)); luz, luzb = L1, L2
    def negro(a):
        l = a.mean(-1, keepdims=True); r = l - nd.gaussian_filter(l, [30, 30, 0]); return np.clip(.085 + r * .95, .02, .6) * np.array([.96, 1., 1.06])
    vis = np.exp(-((xx - 667) / 80)**6 - ((yy - 363) / 30)**6)[..., None]; AF = negro(AF) * (1 - vis) + vis * (np.array([.035, .045, .055]) + .16 * np.clip(AF.mean(-1, keepdims=True) - .35, 0, 1)); AB = negro(AB)
    bo = lambda L: np.clip(nd.gaussian_filter(L, 3) * 1.6 - L, 0, 1)[..., None]; AF = AF * (1 - .6 * bo(L1)); AB = AB * (1 - .6 * bo(L2))
    AF = AF * (1 - L1[..., None]) + L1[..., None]; AB = AB * (1 - L2[..., None]) + L2[..., None]
def hoja(a, l):
    i = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).crop(CAJA).resize((1024, 1024), Image.LANCZOS); q = Image.fromarray((np.clip(l, 0, 1) * 255).astype(np.uint8)).crop(CAJA).resize((1024, 1024), Image.LANCZOS); return np.dstack([np.asarray(i), np.asarray(q)])
at = np.concatenate([hoja(AF, luz), hoja(AB, luzb)], 1); rg = np.random.default_rng(3); z = nd.zoom(rg.random((12, 12)), 12, order=3)[:130, :110]; at[:130, 914:1024, :3] = np.clip((np.array(INFO['mano'])**(1 / 2.2)) * (.82 + .36 * z[..., None]) * 255, 0, 255); at[:130, 914:1024, 3] = 0
Image.fromarray(at.astype(np.uint8)).save(D + Q + '.png')
with open(D + Q + '.malla', 'wb') as h:
    np.array([len(S['v']), f.size, 4], '<u4').tofile(h)
    for c, t in (('v', '<f4'), ('n', '<f4'), ('uv', '<f4'), ('uv2', '<f4'), ('c', '<f4'), ('b', '<i4'), ('w', '<f4')): S[c].astype(t).tofile(h)
    f[:, ::-1].astype('<i4').tofile(h)
print(Q, 'vertices', len(S['v']), 'tri', len(f), 'reposo', S['v'].min(0).round(2), S['v'].max(0).round(2))
