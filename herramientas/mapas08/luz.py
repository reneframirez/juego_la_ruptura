import os
"""Carta de luz (UV2) y horneado con Cycles de los mapas 1 a 6. uso: OCASO=<trabajo>/m<n> luz.py carta | luz.py sol|todo <muestras> [n: lado/2^n]"""
import sys, json, numpy as np, math, time
S = os.environ['OCASO'] + '/'; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); LADO = 3072 >> int(sys.argv[3] if len(sys.argv) > 3 else 0)
C = json.load(open(S + 'conf.json')); LADO = LADO * C.get('lado', 3072) // 3072; SOL = np.array(C['sol'])
def carta():
    D = dict(np.load(S + 'ocaso/obra.npz')); v, f, n, eje, pz, c = D['v'], D['f'], D['n'], D['eje'], D['pieza'], D['c']; T = len(f); P = v[f]; cen = P.mean(1)
    em = c[f[:, 0], 3] > .95; viejo = pz >= 10 ** 6; N = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    k = np.stack([pz, eje, np.where(viejo, np.round(N[:, 0] * 6), 0), np.where(viejo, np.round(N[:, 1] * 6), 0), np.where(viejo, np.round(N[:, 2] * 6), 0), np.where(viejo, np.round((N * P[:, 0]).sum(1) / .25), 0)], 1).astype(np.int64)
    _, g = np.unique(k, axis=0, return_inverse=True); g = g.ravel(); G = g.max() + 1
    a = eje >> 1; q = np.where((a == 0)[:, None, None], P[:, :, [2, 1]], np.where((a == 1)[:, None, None], P[:, :, [0, 2]], P[:, :, [0, 1]]))
    lo = np.full((G, 2), 1e9); hi = -lo; np.minimum.at(lo, g, q.min(1)); np.maximum.at(hi, g, q.max(1)); m = hi - lo
    gc = np.zeros((G, 3)); np.add.at(gc, g, cen); gc /= np.bincount(g, minlength=G)[:, None]; gem = np.zeros(G, bool); gem[g[em]] = True
    juego = (np.abs(gc[:, 0]) < C['w'] + 4) & (np.abs(gc[:, 2]) < C['h'] + 4) & (gc[:, 1] > -6) & (gc[:, 1] < 13.5)
    def reparte(esc):
        d = np.where(juego, 7., np.where((np.abs(gc[:, 0]) < C['w'] + 30) & (np.abs(gc[:, 2]) < C['h'] + 30), 2.0, .9)) * esc; t = np.maximum(m * d[:, None], .01); t = np.minimum(t, 1000); b = (np.ceil((t + 2) / 4) * 4).astype(int); b[gem] = 0
        orden = np.lexsort((-b[:, 0], -b[:, 1])); pos = np.zeros((G, 2), int); x = y = alto = 0; y = 0; x = 4; alto = 0
        for i in orden:
            if gem[i]: continue
            w, h = b[i]
            if x + w > LADO: x = 0; y += alto; alto = 0
            pos[i] = (x, y); x += w; alto = max(alto, h)
        return pos, t, b, y + alto
    e0, e1 = .1, 2.5
    for _ in range(9):
        e = (e0 + e1) / 2; al = reparte(e)[3]
        if al <= LADO: e0 = e
        else: e1 = e
    pos, t, b, al = reparte(e0); print('cartas', G, 'escala', round(e0, 3), 'alto', al, 'texeles/m', round(7 * e0, 1))
    uv2 = np.zeros((len(v), 2), np.float32); r = (q - lo[g][:, None]) / np.maximum(m[g][:, None], 1e-6)
    # el contenido va de 1 a bloque-1, estirado para usar todo el bloque
    u = pos[g][:, None] + 1 + r * (b[g][:, None] - 2); u[gem[g]] = 2.; uv2[f.ravel()] = (u / LADO).reshape(-1, 2); D['uv2'] = uv2; np.savez(S + 'ocaso/obra2.npz', **D)
    B = np.zeros((LADO, LADO), np.int32)     # que carta ocupa cada texel, para limpiar el ruido sin mezclar cartas
    for i in np.flatnonzero(~gem): B[pos[i, 1]:pos[i, 1] + b[i, 1], pos[i, 0]:pos[i, 0] + b[i, 0]] = i + 1
    np.save(S + 'ocaso/bloques.npy', B)
