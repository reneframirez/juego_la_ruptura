"""Luz, cielo y materiales de cada mapa. Se guarda como conf.json en la carpeta de trabajo y lo leen luz.py, sale.py y arma.gd"""
import json, os, sys, numpy as np
SOL = [-.5, .58, -.645]
MAPAS = {
    1: dict(nombre='Puerto de Ceniza', w=75, h=60, sol=[-.62, .50, -.60], color=[1, .76, .52], fuerza=2.0, cielo=1.1, neon=6., hdr='industrial_sunset_puresky', u0=.60, suelo='HORMIGON'),
    2: dict(nombre='Estacion Fantasma', w=60, h=50, sol=SOL, color=[1, 1, 1], fuerza=0., cielo=.40, neon=18., hdr=None, luces=[[0, 4.3, z, 112, .9, [.70, .94, 1.], 15.] for z in (-43, -24, 24, 41)] + [[0, 4.3, z, 112, .7, [1., .42, .22], 13.] for z in (-4.2, 4.2)] + [[0, 4.6, z, 112, .7, [.86, .95, .90], 9.] for z in (-14, 14)], suelo='HORMIGON'),
    3: dict(nombre='Acropolis', w=80, h=70, sol=SOL, color=[1, .80, .56], fuerza=2.2, cielo=1.0, neon=6., hdr='kloppenheim_06_puresky', u0=.61, suelo='LOSA'),
    4: dict(nombre='Distrito Neon', w=75, h=65, sol=[-.45, .7, -.55], color=[.55, .68, 1], fuerza=.30, cielo=1.2, neon=13., luces=[[0, 7.6, z, 142, 1.5, c, L] for z, c, L in ((-54, [1., .62, .34], 17.), (-36, [.35, .85, 1.], 16.), (-15, [1., .40, .72], 16.), (0, [1., .74, .48], 19.), (15, [.42, .72, 1.], 16.), (36, [1., .45, .66], 16.), (54, [1., .66, .38], 17.))], hdr='belfast_sunset_puresky', u0=.72, suelo='ASFALTO'),
    5: dict(nombre='Bosque Rojo', w=85, h=75, sol=SOL, color=[1, .83, .60], fuerza=2.0, cielo=1.0, neon=6., hdr='quarry_04_puresky', u0=.60, suelo='TIERRA'),
    6: dict(nombre='Valparaiso', w=52, h=36, sol=[.601, .669, -.437], color=[1, .86, .66], fuerza=2.1, cielo=1.05, neon=6., hdr='table_mountain_1_puresky', u0=.63, suelo='LOSA'),
    7: dict(nombre='Valparaiso grande', lado=4096, w=104, h=72, sol=[.601, .669, -.437], color=[1, .86, .66], fuerza=2.1, cielo=1.05, neon=6., hdr='table_mountain_1_puresky', u0=.63, suelo='LOSA'),
}
def carpeta(m):
    d = os.path.join(os.environ['MAPAS'], 'm%d' % m); os.makedirs(d + '/ocaso/bruto', exist_ok=True); return d
if __name__ == '__main__':
    for m, c in MAPAS.items(): c['mapa'] = m; s = np.array(c['sol']); c['sol'] = (s / np.linalg.norm(s)).round(5).tolist(); c['arboles'] = [[t[0], t[1], t[2] * 1.0, t[3]] for t in json.load(open(os.path.dirname(os.path.abspath(__file__)) + '/../../juego/frentes/zona5.json'))['trees']] if m == 5 else []; json.dump(c, open(carpeta(m) + '/conf.json', 'w'), indent=1)
