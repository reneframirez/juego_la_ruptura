import os
"""Reparte la carta de luz (UV2) y hornea sol y rebotes con Cycles. uso: luz.py carta | luz.py sol|todo <muestras>"""
import sys, numpy as np, math, time
S = os.environ['OCASO'] + '/'; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); LADO = 4096 >> int(sys.argv[3] if len(sys.argv) > 3 else 0)
SOL = np.array([.52, .454, -.72]); SOL /= np.linalg.norm(SOL)
def carta():
    D = dict(np.load(S + 'ocaso/obra.npz')); v, f, n, eje, pz, c = D['v'], D['f'], D['n'], D['eje'], D['pieza'], D['c']; T = len(f); P = v[f]; cen = P.mean(1)
    em = c[f[:, 0], 3] > .95; viejo = pz >= 10 ** 6; N = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    k = np.stack([pz, eje, np.where(viejo, np.round(N[:, 0] * 6), 0), np.where(viejo, np.round(N[:, 1] * 6), 0), np.where(viejo, np.round(N[:, 2] * 6), 0), np.where(viejo, np.round((N * P[:, 0]).sum(1) / .25), 0)], 1).astype(np.int64)
    _, g = np.unique(k, axis=0, return_inverse=True); g = g.ravel(); G = g.max() + 1
    a = eje >> 1; q = np.where((a == 0)[:, None, None], P[:, :, [2, 1]], np.where((a == 1)[:, None, None], P[:, :, [0, 2]], P[:, :, [0, 1]]))
    lo = np.full((G, 2), 1e9); hi = -lo; np.minimum.at(lo, g, q.min(1)); np.maximum.at(hi, g, q.max(1)); m = hi - lo
    gc = np.zeros((G, 3)); np.add.at(gc, g, cen); gc /= np.bincount(g, minlength=G)[:, None]; gem = np.zeros(G, bool); gem[g[em]] = True
    juego = (np.abs(gc[:, 0]) < 92) & (np.abs(gc[:, 2]) < 47) & (gc[:, 1] > -6) & (gc[:, 1] < 13.5)
    def reparte(esc):
        d = np.where(juego, 7., np.where(np.abs(gc[:, 0]) + np.abs(gc[:, 2]) < 175, 2.0, .9)) * esc; t = np.maximum(m * d[:, None], .01); t = np.minimum(t, 1000); b = (np.ceil((t + 2) / 4) * 4).astype(int); b[gem] = 0
        orden = np.lexsort((-b[:, 0], -b[:, 1])); pos = np.zeros((G, 2), int); x = y = alto = 0; y = 0; x = 4; alto = 0
        for i in orden:
            if gem[i]: continue
            w, h = b[i]
            if x + w > LADO: x = 0; y += alto; alto = 0
            pos[i] = (x, y); x += w; alto = max(alto, h)
        return pos, t, b, y + alto
    e0, e1 = .3, 2.5
    for _ in range(9):
        e = (e0 + e1) / 2; al = reparte(e)[3]
        if al <= LADO: e0 = e
        else: e1 = e
    pos, t, b, al = reparte(e0); print('cartas', G, 'escala', round(e0, 3), 'alto', al, 'texeles/m', round(7 * e0, 1))
    uv2 = np.zeros((len(v), 2), np.float32); r = (q - lo[g][:, None]) / np.maximum(m[g][:, None], 1e-6)
    # el contenido va de 1 a bloque-1, estirado para usar todo el bloque
    u = pos[g][:, None] + 1 + r * (b[g][:, None] - 2); u[gem[g]] = 2.; uv2[f.ravel()] = (u / LADO).reshape(-1, 2); D['uv2'] = uv2; np.savez(S + 'ocaso/obra2.npz', **D)
