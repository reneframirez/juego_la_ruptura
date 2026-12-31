import os
"""Fusil y manos en primera persona 0.8. Coordenadas del arma del juego: -z al frente, canon en y=.005.
uso: fusil.py  -> fusil.npz (piezas con carta de oclusion). Capas en alfa*15: 0 metal 1 polimero 2 goma 3 cuero 4 tela 15 luz"""
import bpy, sys, math, numpy as np
from obra import Obra, lin, rotz
import obra
METAL, POLI, GOMA, CUERO, TELA, LUZ = 0, 1, 2, 3, 4, 15
for k in range(15): obra.TESELA[k] = .22
G = Obra(); piezas = {}
def pieza(nombre):
    piezas[nombre] = [len(G.f), None]
def fin(nombre): piezas[nombre][1] = len(G.f)
C = dict(cuerpo='4d5358', oscuro='2e3236', acero='686e74', poli='3f4347', claro='868d93', goma='222426', naranja='a0744a', arena='877b67')
def caja(c, m, capa=METAL, t='cuerpo', b=.004, R=None, sin=''): 
    # el bisel minimo de obra es de 24 mm: aqui se trabaja a escala x10
    G2.caja(np.array(c) * 10, np.array(m) * 10, capa, C.get(t, t), b * 10, R, sin)
def tubo(p, q, r0, r1=None, capa=METAL, t='acero', n=14): G2.tubo(np.array(p) * 10, np.array(q) * 10, r0 * 10, (r0 if r1 is None else r1) * 10, capa, lin(C.get(t, t)), n)
def perfil(P, w, capa=METAL, t='cuerpo', b=.006, x0=0.):
    """silueta (z,y) extruida a lo ancho con canto biselado"""
    P = np.array(P, float); A = (P[:, 0] * np.roll(P[:, 1], -1) - np.roll(P[:, 0], -1) * P[:, 1]).sum()
    if A < 0: P = P[::-1]
    n = len(P); e = np.roll(P, -1, 0) - P; e /= np.linalg.norm(e, axis=1, keepdims=True); nor = np.stack([e[:, 1], -e[:, 0]], 1); m = nor + np.roll(nor, 1, 0); m /= np.maximum((m * nor).sum(1), .35)[:, None]
    I = P - m * b; tin = lin(C.get(t, t)); fil = tin * 1.9; h = w / 2; G2.np += 1; co = obra.rnd.random(2); V = lambda q, x: np.array([x0 + x, q[1], q[0]]) * 10
    from mathutils.geometry import tessellate_polygon
    tri = tessellate_polygon([[(*q, 0) for q in I]])
    for s in (1, -1):
        for a, b_, c in tri:
            T = np.array([V(I[a], s * h), V(I[b_], s * h), V(I[c], s * h)]); N = np.cross(T[1] - T[0], T[2] - T[0])
            if N[0] * s < 0: T = T[::-1]
            G2.cara(T, (s, 0, 0), tin, capa, 0 if s > 0 else 1, co)
    for i in range(n):
        j = (i + 1) % n; N = np.array([0, nor[i, 1], nor[i, 0]]); k = int(np.abs(N).argmax()); ej = k * 2 + (N[k] < 0)
        def quad(T, Ns, col, bis=False):
            T = np.array(T); Ns = np.array(Ns, float)
            if np.dot(np.cross(T[1] - T[0], T[2] - T[0]), Ns.mean(0)) < 0: T, Ns = T[::-1], Ns[::-1]
            G2.cara(T, Ns, col, capa, ej, co, None, bis)
        quad([V(P[i], h - b), V(P[j], h - b), V(P[j], -h + b), V(P[i], -h + b)], [N] * 4, tin)
        for s in (1, -1): X = np.array([s, 0, 0]); quad([V(P[i], s * (h - b)), V(P[j], s * (h - b)), V(I[j], s * h), V(I[i], s * h)], [N, N, X, X], fil, True)
