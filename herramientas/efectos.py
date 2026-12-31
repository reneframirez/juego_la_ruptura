#!/usr/bin/env python3
"""Genera juego/efectos07/chispa_l.png (2x2): destello, humo, resplandor, polvo. uso: efectos.py <salida>"""
import sys, numpy as np
from PIL import Image, ImageFilter
rs = np.random.RandomState(7); N = 128
y, x = np.mgrid[0:N, 0:N]; u = (x - 63.5) / 64; v = (y - 63.5) / 64; r = np.hypot(u, v); a = np.arctan2(v, u)
def ruido(esc, semilla):
    q = np.random.RandomState(semilla).rand(esc, esc) * 255
    return np.asarray(Image.fromarray(q.astype('uint8')).resize((N, N), Image.BICUBIC)).astype(float) / 255
def celda(rgb, al): return np.dstack([np.clip(np.broadcast_to(np.asarray(c, float), (N, N)), 0, 1) for c in rgb] + [np.clip(al, 0, 1)])
borde = np.clip((1 - r) * 5, 0, 1)
ray = sum(np.exp(-((np.angle(np.exp(1j * (a - t)))) / w) ** 2) * l for t, w, l in zip(np.linspace(-3, 3, 9) + rs.rand(9) * .3, rs.rand(9) * .10 + .06, rs.rand(9) * .5 + .45))
fl = np.clip(np.exp(-(r / .20) ** 2) * 1.5 + ray * np.clip(1 - r / .92, 0, 1) ** 1.5, 0, 1.4) * borde
des = celda([1, .52 + .48 * np.clip(fl, 0, 1), .16 + .75 * np.clip(fl - .3, 0, 1)], fl)
n = .5 * ruido(5, 1) + .3 * ruido(10, 2) + .2 * ruido(22, 3)
hu = np.clip((1 - r * 1.08) * 1.5 + (n - .55) * 1.5, 0, 1) * borde * .85
humo = celda([.62 + .55 * (n - .3)] * 3, hu)
gl = np.clip(np.exp(-(r / .10) ** 2) + .5 * np.exp(-(r / .34) ** 2), 0, 1) * borde
luz = celda([1, .55 + .45 * gl, .2 + .8 * gl ** 2], gl)
n2 = .4 * ruido(9, 5) + .6 * ruido(26, 6)
po = np.clip((n2 - .30 - r * .42) * 5, 0, 1) * borde
pol = celda([.7 + .5 * (n2 - .5)] * 3, po)
o = np.vstack([np.hstack([des, humo]), np.hstack([luz, pol])]); Image.fromarray((o * 255).astype('uint8')).save(sys.argv[1] + '/chispa_l.png')
