import bpy,json,math,os,sys,numpy as np
from mathutils import Matrix,Vector
S=os.environ['OCASO'] + '/'
def limpiar():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def g2b(v): # Godot (x,y,z) -> Blender (x,-z,y)
    v=np.asarray(v,dtype=np.float32).reshape(-1,3); return np.stack([v[:,0],-v[:,2],v[:,1]],1)
def mapa(filtro=None):
    L=json.load(open(S+'ocaso/mapa.json')); B=open(S+'ocaso/mapa.bin','rb').read(); r=[]
    for q in L:
        if filtro and not filtro(q): continue
        o=int(q['pos']); n=q['v']; v=np.frombuffer(B,np.float32,n*3,o).reshape(-1,3); o+=n*12
        c=None
        if q['c']: c=np.frombuffer(B,np.float32,n*4,o).reshape(-1,4); o+=n*16
        u=None
        if q['u']: u=np.frombuffer(B,np.float32,n*2,o).reshape(-1,2); o+=n*8
        i=np.frombuffer(B,np.int32,q['i'],o) if q['i'] else np.arange(n)
        for t in q['t']:
            m=np.array(t[:9]).reshape(3,3); w=v@m+np.array(t[9:])
            r.append((q,w.astype(np.float32),c,u,i.reshape(-1,3)))
    return r
def malla(nombre,v,f,col=None,mat=None):
    me=bpy.data.meshes.new(nombre); me.from_pydata([tuple(x) for x in v],[],[tuple(int(a) for a in x) for x in f]); 
    if col is not None:
        a=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.asarray(col,dtype=np.float32).ravel())
    ob=bpy.data.objects.new(nombre,me); bpy.context.scene.collection.objects.link(ob)
    if mat: me.materials.append(mat)
    return ob
def camara(pos,hacia,fov=75,orto=None):
    c=bpy.data.cameras.new('c'); o=bpy.data.objects.new('c',c); bpy.context.scene.collection.objects.link(o)
    p=Vector(g2b([pos])[0]); h=Vector(g2b([hacia])[0]); o.location=p; o.rotation_euler=(h-p).to_track_quat('-Z','Y').to_euler()
    if orto: c.type='ORTHO'; c.ortho_scale=orto
    else: c.angle=math.radians(fov)
    c.clip_end=2000; bpy.context.scene.camera=o; return o
def rend(salida,w=960,h=540,n=16):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=n; s.cycles.use_denoising=True; s.render.resolution_x=w; s.render.resolution_y=h; s.render.resolution_percentage=100; s.render.filepath=salida; s.render.image_settings.file_format='PNG'; s.cycles.max_bounces=3
    bpy.ops.render.render(write_still=True)