class Dec(Obra): pass
G2 = Dec()
_c = G2.caja
def tornillo(x, y, z, r=.0055): s = 1 if x > 0 else -1; tubo((x, y, z), (x + s * .004, y, z), r, r * .8, METAL, 'claro', 8); caja((x + s * .0042, y, z), (.0008, r * .35, r * 1.3), METAL, 'oscuro', 0)
def riel(z0, z1, y, w=.034, x=0., R=None):
    n = round((z0 - z1) / .0225); caja((x, y - .004, (z0 + z1) / 2), (w * .62, .012, z0 - z1), METAL, 'oscuro', .002)
    for i in range(n): caja((x, y + .0055, z0 - (i + .5) * (z0 - z1) / n), (w, .0095, .0125), METAL, 'cuerpo', .0026)
def nucleo():
    # cajon superior y guardamanos
    perfil([(.118, .036), (.118, -.022), (.10, -.034), (-.335, -.034), (-.335, .040), (-.30, .046), (.10, .046)], .070, METAL, 'cuerpo', .008)
    perfil([(-.338, .044), (-.338, -.040), (-.36, -.047), (-.69, -.040), (-.715, -.022), (-.715, .036), (-.70, .044)], .078, POLI, 'poli', .011)
    for s in (-1, 1):
        for i in range(6): z = -.375 - i * .054; caja((s * .0385, .006, z), (.004, .015, .036), METAL, 'goma', .0012); caja((s * .0385, -.022, z - .012), (.004, .010, .030), METAL, 'goma', .0012)
        caja((s * .0395, .029, -.50), (.006, .007, .33), METAL, 'acero', .002)
        for z in (-.352, -.700): tornillo(s * .039, -.008, z)
    for i in range(5): caja((0, -.0455, -.40 - i * .058), (.030, .006, .034), METAL, 'goma', .0015)
    riel(.10, -.70, .049)
    # inferior, pozo del cargador, guardamonte, empunadura
    perfil([(.118, -.030), (.112, -.066), (.045, -.080), (-.085, -.076), (-.098, -.128), (-.110, -.137), (-.205, -.120), (-.212, -.105), (-.212, -.034), (.10, -.030)], .058, METAL, 'arena', .007)
    perfil([(-.100, -.122), (-.104, -.146), (-.212, -.127), (-.209, -.105)], .066, METAL, 'cuerpo', .006)
    perfil([(-.006, -.074), (-.022, -.112), (-.086, -.112), (-.092, -.106), (-.024, -.104), (.004, -.074)], .022, METAL, 'oscuro', .003)
    perfil([(-.036, -.074), (-.046, -.090), (-.043, -.102), (-.038, -.101), (-.036, -.090), (-.026, -.074)], .010, METAL, 'claro', .002)
    perfil([(.046, -.072), (.060, -.105), (.090, -.205), (.082, -.222), (.024, -.214), (.018, -.202), (.002, -.120), (-.010, -.098), (-.004, -.074)], .050, POLI, 'poli', .013)
    for i in range(6):
        y = -.118 - i * .015; z = .034 + i * .0045
        for s in (-1, 1): caja((s * .0252, y, z), (.003, .0085, .040), GOMA, 'goma', .001, np.array([[1, 0, 0], [0, .96, .28], [0, -.28, .96]]))
    # culata
    tubo((0, .012, .115), (0, .012, .30), .021, None, METAL, 'oscuro', 14)
    perfil([(.165, .040), (.150, .020), (.158, -.020), (.23, -.036), (.33, -.105), (.418, -.128), (.418, .048), (.39, .056), (.20, .052)], .050, POLI, 'poli', .011)
    perfil([(.205, .052), (.215, .066), (.375, .070), (.392, .055)], .044, GOMA, 'goma', .008); perfil([(.418, .054), (.418, -.132), (.436, -.136), (.440, .050)], .050, GOMA, 'goma', .006)
    for s in (-1, 1): caja((s * .0252, -.030, .335), (.003, .030, .085), METAL, 'goma', .001); tornillo(s * .025, .022, .20)
    # canon, bloque de gases
    tubo((0, .005, -.70), (0, .005, -.95), .0145, .0125, METAL, 'acero', 16); tubo((0, .005, -.735), (0, .005, -.775), .024, None, METAL, 'cuerpo', 12); caja((0, .034, -.755), (.022, .034, .034), METAL, 'cuerpo', .004)
    # lado izquierdo: selector, pasador, pletinas; correa naranja
    for s in (-1, 1):
        tornillo(s * .029, -.052, .085, .0075); tornillo(s * .029, -.052, -.195, .0075); tubo((s * .028, -.054, .036), (s * .036, -.054, .036), .011, .010, METAL, 'claro', 12); caja((s * .036, -.054, .024), (.006, .008, .034), METAL, 'oscuro', .002)
        caja((s * .0355, .018, -.245), (.004, .040, .150), METAL, 'arena', .0015); caja((s * .0365, .031, -.105), (.0045, .014, .110), METAL, 'oscuro', .0015)
        for i in range(5): caja((s * .0375, .018, -.19 - i * .024), (.003, .024, .009), METAL, 'goma', .0008)
    caja((.0355, .012, -.055), (.004, .034, .118), METAL, 'goma', .001)  # ventana de expulsion
    caja((-.040, .010, .098), (.010, .022, .012), METAL, 'acero', .003); caja((-.047, -.004, .100), (.006, .040, .016), TELA, 'naranja', .002)
    # soporte del panel de municion (lado izquierdo, mira al jugador)
    caja((-.041, .026, .020), (.018, .048, .098), METAL, 'oscuro', .006); caja((-.050, .026, .020), (.008, .056, .106), GOMA, 'goma', .004)
