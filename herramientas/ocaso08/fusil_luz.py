import os
"""carta de oclusion del fusil (atlas 1024) y de las manos (por vertice); deja fusil2.npz, fusil_ao.png y una vista previa"""
import bpy, sys, math, numpy as np
S = os.environ['OCASO'] + '/'; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from base import limpiar, Vector
from PIL import Image
D = dict(np.load(S + 'ocaso/fusil.npz')); v, f, n, c, eje, pz = (D[k] for k in ('v', 'f', 'n', 'c', 'eje', 'pieza')); R = {k: tuple(q) for k, q in zip(D['nombres'], D['cortes'])}; L = 1024
de = np.empty(len(f), object)
for k, (a, b) in R.items(): de[a:b] = k
mano = np.isin(de, ['izquierda', 'derecha']); P = v[f]; T = len(f)
_, g = np.unique(np.stack([pz, eje], 1), axis=0, return_inverse=True); g = g.ravel(); a = eje >> 1; q = np.where((a == 0)[:, None, None], P[:, :, [2, 1]], np.where((a == 1)[:, None, None], P[:, :, [0, 2]], P[:, :, [0, 1]]))
G = g.max() + 1; lo = np.full((G, 2), 9.); hi = -lo; np.minimum.at(lo, g, q.min(1)); np.maximum.at(hi, g, q.max(1)); m = hi - lo; gm = np.zeros(G, bool); gm[g[mano]] = True
def reparte(d):
    b = np.ceil(np.maximum(m * d, .5) + 3).astype(int); b[gm] = 0; o = np.lexsort((-b[:, 0], -b[:, 1])); pos = np.zeros((G, 2), int); x, y, al = 4, 0, 0
    for i in o:
        if gm[i]: continue
        if x + b[i, 0] > L: x = 0; y += al; al = 0
        pos[i] = x, y; x += b[i, 0]; al = max(al, b[i, 1])
    return pos, b, y + al
e0, e1 = 50, 2000
for _ in range(12):
    e = (e0 + e1) / 2; e0, e1 = (e, e1) if reparte(e)[2] <= L and (m.max() * e < L - 6) else (e0, e)
pos, b, al = reparte(e0); print('texeles/m', e0, 'alto', al); u = pos[g][:, None] + 1.5 + (q - lo[g][:, None]) / np.maximum(m[g][:, None], 1e-6) * (b[g][:, None] - 3); u[mano] = 2; uv2 = np.zeros((len(v), 2), np.float32); uv2[f.ravel()] = (u / L).reshape(-1, 2); D['uv2'] = uv2
limpiar(); sc = bpy.context.scene; img = bpy.data.images.new('ao', L, L, float_buffer=True); img2 = None
def malla(nom, sel, dx=0.):
    F = f[sel]; ids, inv = np.unique(F, return_inverse=True); V = v[ids] + [dx, 0, 0]; V = np.stack([V[:, 0], -V[:, 2], V[:, 1]], 1); N = n[ids]; N = np.stack([N[:, 0], -N[:, 2], N[:, 1]], 1); me = bpy.data.meshes.new(nom); me.from_pydata(V.tolist(), [], inv.reshape(-1, 3).tolist()); me.uv_layers.new(name='l'); me.uv_layers['l'].data.foreach_set('uv', (uv2[F.ravel()] * [1, -1] + [0, 1]).astype(np.float32).ravel()); me.normals_split_custom_set_from_vertices(N.tolist())
    k = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); k.data.foreach_set('color', c[ids].astype(np.float32).ravel()); ao = me.color_attributes.new('AO', 'FLOAT_COLOR', 'POINT'); o = bpy.data.objects.new(nom, me); sc.collection.objects.link(o)
    mt = bpy.data.materials.new(nom); nt = mt.node_tree; t = nt.nodes.new('ShaderNodeTexImage'); t.image = img; nt.nodes.active = t; bs = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'); at = nt.nodes.new('ShaderNodeAttribute'); at.attribute_name = 'Col'; nt.links.new(at.outputs['Color'], bs.inputs['Base Color']); bs.inputs['Roughness'].default_value = .5; bs.inputs['Metallic'].default_value = .3; me.materials.append(mt); return o, ids
