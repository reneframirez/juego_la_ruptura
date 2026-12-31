"""oclusion de las diez armas en un atlas de 2048 y hoja de vista previa. OCASO=<trabajo> armas_luz.py [vista] -> armas2.npz, armas_ao.png, armas.png"""
import bpy, os, sys, math, numpy as np
S = os.environ['OCASO'] + '/'; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from base import limpiar, Vector
from PIL import Image
D = dict(np.load(S + 'ocaso/armas.npz')); v, f, n, c, eje, pz = (D[k] for k in ('v', 'f', 'n', 'c', 'eje', 'pieza')); R = {k: tuple(q) for k, q in zip(D['nombres'], D['cortes'])}; L = 2048; P = v[f]
_, g = np.unique(np.stack([pz, eje], 1), axis=0, return_inverse=True); g = g.ravel(); a = eje >> 1; q = np.where((a == 0)[:, None, None], P[:, :, [2, 1]], np.where((a == 1)[:, None, None], P[:, :, [0, 2]], P[:, :, [0, 1]]))
G = g.max() + 1; lo = np.full((G, 2), 9.); hi = -lo; np.minimum.at(lo, g, q.min(1)); np.maximum.at(hi, g, q.max(1)); m = hi - lo
def reparte(d):
    b = np.ceil(np.maximum(m * d, .5) + 3).astype(int); o = np.lexsort((-b[:, 0], -b[:, 1])); pos = np.zeros((G, 2), int); x, y, al = 4, 0, 0
    for i in o:
        if x + b[i, 0] > L: x = 0; y += al; al = 0
        pos[i] = x, y; x += b[i, 0]; al = max(al, b[i, 1])
    return pos, b, y + al
e0, e1 = 50, 2000
for _ in range(12):
    e = (e0 + e1) / 2; e0, e1 = (e, e1) if m.max() * e < L - 6 and reparte(e)[2] <= L else (e0, e)
pos, b, al = reparte(e0); print('texeles/m', round(e0), 'alto', al); u = pos[g][:, None] + 1.5 + (q - lo[g][:, None]) / np.maximum(m[g][:, None], 1e-6) * (b[g][:, None] - 3); uv2 = np.zeros((len(v), 2), np.float32); uv2[f.ravel()] = (u / L).reshape(-1, 2); D['uv2'] = uv2
limpiar(); sc = bpy.context.scene; img = bpy.data.images.new('ao', L, L, float_buffer=True); O = {}
mt = bpy.data.materials.new('m'); mt.use_nodes = True; nt = mt.node_tree; t = nt.nodes.new('ShaderNodeTexImage'); t.image = img; nt.nodes.active = t; bs = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'); at = nt.nodes.new('ShaderNodeAttribute'); at.attribute_name = 'Col'; nt.links.new(at.outputs['Color'], bs.inputs['Base Color']); bs.inputs['Roughness'].default_value = .42; bs.inputs['Metallic'].default_value = .35
for k, (i, j) in R.items():
    w = int(k[1:].split('_')[0]); F = f[i:j].ravel(); d = np.array([(w % 3) * 2.6, 0, 0]) if 0 else np.array([w * 3., 0, 0]); V = v[F] + d; me = bpy.data.meshes.new(k); me.from_pydata(np.stack([V[:, 0], -V[:, 2], V[:, 1]], 1).tolist(), [], np.arange(len(F)).reshape(-1, 3).tolist()); N = n[F]; me.normals_split_custom_set_from_vertices(np.stack([N[:, 0], -N[:, 2], N[:, 1]], 1).tolist())
    l = me.uv_layers.new(name='ao'); w2 = uv2[F].copy(); w2[:, 1] = 1 - w2[:, 1]; l.data.foreach_set('uv', w2.ravel()); at = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); at.data.foreach_set('color', np.c_[c[F][:, :3], np.ones(len(F))].astype(np.float32).ravel()); me.materials.append(mt); o = bpy.data.objects.new(k, me); sc.collection.objects.link(o); O[k] = o; o.select_set(True)
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.light_settings.distance = .16; sc.render.engine = 'CYCLES'; sc.cycles.samples = 24
bpy.context.view_layer.objects.active = O['a0_nucleo']; bpy.ops.object.bake(type='AO', margin=3); A = np.empty(L * L * 4, np.float32); img.pixels.foreach_get(A); A = A.reshape(L, L, 4)[::-1, :, 0].copy(); A[:4, :4] = 1; Image.fromarray((np.clip(A, 0, 1) * 255).astype(np.uint8)).save(S + 'ocaso/armas_ao.png'); np.savez(S + 'ocaso/armas2.npz', **D)
if 'vista' not in sys.argv: sys.exit()
w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .64, .7, 1); l = bpy.data.lights.new('s', 'SUN'); l.energy = 3.2; l.color = (1, .86, .7); s = bpy.data.objects.new('s', l); sc.collection.objects.link(s); s.rotation_euler = (.6, -.75, .3)
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.clip_start = .01; sc.render.resolution_x, sc.render.resolution_y = 640, 300; sc.cycles.samples = 10; sc.cycles.use_denoising = True; W = sorted({int(k[1:].split('_')[0]) for k in R}); hoja = Image.new('RGB', (1290, 305 * 5))
for i, w_ in enumerate(W):
    largo = .8 if w_ in (0, 8) else 1.75; ce = np.array([w_ * 3., -.05, -.12 if w_ in (0, 8) else -.40]); p = ce + np.array([-1.5, .55, .75]) * (largo * .72); b_ = lambda z: Vector((z[0], -z[2], z[1])); co.location = b_(p); co.rotation_euler = (b_(ce) - b_(p)).to_track_quat('-Z', 'Y').to_euler(); cam.angle = math.radians(46); sc.render.filepath = S + 'ocaso/v.png'; bpy.ops.render.render(write_still=True); hoja.paste(Image.open(S + 'ocaso/v.png').convert('RGB'), (i % 2 * 645, i // 2 * 305))
hoja.save(S + 'ocaso/armas.png')
