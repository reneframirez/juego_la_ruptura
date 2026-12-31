"""Recomprime las texturas de un paquete ya extraido. Color opaco y mascaras: WebP con perdida leve. Relieves y transparencias: casi sin perdida (unos pocos niveles de 255).
No toca letreros con letra chica, fotos del menu ni texturas en formato de video. Usa: pip install webp pillow
uso: aligerar.py <calidad> <carpetas extraidas...>   (solo afecta al paquete, nunca al proyecto)"""
import io, os, re, struct, sys, glob
from concurrent.futures import ThreadPoolExecutor
import webp
from PIL import Image
Q = int(sys.argv[1]); NO = re.compile(r'foto|font|icon|logo|cartel', re.I)
FINO = re.compile(r'nor_gl|NormalGL|_Normal|_l\.png|\dl\.png|\ds\.png|sol21|luz|manchas|sombra', re.I)
def uno(p):
    d = open(p, 'rb').read(); b = os.path.basename(p)
    if d[:4] != b'GST2' or NO.search(b): return 0
    df, w, h, mips, fmt = struct.unpack('<IHHII', d[36:52])
    if df != 2 or fmt not in (4, 5): return 0          # WebP en RGB8 o RGBA8
    fino = fmt == 5 or bool(FINO.search(b)); o = d[:52]; i = 52
    for k in range(mips + 1):
        n = struct.unpack('<I', d[i:i + 4])[0]; x = d[i + 4:i + 4 + n]; i += 4 + n
        im = Image.open(io.BytesIO(x)); im = im.convert('RGBA' if fmt == 5 else 'RGB')
        if b'VP8L' in x[:40] and min(im.size) >= 64:
            c = webp.WebPConfig.new(lossless=True, quality=90) if fino else webp.WebPConfig.new(quality=Q)
            c.method = 5 if not fino else 4
            if fino: c.near_lossless = 60; c.exact = 1
            y = bytes(webp.WebPPicture.from_pil(im).encode(c).buffer())
            z = Image.open(io.BytesIO(y))
            if len(y) < n and z.size == im.size and (z.mode == 'RGBA') == (fmt == 5): x = y
        o += struct.pack('<I', len(x)) + x
    if i != len(d): return 0                           # formato inesperado: se deja igual
    if len(o) < len(d) * .95: open(p, 'wb').write(o); return len(d) - len(o)
    return 0
if __name__ == '__main__':
    L = [f for c in sys.argv[2:] for f in glob.glob(c + '/.godot/imported/*.ctex')]
    with ThreadPoolExecutor(4) as e: r = list(e.map(uno, L))
    print('texturas', len(L), 'aligeradas', sum(x > 0 for x in r), 'ahorro MB', round(sum(r) / 1e6, 1))