base = ['nucleo', 'panel', 'cargador', 'corredera', 'mira1', 'boca0', 'agarre0']; O = {}
for i, k in enumerate(R): O[k] = malla(k, de == k, 0 if k in base or k in ('izquierda', 'derecha') else 5. * (i + 1))
w = bpy.data.worlds.new('w'); sc.world = w; w.light_settings.distance = .16; sc.render.engine = 'CYCLES'; sc.cycles.samples = 48
for k in ('izquierda', 'derecha'): O[k][0].hide_render = True
for k, (o, _) in O.items(): o.select_set(k not in ('izquierda', 'derecha'))
bpy.context.view_layer.objects.active = O['nucleo'][0]; bpy.ops.object.bake(type='AO', margin=3)
A = np.empty(L * L * 4, np.float32); img.pixels.foreach_get(A); A = A.reshape(L, L, 4)[::-1, :, 0].copy(); A[:4, :4] = 1; Image.fromarray((np.clip(A, 0, 1) * 255).astype(np.uint8)).save(S + 'ocaso/fusil_ao.png')
cc = c.copy(); sc.render.bake.target = 'VERTEX_COLORS'
for k in ('izquierda', 'derecha'):
    o, ids = O[k]; o.hide_render = False; [x.select_set(False) for x, _ in O.values()]; o.select_set(True); bpy.context.view_layer.objects.active = o; o.data.color_attributes.active_color = o.data.color_attributes['AO']; bpy.ops.object.bake(type='AO', target='VERTEX_COLORS'); z = np.empty(len(ids) * 4, np.float32); o.data.color_attributes['AO'].data.foreach_get('color', z); z = z.reshape(-1, 4)[:, 0]
    # promedia por posicion
    _, iv = np.unique(np.round(v[ids], 4), axis=0, return_inverse=True); iv = iv.ravel(); z = (np.bincount(iv, z) / np.bincount(iv))[iv]; cc[ids, :3] *= (.25 + .75 * z)[:, None]; print(k, 'ao', z.mean())
D['c'] = cc; np.savez(S + 'ocaso/fusil2.npz', **D)
if 'vista' not in sys.argv: sys.exit()
w.node_tree.nodes['Background'].inputs[0].default_value = (.55, .5, .62, 1); l = bpy.data.lights.new('s', 'SUN'); l.energy = 3.5; l.color = (1, .75, .55); s = bpy.data.objects.new('s', l); sc.collection.objects.link(s); s.rotation_euler = (.8, .5, .3)
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.clip_start = .01; sc.render.resolution_x, sc.render.resolution_y = 960, 540; sc.cycles.samples = 24; sc.cycles.use_denoising = True
for i, (p, h, fv) in enumerate((((-.26, .32, .62), (-.02, -.02, -.5), 60), ((-1.5, .3, .1), (0, -.05, -.25), 50), ((1.3, .25, .5), (0, -.05, -.25), 55))):
    b_ = lambda z: Vector((z[0], -z[2], z[1])); co.location = b_(p); co.rotation_euler = (b_(h) - b_(p)).to_track_quat('-Z', 'Y').to_euler(); cam.angle = math.radians(fv); sc.render.filepath = S + 'ocaso/f%d.png' % i; bpy.ops.render.render(write_still=True)
o = Image.new('RGB', (1930, 1090)); [o.paste(Image.open(S + 'ocaso/f%d.png' % i).convert('RGB'), (i % 2 * 970, i // 2 * 550)) for i in range(3)]; o.paste(Image.open(S + 'ocaso/fusil_ao.png').resize((540, 540)), (1180, 550)); o.save(S + 'ocaso/f.png')
