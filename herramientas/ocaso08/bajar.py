# Baja de Poly Haven (CC0) las texturas y el cielo que usa el mapa, y prepara la carpeta de trabajo OCASO
import json, os, subprocess, gzip, shutil, concurrent.futures as cf
S = os.environ['OCASO'] + '/'; AQUI = os.path.dirname(os.path.abspath(__file__)) + '/datos/'
for d in ('tex', 'hdr', 'ocaso/bruto'): os.makedirs(S + d, exist_ok=True)
open(S + 'ocaso/mapa.bin', 'wb').write(gzip.open(AQUI + 'mapa.bin.gz').read()); shutil.copy(AQUI + 'mapa.json', S + 'ocaso/')
def curl(u, *a): return subprocess.run(['curl', '-sf', '-m', '200', '-A', 'asset-fetch/1.0', *a, u], capture_output=True, check=True).stdout
def tex(x):
    j = json.loads(curl('https://api.polyhaven.com/files/' + x))
    for k, o in (('Diffuse', 'd'), ('nor_gl', 'n'), ('arm', 'a'), ('Displacement', 'h')):
        if k in j: curl(j[k]['1k']['jpg']['url'], '-o', S + f'tex/{x}_{o}.jpg')
def cielo(x):
    j = json.loads(curl('https://api.polyhaven.com/files/' + x)); curl(j['hdri']['4k']['hdr']['url'], '-o', S + f'hdr/{x}_4k.hdr')
T = 'castle_wall_slates rock_face_03 rock_tile_floor_02 blue_metal_plate concrete_wall_008 clay_roof_tiles_02 weathered_brown_planks rock_wall_08 metal_plate brown_leather'.split()
T += 'box_profile_metal_sheet asphalt_02 painted_plaster_wall long_white_tiles forest_ground_04 leafy_grass american_walnut_veneer'.split()   # mapas08 y armas
with cf.ThreadPoolExecutor(8) as p: list(p.map(tex, T)); list(p.map(cielo, 'the_sky_is_on_fire industrial_sunset_puresky kloppenheim_06_puresky belfast_sunset_puresky quarry_04_puresky table_mountain_1_puresky'.split()))