def panel():
    P = np.array([(-.0545, .004, -.026), (-.0545, .004, .066), (-.0545, .048, .066), (-.0545, .048, -.026)]) * 10; G2.np += 1; G2.cara(P if np.cross(P[1] - P[0], P[2] - P[0])[0] < 0 else P[::-1], (-1, 0, 0), lin('ffffff'), LUZ, 1)
def cargador():
    A = np.linspace(0, 1, 7); bz = -.156 - .050 * A ** 1.7; y = -.095 - .215 * A; fr = [(z - .043, yy + .010 * a) for z, yy, a in zip(bz, y, A)]; at = [(z + .043, yy - .012 * a) for z, yy, a in zip(bz, y, A)]
    perfil(fr + at[::-1], .040, POLI, 'poli', .006)
    for a in (.36, .52, .68, .84):
        z = -.156 - .050 * a ** 1.7; yy = -.095 - .215 * a
        for s in (-1, 1): caja((s * .0205, yy, z), (.004, .011, .074), POLI, 'oscuro', .0015, np.array([[1, 0, 0], [0, 1, .12], [0, -.12, 1]]))
    caja((0, -.314, -.206), (.050, .020, .104), GOMA, 'goma', .005, np.array([[1, 0, 0], [0, .985, -.17], [0, .17, .985]]))
def corredera():
    caja((.0385, .012, -.055), (.005, .026, .106), METAL, 'claro', .002); caja((.050, .018, -.100), (.030, .012, .014), METAL, 'acero', .004); caja((.066, .018, -.100), (.010, .017, .020), GOMA, 'goma', .004)
