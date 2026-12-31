"""Cielo de cada mapa: foto CC0 de Poly Haven + sierras o ciudad pintadas con bruma. uso: OCASO=<trabajo>/m<n> HDRS=<carpeta> cielos.py"""
import bpy, json, os, numpy as np
from PIL import Image
S = os.environ['OCASO'] + '/'; C = json.load(open(S + 'conf.json')); M = C['mapa']
SOL = np.array(C['sol']); AZ = np.arctan2(SOL[0], -SOL[2]); EL = np.degrees(np.arcsin(SOL[1]))
im = bpy.data.images.load(os.environ['HDRS'] + '/' + C['hdr'] + '_4k.hdr'); w, h = im.size
H = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(H); H = H.reshape(h, w, 4)[::-1, :, :3]
lu = H[:h // 2].mean(2); y, x = np.unravel_index(lu.argmax(), lu.shape); u0 = (x + .5) / w; print('sol de la foto u', round(u0, 3), 'alto', round(90 - 180 * y / h, 1), 'mediana', np.median(lu).round(3))
H /= np.median(lu); W, A = 4096, 1024; paso = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((x - a) / (b - a), 0, 1))
def muestra(u, el):
    X = (u % 1) * w - .5; Y = np.clip((90 - el) / 180 * h - .5, 0, h - 2); x0 = np.floor(X).astype(int); y0 = np.floor(Y).astype(int); fx = (X - x0)[..., None]; fy = (Y - y0)[..., None]
    return (H[y0, x0 % w] * (1 - fx) + H[y0, (x0 + 1) % w] * fx) * (1 - fy) + (H[y0 + 1, x0 % w] * (1 - fx) + H[y0 + 1, (x0 + 1) % w] * fx) * fy
def panel(W, el):
    az = (np.arange(W) + .5) / W * 2 * np.pi - np.pi; d = (az - AZ + np.pi) % (2 * np.pi) - np.pi; u = (u0 + d / (2 * np.pi)) % 1; return muestra(np.tile(u, (len(el), 1)), np.maximum(np.tile(el[:, None], (1, W)), 0) * .985 + 1.4), az
#      exposicion, saturacion, tinte, contraste, bruma(lineal), luz horneada
P = {1: (.30, .62, (1.04, .98, .94), .55, (.36, .31, .27), .62), 3: (.34, .85, (1.05, .99, .92), .45, (.50, .42, .33), .60), 4: (.045, 1.15, (.95, .62, 1.25), .3, (.055, .035, .085), .5), 5: (.30, .60, (1.03, 1., .93), .45, (.42, .42, .37), .62), 6: (.30, .92, (1.0, 1.0, 1.0), .5, (.44, .50, .56), .62), 8: (.30, 1.25, (.84, 1.03, 1.06), .35, (.42, .47, .44), .62)}[M]
el = 90 - (np.arange(512) + .5) / 512 * 180; hdr, _ = panel(1024, el); lum = hdr.mean(2, keepdims=True); hdr = hdr * np.minimum(1, 3.5 / np.maximum(lum, 1e-4)); g = hdr.mean(2, keepdims=True); hdr = (g + (hdr - g) * P[1]) * np.array(P[2]) * P[5]
hdr[el < 0] = np.array(P[4]) * .22; np.save(S + 'ocaso/cielo_hdr.npy', hdr.astype(np.float32)); print('media cielo', hdr[el > 0].mean((0, 1)))
v = (np.arange(A) + .5) / A; dy = np.clip((.9 - v) / .869565, -1, 1); el2 = np.degrees(np.arcsin(dy)); Q, az = panel(W, el2)
Q = Q * P[0]; Q = Q * (2.51 * Q + .03) / (Q * (2.43 * Q + .59) + .14); Q = np.clip(Q, 0, 1); Q = Q * Q * (3 - 2 * Q) * P[3] + Q * (1 - P[3]); g = Q.mean(2, keepdims=True); Q = np.clip((g + (Q - g) * P[1]) * np.array(P[2]), 0, 1)
rn = np.random.default_rng(3 + M)
def cresta(base, alto, f0, oct):
    y = np.zeros(W); a = 1.; t = np.arange(W) / W * 2 * np.pi; s = 0
    for o in range(oct):
        f = f0 * 2 ** o; k = sum(np.cos(t * max(1, round(f * (1 + .31 * j))) + rn.uniform(0, 6.28)) for j in range(3)) / 3; y += a * (1 - np.abs(k)) ** (1.6 if o < 2 else 1); s += a; a *= .42
    y = y / s; return base + alto * (y - y.min()) / (y.max() - y.min())