def sombra(v, f, c, n, uv2, emi):
    """copas y troncos que no estan en la malla (tienen su propio dibujo) pero si dan sombra"""
    if not C.get('arboles'): return v, f, c, n, uv2, emi
    r = np.random.default_rng(4); V, F = [], []; k = len(v)
    for x, z, al, an in C['arboles']:
        for h0, h1, r0 in ((0, .3, .22), (.16, .5, .30 * an + 1.5), (.35, .72, .24 * an + 1.15), (.55, 1., .16 * an + .75)):
            m = 5 if h0 == 0 else 9; t = r.uniform(0, 6)
            for i in range(m):
                if h0 and r.random() < .33: continue
                a, b = t + i * 6.2832 / m, t + (i + 1) * 6.2832 / m; V += [(x + r0 * math.cos(a), al * h0, z + r0 * math.sin(a)), (x + r0 * math.cos(b), al * h0, z + r0 * math.sin(b)), (x, al * h1, z)]; F.append((k, k + 1, k + 2)); k += 3
    m = len(V); print('sombra de arboles', len(F)); return np.concatenate([v, np.array(V, np.float32)]), np.concatenate([f, np.array(F)]), np.concatenate([c, np.tile([.05, .07, .03, 0], (m, 1))]), np.concatenate([n, np.tile([0, 1, 0], (m, 1))]), np.concatenate([uv2, np.full((m, 2), 1.5 / LADO)]), np.concatenate([emi, np.zeros((len(F), 3))])