def mira(n):
    if n == 0:
        for z in (.045, -.655): caja((0, .062, z), (.040, .014, .034), METAL, 'oscuro', .003)
        for s in (-1, 1): caja((s * .016, .092, .045), (.007, .050, .014), METAL, 'cuerpo', .002); caja((s * .013, .092, -.655), (.006, .050, .012), METAL, 'cuerpo', .002)
        caja((0, .092, -.655), (.004, .048, .006), METAL, 'claro', .001); caja((0, .1165, -.652), (.005, .005, .004), LUZ, '7affc0', 0)
    elif n == 1:
        caja((0, .064, -.030), (.052, .018, .108), METAL, 'oscuro', .004); caja((0, .078, -.030), (.066, .016, .100), METAL, 'cuerpo', .005)
        for s in (-1, 1): caja((s * .0335, .118, -.040), (.009, .078, .062), METAL, 'cuerpo', .004); caja((s * .040, .100, -.030), (.006, .030, .040), GOMA, 'goma', .002); caja((s * .0265, .152, -.040), (.012, .012, .062), METAL, 'cuerpo', .003, rotz(-s * .75))
        caja((0, .1575, -.040), (.056, .009, .066), METAL, 'cuerpo', .004); tubo((.040, .078, -.005), (.052, .078, -.005), .010, .009, METAL, 'claro', 12); tubo((-.040, .078, -.050), (-.047, .078, -.050), .011, .010, METAL, 'claro', 12)
        caja((0, .088, .010), (.040, .008, .010), METAL, 'oscuro', .002)
    else:
        for z in (-.010, -.145): caja((0, .070, z), (.044, .036, .030), METAL, 'oscuro', .004); tubo((0, .115, z + .014), (0, .115, z - .014), .036, None, METAL, 'cuerpo', 20)
        # tubo hueco: se mira a traves
        for r, z0, z1 in ((.030, .055, -.21), (.041, .070, .020), (.044, -.19, -.265)):
            for i in range(20):
                a = math.tau * (i + .5) / 20; caja((math.cos(a) * r, .115 + math.sin(a) * r, (z0 + z1) / 2), (.005, 2.08 * r * math.tan(math.pi / 20) + .001, z0 - z1), METAL, 'cuerpo' if r > .035 else 'oscuro', 0, rotz(a))
        tubo((0, .142, -.075), (0, .166, -.075), .017, .015, METAL, 'claro', 14); tubo((.028, .115, -.075), (.054, .115, -.075), .017, .015, METAL, 'claro', 14)
def destapa(v, n, f, i, j):
    """los anillos de la mira telescopica son tubos con tapa: se anulan las tapas para poder mirar a traves"""
    k = 0
    for t in range(i, j):
        q = np.array(f[t]); r = np.hypot(v[q, 0], v[q, 1] - .115)
        if (abs(n[q, 2]) > .9).all() and ((abs(r - .036) < 4e-4) | (r < 4e-4)).all(): f[t] = type(f[t])([q[0]] * 3) if isinstance(f[t], (list, tuple)) else q[0]; k += 1
    print('tapas quitadas', k)
def boca(n):
    z = -.98
    if n == 0:
        tubo((0, .005, -.905), (0, .005, z), .0205, .022, METAL, 'oscuro', 16)
        for i in range(5):
            a = math.tau * i / 5; caja((math.cos(a) * .021, .005 + math.sin(a) * .021, -.950), (.004, .006, .046), METAL, 'goma', 0, rotz(a))
    elif n == 1:
        caja((0, .005, -.955), (.056, .044, .100), METAL, 'cuerpo', .008)
        for i in range(3): caja((0, .005, -.925 - i * .030), (.060, .026, .013), METAL, 'goma', .002)
    else:
        tubo((0, .005, -.90), (0, .005, -1.205), .034, None, METAL, 'oscuro', 20); tubo((0, .005, -.89), (0, .005, -.93), .037, None, METAL, 'cuerpo', 20); tubo((0, .005, -1.205), (0, .005, -1.222), .034, .026, METAL, 'cuerpo', 20)
def agarre(n):
    z = -.44
    if n == 1: perfil([(z - .030, -.044), (z + .030, -.044), (z + .034, -.165), (z + .024, -.178), (z - .018, -.178), (z - .026, -.165)], .046, POLI, 'poli', .012)
    elif n == 2: perfil([(z - .055, -.044), (z + .055, -.044), (z + .020, -.105), (z + .004, -.110), (z - .012, -.100)], .040, POLI, 'poli', .009)
    else: caja((0, -.050, z), (.036, .012, .060), POLI, 'poli', .004)