def hornea(que, n):
    from base import bpy, g2b, limpiar, Vector
    limpiar(); D = np.load(S + 'ocaso/obra2.npz'); v, f, c, nn, uv2 = D['v'], D['f'], D['c'], D['n'], D['uv2']; sc = bpy.context.scene
    capa = np.round(c[f[:, 0], 3] * 15).astype(int); me = bpy.data.meshes.new('o'); me.vertices.add(len(v)); me.vertices.foreach_set('co', g2b(v).ravel()); me.loops.add(len(f) * 3); me.loops.foreach_set('vertex_index', f.ravel().astype(np.int32)); me.polygons.add(len(f)); me.polygons.foreach_set('loop_start', np.arange(len(f), dtype=np.int32) * 3)
    me.update(); a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', c.astype(np.float32).ravel()); me.uv_layers.new(name='luz'); me.uv_layers['luz'].data.foreach_set('uv', (uv2[f.ravel()] * [1, -1] + [0, 1]).astype(np.float32).ravel())
    me.normals_split_custom_set_from_vertices(g2b(nn).tolist())
    o = bpy.data.objects.new('o', me); sc.collection.objects.link(o); img = bpy.data.images.new('b', LADO, LADO, float_buffer=True, alpha=False)
    def mat(emite):
        m = bpy.data.materials.new('m'); nt = m.node_tree; nt.nodes.clear(); s = nt.nodes.new('ShaderNodeOutputMaterial'); at = nt.nodes.new('ShaderNodeAttribute'); at.attribute_name = 'Col'
        b = nt.nodes.new('ShaderNodeEmission' if emite else 'ShaderNodeBsdfDiffuse'); nt.links.new(at.outputs['Color'], b.inputs['Color']); nt.links.new(b.outputs[0], s.inputs['Surface'])
        if emite: b.inputs['Strength'].default_value = 15. if que == 'todo' else 0.
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = img; nt.nodes.active = t; return m
    me.materials.append(mat(False)); me.materials.append(mat(True)); me.polygons.foreach_set('material_index', (capa == 15).astype(np.int32))
    w = bpy.data.worlds.new('w'); sc.world = w
    if que == 'todo':
        h = np.load(S + 'ocaso/cielo_hdr.npy'); ci = bpy.data.images.new('c', h.shape[1], h.shape[0], float_buffer=True); az = np.ones((*h.shape[:2], 4), np.float32); az[..., :3] = h; ci.pixels.foreach_set(az[::-1].ravel()); ci.update()
        nt = w.node_tree; e = nt.nodes.new('ShaderNodeTexEnvironment'); e.image = ci; mp = nt.nodes.new('ShaderNodeMapping'); tc = nt.nodes.new('ShaderNodeTexCoord'); mp.inputs['Rotation'].default_value[2] = math.pi / 2  # tex.x=.5+atan2(x,-z)/2pi en Godot
        nt.links.new(tc.outputs['Generated'], mp.inputs['Vector']); nt.links.new(mp.outputs['Vector'], e.inputs['Vector']); nt.links.new(e.outputs['Color'], nt.nodes['Background'].inputs['Color']); nt.nodes['Background'].inputs['Strength'].default_value = 1.15
    else: w.node_tree.nodes['Background'].inputs['Strength'].default_value = 0
    l = bpy.data.lights.new('s', 'SUN'); l.energy = math.pi; l.angle = math.radians(1.2); l.color = (1, .69, .45) if que == 'todo' else (1, 1, 1); l.energy *= 2.1 if que == 'todo' else 1; q = bpy.data.objects.new('s', l); sc.collection.objects.link(q)
    q.rotation_euler = Vector((SOL[0], -SOL[2], SOL[1])).to_track_quat('Z', 'Y').to_euler()
    sc.render.engine = 'CYCLES'; sc.cycles.samples = n; sc.cycles.max_bounces = 4 if que == 'todo' else 0; sc.cycles.diffuse_bounces = sc.cycles.max_bounces; sc.cycles.use_adaptive_sampling = que == 'todo'; sc.cycles.adaptive_threshold = .06; sc.cycles.sample_clamp_indirect = 4; sc.render.threads_mode = 'FIXED'; sc.render.threads = 4
    bpy.context.view_layer.objects.active = o; o.select_set(True); sc.render.bake.margin = 2; t0 = time.time()
    bpy.ops.object.bake(type='DIFFUSE', pass_filter={'DIRECT', 'INDIRECT'} if que == 'todo' else {'DIRECT'}, margin=2)
    a = np.empty(LADO * LADO * 4, np.float32); img.pixels.foreach_get(a); np.save(S + 'ocaso/luz_%s.npy' % que, a.reshape(LADO, LADO, 4)[::-1, :, :3].astype(np.float16)); print(que, 'horneado', round(time.time() - t0), 's media', a.reshape(-1, 4)[:, :3].mean(0))
if __name__ == '__main__': carta() if sys.argv[1] == 'carta' else hornea(sys.argv[1], int(sys.argv[2]))