hor = Q[np.argmin(np.abs(el2 - 6))].copy(); hor = hor.mean(1, keepdims=True) * .35 + hor * .65; k = np.ones(501) / 501; hor = np.stack([np.convolve(np.r_[hor[-250:, i], hor[:, i], hor[:250, i]], k, 'valid') for i in range(3)], 1); E2 = el2[:, None]; bruma = np.array(P[4])
q = 90 - np.degrees(np.arccos(np.clip(np.cos(np.radians(el2))[:, None] * np.cos(az - AZ)[None] * np.cos(np.radians(EL)) + dy[:, None] * SOL[1], -1, 1)))
if M != 4: ds = np.radians(90 - q)[..., None]; Q = Q + np.array(C['color']) * (np.exp(-ds * 38) * 1.2 + np.exp(-ds * 7) * .22) * (.5 if M in (1, 5) else 1)   # resplandor donde brilla el sol horneado
if M == 4:   # ciudad: bloques con ventanas, tres distancias
    Q = Q + np.array([.30, .05, .26]) * np.exp(-np.clip(E2, 0, 90) / 9)[..., None] * .55 + np.array([.02, .10, .16]) * np.exp(-np.clip(E2, 0, 90) / 20)[..., None] * .5
    for i, (n, hmin, hmax, os) in enumerate(((150, 5, 17, .45), (110, 4, 23, .7), (80, 2, 15, .92))):
        y = np.full(W, 1.5); fil = np.zeros((A, W, 3)); x = 0
        while x < W:
            an = int(rn.uniform(.4, 1.5) * W / n); al = hmin + (hmax - hmin) * rn.random() ** 2.4; y[x:x + an] = al; tono = np.array([[.20, .75, .9], [.95, .55, .25], [.9, .2, .5], [.75, .8, .9]][rn.integers(4)])
            if al > 11 and rn.random() < .5: y[x + an // 2 - 1:x + an // 2 + 1] = al + rn.uniform(1, 4)
            px, py = 3 + i, 4 + i; cols = np.arange(x + 2, min(W, x + an) - 2)
            if len(cols) > px:
                on = rn.random((A // py + 1, len(cols) // px + 1)) < (.16 + .16 * rn.random()); Y = np.arange(A); m = on[(Y // py)][:, (cols - cols[0]) // px] & ((Y % py) < py - 2)[:, None] & (((cols - cols[0]) % px) < px - 1)[None]; fil[:, cols] = m[..., None] * tono * rn.uniform(.25, .7)
            x += an
        m = np.clip((y[None] - E2) / .06 + .5, 0, 1)[..., None]; prof = np.clip((y[None] - E2) / 14, 0, 1)[..., None]; base = hor * (1 - os) + np.array([.012, .012, .03]) * os; capa = base[None] * (1 - prof * .3) + bruma * prof * .6 + fil * np.clip((y[None] - E2 - .4) / .3, 0, 1)[..., None] * (.35 + .25 * i); Q = Q * (1 - m) + capa * m
else:
    osc = {8: (.20, .10, .06), 1: (.10, .095, .095), 3: (.17, .13, .10), 5: (.07, .085, .065), 6: (.13, .14, .15)}[M]; filas = {8: ((4, 10, 3, 5, .30), (2, 8, 5, 5, .55), (-1, 5., 7, 6, .80)), 1: ((3, 7.5, 3, 7, .30), (1.4, 5, 4, 7, .55), (-1, 4., 5, 8, .78)), 3: ((4, 9, 3, 7, .28), (1.6, 7, 4, 7, .52), (-1, 4.5, 6, 8, .75)), 5: ((5, 12, 3, 7, .35), (3, 9, 4, 8, .6), (1, 6, 7, 9, .82)), 6: ((2, 5.5, 3, 7, .30), (.5, 4, 4, 7, .55), (-2, 3.5, 6, 8, .8))}[M]
    for i, (b, a, f, o, os) in enumerate(filas):
        y = cresta(b, a, f, o)
        if M == 5 and i == 2: y = y + np.abs(np.sin(np.arange(W) * .37)) * rn.uniform(.2, .9, W // 9 + 1).repeat(9)[:W]   # copas de pinos
        tono = hor * (1 - os) + np.array(osc) * os; m = np.clip((y[None] - E2) / .10 + .5, 0, 1)[..., None]; prof = np.clip((y[None] - E2) / (4.5 + i), 0, 1)[..., None]
        gy = np.convolve(np.r_[y[-20:], y, y[:20]], np.hanning(41) / np.hanning(41).sum(), 'valid'); lad = np.clip(np.gradient(gy) * 30, -1, 1)[None, :, None] * .16 * (1 - prof); capa = tono[None] * (1 + lad) * (1 - prof * .55) + (hor * .55 + bruma * .45)[None] * prof * .55; Q = Q * (1 - m) + capa * m
m = np.clip((1.0 - E2) / 5, 0, 1)[..., None]; Q = Q * (1 - m) + (hor * .3 + bruma * .5) * m
Q = np.clip(Q, 0, 1) ** (1 / 2.2); Image.fromarray(np.clip(Q * 255 + rn.uniform(-.7, .7, Q.shape), 0, 255).astype(np.uint8)).save(S + 'ocaso/cielo.png'); print(M, 'niebla', (Q[np.argmin(np.abs(el2))].mean(0) * 255).round())