# ---------------------------------------------------------------- manos: volumen por capsulas unidas suavemente
def mano(cual):
    from skimage.measure import marching_cubes
    paso = .0042; H = []
    def cap(P, R, capa, tono, k=.012): H.append((np.array(P, float), np.array(R, float), capa, lin(tono), k))
    CU, CU2, TE, TE2, GU = '5a5c60', '6e675e', '85817a', '6d6a66', '34363a'
    if cual == 0:
        cap([(-.300, -.268, .200), (-.235, -.222, -.020), (-.165, -.158, -.215)], [.090, .080, .066], TELA, TE, .02)
        cap([(-.190, -.180, -.170), (-.158, -.150, -.235)], [.073, .071], TELA, TE2, .006); cap([(-.150, -.143, -.248), (-.128, -.123, -.292)], [.056, .050], CUERO, CU2, .008)
        cap([(-.140, -.134, -.268), (-.136, -.130, -.276)], [.060, .060], GOMA, GU, .003)
        cap([(-.115, -.112, -.315), (-.080, -.085, -.375), (-.062, -.080, -.420)], [.044, .046, .038], CUERO, CU, .022); cap([(-.090, -.098, -.345), (-.040, -.084, -.365)], [.036, .030], CUERO, CU, .02)
        for j in range(4):
            z = -.352 - .0325 * j; cu = (0, .004, .006, .001)[j]; cap([(-.066, -.086 + cu, z), (-.008, -.082 + cu * .3, z - .004), (.046, -.068, z - .006), (.062, -.030, z - .006), (.054, .004 - .004 * (j == 3), z - .004)], [.0195, .0185, .0172, .0160, .0142], CUERO, CU2 if j in (1, 2) else CU, .007)
            cap([(-.060, -.103 + cu, z), (-.036, -.103 + cu, z - .002)], [.0085, .0085], GOMA, GU, .004)
        cap([(-.108, -.098, -.330), (-.086, -.045, -.378), (-.064, -.006, -.418), (-.057, .018, -.456)], [.028, .0235, .0195, .0155], CUERO, CU, .014)
        cap([(-.121, -.125, -.330), (-.088, -.123, -.392)], [.021, .018], GOMA, GU, .006)
    else:
        cap([(.260, -.268, .345), (.185, -.215, .235), (.118, -.172, .150)], [.094, .084, .066], TELA, TE, .02); cap([(.140, -.186, .176), (.112, -.168, .140)], [.073, .069], TELA, TE2, .006)
        cap([(.104, -.162, .130), (.082, -.148, .106)], [.054, .048], CUERO, CU2, .008); cap([(.095, -.156, .118), (.090, -.153, .112)], [.057, .057], GOMA, GU, .003)
        cap([(.066, -.142, .092), (.040, -.112, .068), (.040, -.088, .040)], [.042, .040, .031], CUERO, CU, .022); cap([(.050, -.160, .070), (.046, -.110, .030)], [.030, .028], CUERO, CU, .02)
        cap([(.050, -.080, .040), (.050, -.068, -.012), (.036, -.078, -.046), (.012, -.086, -.054)], [.0195, .0172, .0158, .0135], CUERO, CU, .009)
        for i in range(3):
            y = -.118 - i * .0325; dz = i * .010; cap([(.056, y, .040 + dz), (.051, y, -.004 + dz), (.020, y - .002, -.030 + dz), (-.022, y - .002, -.022 + dz), (-.034, y, .006 + dz)], [.0195, .0182, .0170, .0158, .0140], CUERO, CU2 if i == 1 else CU, .007)
            cap([(.072, y, .036 + dz), (.070, y, .014 + dz)], [.0085, .0085], GOMA, GU, .004)
        cap([(.050, -.090, .084), (.004, -.066, .082), (-.034, -.060, .050), (-.042, -.060, .004)], [.028, .0235, .0190, .0150], CUERO, CU, .012)
    P = np.concatenate([h[0] for h in H]); R = max(h[1].max() for h in H) + .02; lo, hi = P.min(0) - R, P.max(0) + R; n = np.ceil((hi - lo) / paso).astype(int); ax = [lo[i] + np.arange(n[i]) * paso for i in range(3)]; X = np.stack(np.meshgrid(*ax, indexing='ij'), -1).astype(np.float32)
    def sdf(X, separa=False):
        D = None; mejor = np.full(X.shape[:-1], 9., np.float32); ind = np.zeros(X.shape[:-1], np.int16)
        for q, (P, R, capa, t, k) in enumerate(H):
            d = np.full(X.shape[:-1], 9., np.float32)
            for i in range(len(P) - 1):
                a, b = P[i], P[i + 1]; ab = b - a; h = np.clip(((X - a) @ ab) / (ab @ ab), 0, 1); e = np.linalg.norm(X - a - h[..., None] * ab, axis=-1) - (R[i] + (R[i + 1] - R[i]) * h); kk = .004; m = np.clip(.5 + .5 * (d - e) / kk, 0, 1); d = d * (1 - m) + e * m - kk * m * (1 - m)
            if capa == TELA:
                a, b = P[0], P[-1]; u = (b - a) / np.linalg.norm(b - a); s = (X - a) @ u; d = d + .0030 * np.sin(s * 95 + 3 * np.sin(X[..., 0] * 34 + X[..., 1] * 27)) * np.sin(X[..., 1] * 41 + s * 17) + .0014 * np.sin(s * 210 + X[..., 0] * 60)
            w = d < mejor; mejor[w] = d[w]; ind[w] = q
            if D is None: D = d
            else: m = np.clip(.5 + .5 * (D - d) / k, 0, 1); D = D * (1 - m) + d * m - k * m * (1 - m)
        return D, ind
    D, ind = sdf(X); V, F, N, _ = marching_cubes(D, 0, spacing=(paso,) * 3); V = V + lo
    import bpy
    me = bpy.data.meshes.new('m'); me.from_pydata(V.tolist(), [], F.tolist()); o = bpy.data.objects.new('m', me); bpy.context.scene.collection.objects.link(o); md = o.modifiers.new('d', 'DECIMATE'); md.ratio = min(1, 5200 / len(F)); dg = bpy.context.evaluated_depsgraph_get(); me = o.evaluated_get(dg).to_mesh()
    v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', v); v = v.reshape(-1, 3); me.calc_loop_triangles(); f = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get('vertices', f); f = f.reshape(-1, 3)
    e = .0015; g = np.stack([sdf(v + np.eye(3, dtype=np.float32)[i] * e)[0] - sdf(v - np.eye(3, dtype=np.float32)[i] * e)[0] for i in range(3)], 1); g /= np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9); _, iv = sdf(v)
    T = v[f]; nn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); mal = (nn * g[f].mean(1)).sum(1) < 0; f[mal] = f[mal][:, ::-1]
    G2.np += 1; b = G2.k
    for t in f:
        N = g[t].mean(0); a = int(np.abs(N).argmax()); q = np.bincount(iv[t]).argmax(); G2.cara(v[t] * 10, g[t], H[q][3], H[q][2], a * 2 + (N[a] < 0))
    print('mano', cual, len(F), '->', len(f))
if __name__ == '__main__':
    R = {}
    def toma(nombre, fn, *a):
        i = len(G2.f); fn(*a); R[nombre] = (i, len(G2.f))
    toma('nucleo', nucleo); toma('panel', panel); toma('cargador', cargador); toma('corredera', corredera)
    for n in range(3): toma('mira%d' % n, mira, n); toma('boca%d' % n, boca, n); toma('agarre%d' % n, agarre, n)
    toma('izquierda', mano, 0); toma('derecha', mano, 1)
    c = np.concatenate(G2.c); uv = np.concatenate(G2.uv) / 10
    destapa(np.concatenate(G2.v) / 10, np.concatenate(G2.n), G2.f, *R['mira2'])
    np.savez(os.environ['OCASO'] + '/ocaso/fusil.npz', v=np.concatenate(G2.v) / 10, n=np.concatenate(G2.n), uv=uv, c=c, f=np.array(G2.f), eje=np.array(G2.eje), pieza=np.array(G2.pieza), nombres=np.array(list(R)), cortes=np.array(list(R.values())))
    print({k: b - a for k, (a, b) in R.items()})
