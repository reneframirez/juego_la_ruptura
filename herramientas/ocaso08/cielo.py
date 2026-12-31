import os
"""Cielo del ocaso 0.8: HDRI CC0 the_sky_is_on_fire (Poly Haven) + sierras pintadas con bruma. Salen cielo.npy (HDR, para hornear) y cielo.png"""
import bpy, sys, numpy as np
from PIL import Image
S = os.environ['OCASO'] + '/'; OUT = sys.argv[1]
SOL = np.array([.52, .454, -.72]); SOL /= np.linalg.norm(SOL); AZ = np.arctan2(SOL[0], -SOL[2])  # mismo azimut que Fondo.gdshader
im = bpy.data.images.load(S + 'hdr/the_sky_is_on_fire_4k.hdr'); w, h = im.size
H = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(H); H = H.reshape(h, w, 4)[::-1, :, :3]
u0 = .667  # el sol de la foto
W, A = 4096, 1024
def muestra(u, el):
    X = (u % 1) * w - .5; Y = np.clip((90 - el) / 180 * h - .5, 0, h - 2); x0 = np.floor(X).astype(int); y0 = np.floor(Y).astype(int); fx = (X - x0)[..., None]; fy = (Y - y0)[..., None]
    return (H[y0, x0 % w] * (1 - fx) + H[y0, (x0 + 1) % w] * fx) * (1 - fy) + (H[y0 + 1, x0 % w] * (1 - fx) + H[y0 + 1, (x0 + 1) % w] * fx) * fy
def panel(W, el):  # el (A,) grados mostrados
    az = (np.arange(W) + .5) / W * 2 * np.pi - np.pi  # tex.x=.5+az/2pi
    d = (az - AZ + np.pi) % (2 * np.pi) - np.pi; u = (u0 + d / (2 * np.pi)) % 1
    paso = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((x - a) / (b - a), 0, 1))
    alza = 17 * (1 - paso(.40, .47, u) * (1 - paso(.85, .92, u)))  # donde la foto tiene edificios se toma cielo mas alto
    e = np.maximum(el, 0)[:, None]; e = 1.2 + alza[None] + e * (88 - 1.2 - alza[None]) / 90 * np.where(e < 40, .8 + .2 * e / 40, 1)
    C = muestra(np.tile(u, (len(el), 1)), e); i = np.abs(u - .234) < .012  # farola
    if i.any():
        k = np.clip((u[i] - .222) / .024, 0, 1)[None, :, None]; A = muestra(np.tile(.222 - (u[i] - .222), (len(el), 1)), e[:, i]); B = muestra(np.tile(.246 + (.246 - u[i]), (len(el), 1)), e[:, i]); C[:, i] = A * (1 - k) + B * k
    return C, az
# 1) version HDR equirectangular para hornear (sin disco solar: el sol va como luz aparte)
el = 90 - (np.arange(512) + .5) / 512 * 180; hdr, _ = panel(1024, el); lum = hdr.mean(2, keepdims=True); hdr = hdr * np.minimum(1, 6 / np.maximum(lum, 1e-4))
hdr[el < 0] = np.array([.10, .075, .085]); np.save(S + 'ocaso/cielo_hdr.npy', hdr.astype(np.float32)); print('media cielo', hdr[el > 0].mean((0, 1)))
# 2) imagen visible: v -> dir.y = (.9 - v)/.869565
v = (np.arange(A) + .5) / A; dy = np.clip((.9 - v) / .869565, -1, 1); el2 = np.degrees(np.arcsin(dy)); C, az = panel(W, el2)
C = C * .30; C = C * (2.51 * C + .03) / (C * (2.43 * C + .59) + .14); C = np.clip(C, 0, 1); C = C * C * (3 - 2 * C) * .45 + C * .55
g = C.mean(2, keepdims=True); C = g + (C - g) * 1.25; C = np.clip(C * np.array([1.03, .97, .98]), 0, 1)
C[..., 2] = np.maximum(C[..., 2], .42 * C[..., 0]); C[..., 1] = np.minimum(C[..., 1], C[..., 0] * .5 + C[..., 2] * .5 + .02)  # el amarillo quemado pasa a naranja palido
rn = np.random.default_rng(3)
def cresta(base, alto, f0, oct, afil=1.):
    y = np.zeros(W); a = 1.; t = np.arange(W) / W * 2 * np.pi; s = 0
    for o in range(oct):
        f = f0 * 2 ** o; k = np.zeros(W)
        for j in range(3): k += np.cos(t * max(1, round(f * (1 + .31 * j))) + rn.uniform(0, 6.28))
        k /= 3; y += a * ((1 - np.abs(k)) ** (1.6 if o < 2 else 1) if afil else k); s += a; a *= .42
    y = y / s; y = (y - y.min()) / (y.max() - y.min()); return base + alto * y
hor = C[np.argmin(np.abs(el2 - 7))].copy(); hor = hor.mean(1, keepdims=True) * .35 + hor * .65; k = np.ones(501) / 501; hor = np.stack([np.convolve(np.r_[hor[-250:, i], hor[:, i], hor[:250, i]], k, 'valid') for i in range(3)], 1)
E2 = el2[:, None]; bruma = np.array([.33, .22, .25])
for i, (b, a, f, o, os) in enumerate(((3.2, 7.5, 3, 7, .42), (1.6, 6.2, 4, 7, .62), (-.4, 5.6, 5, 8, .80), (-3, 5., 7, 9, .92))):
    y = cresta(b, a, f, o); tono = hor * (1 - os) + np.array([.085, .062, .09]) * os
    grano = np.interp(np.arange(W * 2) / 2, np.arange(W), y)[:W]
    m = np.clip((y[None] - E2) / .10 + .5, 0, 1)[..., None]; prof = np.clip((y[None] - E2) / (4.5 + i), 0, 1)[..., None]
    gy = np.convolve(np.r_[y[-20:], y, y[:20]], np.hanning(41) / np.hanning(41).sum(), 'valid'); lad = np.clip(np.gradient(gy) * 30, -1, 1)[None, :, None] * .16 * (1 - prof)
    capa = tono[None] * (1 + lad) * (1 - prof * .55) + (hor * .55 + bruma * .45)[None] * prof * .55; C = C * (1 - m) + capa * m
m = np.clip((1.0 - E2) / 5, 0, 1)[..., None]; C = C * (1 - m) + (hor * .3 + bruma * .5) * m
out = np.clip(C, 0, 1) ** (1 / 2.2); out = np.clip(out * 255 + rn.uniform(-.7, .7, out.shape), 0, 255).astype(np.uint8); Image.fromarray(out).save(OUT, quality=93); print('niebla', (C[np.argmin(np.abs(el2 - 0))].mean(0) ** (1 / 2.2) * 255).round())
