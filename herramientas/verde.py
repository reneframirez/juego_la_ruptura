# Genera juego/verde/ desde recursos CC0 de Poly Haven.
# uso: verde.py <capturas de plantas> <texturas> <salida>
import sys, random, math
import numpy as np
from PIL import Image, ImageFilter, ImageDraw, ImageEnhance, ImageOps
PL, TX, OUT = sys.argv[1:4]
random.seed(7); np.random.seed(7)
def planta(n, top=None):
    im = Image.open(f'{PL}/{n}.png').convert('RGBA'); a = np.array(im).astype(int)
    lum = a[..., :3].max(-1); a[..., 3] = np.where(lum < 34, 0, a[..., 3])      # quita el borde negro de las hojas
    im = Image.fromarray(a.astype('uint8')); b = im.getbbox(); return im.crop(b)
def tinte(im, r, g, b):
    a = np.array(im).astype(float); a[..., 0] *= r; a[..., 1] *= g; a[..., 2] *= b
    return Image.fromarray(np.clip(a, 0, 255).astype('uint8'))
def var(im, seco=0.0):
    k = random.uniform(.8, 1.25)
    return tinte(im, k*(1+seco), k*(1+.35*seco), k*.95)
G = [planta(f'grass_medium_01_{i}') for i in (0, 1, 2, 6, 7)]
S = [planta(f'grass_medium_02_{i}') for i in range(5)]
F = [planta(f'fern_02_{i}') for i in range(4)]
N = [planta(f'nettle_plant_{i}') for i in (0, 1, 2, 4, 5)]
W = [planta(f'weed_plant_02_{i}') for i in range(4)]
D = [planta(f'dandelion_01_{i}') for i in range(3)]
B = [planta(f'shrub_03_{i}') for i in range(4)]
T = [planta(f'shrub_sorrel_01_{i}') for i in (1, 3, 5, 6)]
def pega(c, im, x, y, h, flip=None, rot=0):                                      # x centro, y base
    w = max(2, int(im.width * h / im.height)); q = im.resize((w, max(2, int(h))), Image.LANCZOS)
    if random.random() < .5: q = ImageOps.mirror(q)
    if rot: q = q.rotate(rot, expand=True, resample=Image.BICUBIC)
    c.alpha_composite(q, (0, 0)) if False else c.paste(Image.alpha_composite(c.crop((int(x-q.width/2), int(y-q.height), int(x-q.width/2)+q.width, int(y-q.height)+q.height)), q), (int(x-q.width/2), int(y-q.height)))