def hornea(que, n):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../ocaso08'); from base import bpy, g2b, limpiar, Vector
    if que == 'sol' and not C['fuerza']: np.save(S + 'ocaso/luz_sol.npy', np.zeros((LADO, LADO, 3), np.float16)); return
    limpiar(); D = np.load(S + 'ocaso/obra2.npz'); v, f, c, nn, uv2, emi = D['v'], D['f'], D['c'].copy(), D['n'], D['uv2'], D['emi']; c[c[:, 3] > .95, :3] *= .3; v, f, c, nn, uv2, emi = sombra(v, f, c, nn, uv2, emi); sc = bpy.context.scene
    me = bpy.data.meshes.new('o'); me.vertices.add(len(v)); me.vertices.foreach_set('co', g2b(v).ravel()); me.loops.add(len(f) * 3); me.loops.foreach_set('vertex_index', f.ravel().astype(np.int32)); me.polygons.add(len(f)); me.polygons.foreach_set('loop_start', np.arange(len(f), dtype=np.int32) * 3)
    me.update(); a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', c.astype(np.float32).ravel()); me.uv_layers.new(name='luz'); me.uv_layers['luz'].data.foreach_set('uv', (uv2[f.ravel()] * [1, -1] + [0, 1]).astype(np.float32).ravel())
    a = me.color_attributes.new('Emi', 'FLOAT_COLOR', 'CORNER'); a.data.foreach_set('color', np.repeat(np.c_[emi, np.ones(len(emi))], 3, 0).astype(np.float32).ravel())
    me.normals_split_custom_set_from_vertices(g2b(nn).tolist())
    o = bpy.data.objects.new('o', me); sc.collection.objects.link(o); img = bpy.data.images.new('b', LADO, LADO, float_buffer=True, alpha=False)
    m = bpy.data.materials.new('m'); nt = m.node_tree; nt.nodes.clear(); N = lambda t, **k: nt.nodes.new(t); s = N('ShaderNodeOutputMaterial'); at = N('ShaderNodeAttribute'); at.attribute_name = 'Col'; ae = N('ShaderNodeAttribute'); ae.attribute_name = 'Emi'
    b = N('ShaderNodeBsdfDiffuse'); e = e_neon = N('ShaderNodeEmission'); q = N('ShaderNodeAddShader'); nt.links.new(at.outputs['Color'], b.inputs['Color']); nt.links.new(ae.outputs['Color'], e.inputs['Color']); e.inputs['Strength'].default_value = C['neon'] if que == 'todo' else 0.
    nt.links.new(b.outputs[0], q.inputs[0]); nt.links.new(e.outputs[0], q.inputs[1]); nt.links.new(q.outputs[0], s.inputs['Surface']); t = N('ShaderNodeTexImage'); t.image = img; nt.nodes.active = t; me.materials.append(m)
    w = bpy.data.worlds.new('w'); sc.world = w
    if que == 'todo' and C['cielo'] and not C['hdr']: w.node_tree.nodes['Background'].inputs['Color'].default_value = (.5, .85, 1, 1); w.node_tree.nodes['Background'].inputs['Strength'].default_value = C['cielo']
    elif que == 'todo' and C['cielo']:
        h = np.load(S + 'ocaso/cielo_hdr.npy'); ci = bpy.data.images.new('c', h.shape[1], h.shape[0], float_buffer=True); az = np.ones((*h.shape[:2], 4), np.float32); az[..., :3] = h; ci.pixels.foreach_set(az[::-1].ravel()); ci.update()
        nt = w.node_tree; e = nt.nodes.new('ShaderNodeTexEnvironment'); e.image = ci; mp = nt.nodes.new('ShaderNodeMapping'); tc = nt.nodes.new('ShaderNodeTexCoord'); mp.inputs['Rotation'].default_value[2] = math.pi / 2  # tex.x=.5+atan2(x,-z)/2pi en Godot
        nt.links.new(tc.outputs['Generated'], mp.inputs['Vector']); nt.links.new(mp.outputs['Vector'], e.inputs['Vector']); nt.links.new(e.outputs['Color'], nt.nodes['Background'].inputs['Color']); nt.nodes['Background'].inputs['Strength'].default_value = C['cielo']
    else: w.node_tree.nodes['Background'].inputs['Strength'].default_value = 0
    l = bpy.data.lights.new('s', 'SUN'); l.energy = math.pi; l.angle = math.radians(1.2); l.color = C['color'] if que == 'todo' else (1, 1, 1); l.energy *= C['fuerza'] if que == 'todo' else 1; q = bpy.data.objects.new('s', l); sc.collection.objects.link(q)
    q.rotation_euler = Vector((SOL[0], -SOL[2], SOL[1])).to_track_quat('Z', 'Y').to_euler()
    if que == 'todo':
        for x, y, z, lx, lz, co, L in C.get('luces', []):   # luminarias: rectangulos que miran hacia abajo
            for k in range(max(1, round(lx / 14))):
                n0 = max(1, round(lx / 14)); a = bpy.data.lights.new('a', 'AREA'); a.shape = 'RECTANGLE'; a.size = lx / n0 * .8; a.size_y = lz; a.color = co; a.energy = L * math.pi * a.size * lz; b = bpy.data.objects.new('a', a); b.location = (x - lx / 2 + (k + .5) * lx / n0, -z, y); sc.collection.objects.link(b)
    sc.render.engine = 'CYCLES'; sc.cycles.samples = n; sc.cycles.max_bounces = 4 if que == 'todo' else 0; sc.cycles.diffuse_bounces = sc.cycles.max_bounces; sc.cycles.use_adaptive_sampling = que == 'todo'; sc.cycles.adaptive_threshold = .06; sc.cycles.sample_clamp_indirect = 4; sc.render.threads_mode = 'FIXED'; sc.render.threads = 4
    bpy.context.view_layer.objects.active = o; o.select_set(True); sc.render.bake.margin = 2; t0 = time.time()
    leer = lambda: (img.pixels.foreach_get(a), a.reshape(LADO, LADO, 4)[::-1, :, :3].copy())[1]
    a = np.empty(LADO * LADO * 4, np.float32); suma = 0
    pasadas = [('luces', n * 3), ('neon', n * 5)] if que == 'todo' and C.get('luces') else [('', n)]     # con muchas luminarias se hornean aparte del neon: juntas se reparten las muestras y sale ruido
    fuerza = e_neon.inputs['Strength'].default_value; bg = w.node_tree.nodes['Background'].inputs['Strength']; f0 = bg.default_value
    for paso, mu in pasadas:
        sc.cycles.samples = mu
        if paso: sc.cycles.use_adaptive_sampling = False; sc.cycles.sample_clamp_indirect = 6.; sc.cycles.sample_clamp_direct = 12.
        e_neon.inputs['Strength'].default_value = 0 if paso == 'luces' else fuerza; bg.default_value = 0 if paso == 'neon' else f0
        for q in sc.objects:
            if q.type == 'LIGHT' and paso: q.hide_render = paso == 'neon'
        bpy.ops.object.bake(type='DIFFUSE', pass_filter={'DIRECT', 'INDIRECT'} if que == 'todo' else {'DIRECT'}, margin=2); suma = suma + leer()
    a = np.concatenate([suma, np.ones((LADO, LADO, 1), np.float32)], 2)[::-1].ravel(); np.save(S + 'ocaso/luz_%s.npy' % que, a.reshape(LADO, LADO, 4)[::-1, :, :3].astype(np.float16)); print(que, 'horneado', round(time.time() - t0), 's media', a.reshape(-1, 4)[:, :3].mean(0))
if __name__ == '__main__': carta() if sys.argv[1] == 'carta' else hornea(sys.argv[1], int(sys.argv[2]))