Z = 512
def celda(): return Image.new('RGBA', (Z*2, Z*2), (0, 0, 0, 0))
def corta(c): return c.crop((Z//2, Z//2, Z//2+Z, Z//2+Z))
base = Z//2 + Z
def fila(c, lista, n, hs, ancho, seco=0.):
    for i in range(n):
        x = Z + random.gauss(0, ancho); x = min(max(x, Z//2+70), Z//2+Z-70)
        pega(c, var(random.choice(lista), seco*random.random()), x, base-random.uniform(0, 8), random.uniform(*hs), rot=random.uniform(-9, 9))
a = celda(); fila(a, S, 8, (300, 440), 95, .5); fila(a, G, 15, (190, 330), 110, .15); fila(a, S, 6, (220, 360), 110, .7)
b = celda(); fila(b, N, 6, (170, 330), 105); fila(b, G, 9, (120, 230), 120, .2); fila(b, D, 3, (120, 190), 90); fila(b, T, 6, (70, 120), 130); fila(b, W, 4, (60, 100), 110)
c = celda(); fila(c, B, 5, (230, 380), 95); fila(c, N, 5, (180, 290), 100); fila(c, F, 6, (120, 210), 70); fila(c, G, 5, (90, 150), 120)
d = celda()                                                                     # hiedra colgante: tallos cabeza abajo
tope = Z//2
for i in range(26):
    x = Z//2 + 40 + (Z-80)*i/25 + random.uniform(-9, 9); largo = random.uniform(.35, .97)*Z*(.75+.25*math.sin(i*1.7)); y = tope
    while y < tope+largo:
        h = random.uniform(80, 130); q = ImageOps.flip(var(random.choice(N)));
        pega(d, q, x+random.uniform(-10, 10), y+h, h, rot=random.uniform(-14, 14)); y += h*.55
atlas = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
for k, q in enumerate((a, b, c, d)): atlas.paste(corta(q), ((k % 2)*Z, (k//2)*Z))
arr = np.array(atlas).astype(float); al = arr[..., 3] / 255
arr[..., :3] = np.clip(arr[..., :3]*1.28, 0, 255); prom = (arr[..., :3]*al[..., None]).sum((0, 1))/al.sum()
arr[..., :3] = np.where(al[..., None] < .02, prom, arr[..., :3]); arr[..., 3] = np.clip(al*1.5, 0, 1)*255
Image.fromarray(arr.astype('uint8')).save(f'{OUT}/matas.png')
# Hiedra repetible para muros, con altura en alfa
H = 512; col = np.zeros((H, H, 3)); alt = np.zeros((H, H)); hojas = []
for im in N + W[:3]:
    w, h = im.size; hojas.append(im.crop((0, int(h*.05), w, int(h*.6))))
for i in range(620):
    q = var(random.choice(hojas)); s = random.uniform(56, 104); q = q.resize((int(s), max(4, int(s*q.height/q.width)))).rotate(random.uniform(150, 210), expand=True)
    qa = np.array(q).astype(float); x0, y0 = random.randrange(H), random.randrange(H); niv = .35+.65*i/620
    ys = (np.arange(qa.shape[0])+y0) % H; xs = (np.arange(qa.shape[1])+x0) % H; ix = np.ix_(ys, xs); m = qa[..., 3:]/255
    col[ix] = col[ix]*(1-m)*(1-.0) + qa[..., :3]*m*(.55+.6*niv); alt[ix] = np.where(m[..., 0] > .5, niv, alt[ix])
Image.fromarray(np.dstack([np.clip(col*1.12, 0, 255), alt*255]).astype('uint8')).save(f'{OUT}/hiedra.png')
# Suelos
def tex(n, f, sat=1., br=1., sz=1024):
    im = Image.open(f'{TX}/{n}.jpg').convert('RGB').resize((sz, sz), Image.LANCZOS)
    ImageEnhance.Brightness(ImageEnhance.Color(im).enhance(sat)).enhance(br).save(f'{OUT}/{f}.jpg', quality=88)
tex('brown_mud_leaves_01', 'trebol', .92, 1.05); tex('cracked_concrete', 'grietas', .8, 1.); tex('leaves_forest_ground', 'hojarasca', .85, .92); tex('rusty_metal_02', 'oxido', .85, 1., 512); tex('worn_mossy_plasterwall', 'humedad', 1.1, 1., 512)
# Horizonte: torres vacias, rotas y cubiertas de verde. R luz, G verde, A silueta
W0, H0 = 2048, 256; lz = np.zeros((H0, W0)); vd = np.zeros((H0, W0)); si = np.zeros((H0, W0))
def torre(x, w, h, luz, inc=0., roto=.3):
    hueco = np.random.rand(200, 64) < .16
    borde = np.cumsum(np.random.randn(w))*2.2*roto; borde -= borde.min()
    esc = [random.random() for _ in range(3)]
    for i in range(w):
        corte = borde[i] + (h*.13 if i < w*.3*esc[0] else 0)
        t = max(4, int(h-corte))
        for y in range(t):
            xx = int(x+i+inc*y) % W0; yy = H0-1-y
            v = luz*(1.0 if i < w*.62 else .62)
            f, cc = (y//5) % 200, (i//4) % 64
            if y % 5 in (1, 2, 3) and i % 4 in (1, 2) and y < t-5: v *= .38 if not hueco[f, cc] else .12
            hue = math.exp(-(t-y)/6.)*.8 + math.exp(-y/22.)*.9 + .5*max(0, math.sin(i*.9+x)*math.sin(i*.31+x*.7))*(1-y/t)**.5
            lz[yy, xx] = v; vd[yy, xx] = min(1, hue); si[yy, xx] = 1
for capa, (n, h0, h1, l) in enumerate([(46, 50, 120, .82), (30, 60, 165, .64), (24, 30, 95, .46)]):
    for i in range(n):
        cen = random.gauss(.0, .16) if capa < 2 else random.uniform(-.5, .5); cen += random.choice((.18, .62))
        w = random.randrange(20, 48); torre(int(cen*W0), w, random.uniform(h0, h1)*(1.0 if random.random() < .8 else 1.2), l, random.choice((0, 0, 0, 0, 0, .1, -.12)), random.uniform(.1, .6))
im = Image.fromarray((np.dstack([lz, vd, np.zeros_like(lz), si])*255).astype('uint8')); im.save(f'{OUT}/ruinas.png')
