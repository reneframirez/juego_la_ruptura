extends RefCounted
# Mapas 1 a 5 con materiales, luz horneada y cielo propios. Usa las piezas comunes de Ocaso08.gd; colisiones y reglas no cambian.
const O = preload("res://Ocaso08.gd")
const DIR = "res://ocaso08/"
# sol, color del sol ya con su fuerza, exposicion, neon, relleno de sombras, charcos, niebla [color, densidad], ambiente [color, fuerza], sol movil [color, fuerza], carteles que brillan
const LUZ = {
	0: {sol = Vector3(.521, .455, -.722), color = Vector3(2.1, 1.449, .945), expo = 1.12, neon = 2.2, relleno = Vector3(.150, .165, .205), charcos = 0.0, niebla = ["85707a", .0026], ambiente = ["a796b4", .95], movil = ["ffd2a6", 1.35], brilla = .35},
	1: {sol = Vector3(-.62165, .50133, -.60159), color = Vector3(2.0, 1.52, 1.04), expo = 1.10, neon = 1.7, relleno = Vector3(.21, .225, .26), charcos = .75, niebla = ["8a8683", .0036], ambiente = ["a9b0bd", .95], movil = ["ffdcb4", 1.25], brilla = 0.0},
	2: {sol = Vector3(-.4996, .5795, -.6444), color = Vector3.ZERO, expo = 2.35, neon = 1.0, relleno = Vector3(.120, .145, .160), charcos = .9, niebla = ["0d1a20", .010], ambiente = ["a3bbc4", .95], movil = ["bfe0ea", .7], brilla = .75},
	3: {sol = Vector3(-.4996, .5795, -.6444), color = Vector3(2.2, 1.76, 1.232), expo = 1.02, neon = 1.8, relleno = Vector3(.17, .175, .205), charcos = 0.0, niebla = ["a39a90", .0026], ambiente = ["b9bccb", 1.0], movil = ["ffdfb0", 1.4], brilla = 0.0},
	4: {sol = Vector3(-.45111, .70173, -.55136), color = Vector3(.165, .204, .30), expo = 1.95, neon = 1.12, relleno = Vector3(.135, .125, .190), charcos = 1.0, niebla = ["2a2036", .0062], ambiente = ["a8a2cf", 1.0], movil = ["b9c8ff", .8], brilla = .95},
	5: {sol = Vector3(-.4996, .5795, -.6444), color = Vector3(2.0, 1.66, 1.2), expo = 1.08, neon = 1.7, relleno = Vector3(.15, .17, .165), charcos = 0.0, niebla = ["8f968e", .0058], ambiente = ["a7b7ae", .92], movil = ["ffe3b6", 1.25], brilla = 0.0},
	7: {sol = Vector3(-.54958, .61953, -.55957), color = Vector3(2.3, 1.932, 1.38), expo = 0.96, neon = 1.7, relleno = Vector3(.16, .185, .22), charcos = 0.0, niebla = ["a9b7bd", .0022], ambiente = ["b9c8d8", 1.0], movil = ["ffe4b8", 1.45], brilla = .3}
}
# Carpeta de cada mapa: m1 a m5 y m8 (Valle de los Titanes, indice 7) son los cortos; m10 a m15 y m18, los grandes
static func num(i, grande = false): return (8 if i == 7 else i) + (10 if grande else 0)
static func cielos(i): return "cielo.res" if i == 0 else "m%d/cielo.res" % num(i)
static func hay(i, grande = false): return LUZ.has(i) and (i > 0 or grande) and ResourceLoader.exists(DIR + "m%d/mallas.res" % num(i, grande))
static func archivos(i, grande = false):
	var n = num(i, grande)
	var l = ["color.res", "relieve.res", "manchas.res", "m%d/mallas.res" % n, "m%d/luz.res" % n, cielos(i)].map(func(f): return DIR + f)
	l.append_array(["res://frente296/atlas.jpg", "res://era/placas.jpg"])
	if i == 5: l.append_array(["res://huellas/pino.png", "res://pine_bark_Diffuse.jpg", "res://Fronda.png", "res://Luz.png", "res://pine_bark_nor_gl.jpg"])
	return l
static func poner(m, d):
	for k in d: m.set_shader_parameter(k, d[k])
static func crear(a, b, i, grande = false):
	var q = LUZ[i]
	var n = num(i, grande)
	var base = DIR + "m%d/" % n
	var luz = O.textura("m%d/luz.res" % n)
	var cielo = O.textura(cielos(i))
	var manchas = load(DIR + "manchas.res")
	var m = ShaderMaterial.new()
	m.shader = load(DIR + "Obra.gdshader")
	poner(m, {luz = luz, color_capas = O.capas("color.res"), relieve = O.capas("relieve.res"), cielo = cielo, manchas = manchas, sol = q.sol, color_sol = q.color, exposicion = q.expo, brillo_neon = q.neon, relleno = q.relleno, charcos = q.charcos, viveza = [1.0, 0.74, 0.92, 0.86, 1.0, 0.86, 1.0, 0.8][i]})
	var rot = []
	for f in ["res://frente296/atlas.jpg", "res://era/placas.jpg"]:
		var r = ShaderMaterial.new()
		r.shader = load(DIR + "Rotulo.gdshader")
		poner(r, {atlas = load(f), luz = luz, manchas = manchas, color_sol = q.color, exposicion = q.expo, emite = q.brilla, relleno = q.relleno})
		rot.append(r)
	b.material = m
	b.floor299 = rot[0]
	b.far_mat = m.duplicate()
	b.far_mat.shader = O.sombreado(true)
	b.ornamento04 = rot[1]
	var res = load(base + "mallas.res")
	var mallas = res.get_meta("mallas")
	for z in mallas:
		var p = MeshInstance3D.new()
		p.mesh = mallas[z]
		p.material_override = m
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.name = "Obra%d" % z
		a.add_child(p)
		if z >= 7000:
			if z < 7010: p.material_override = rot[z - 7000]
			else:
				var ag = ShaderMaterial.new()
				ag.shader = load(DIR + "Agua.gdshader")
				poner(ag, {cielo = cielo, manchas = manchas, sol = q.sol, color_sol = q.color, fondo = Vector3(.020, .045, .035) if i == 5 else Vector3(.022, .048, .055)})
				p.material_override = ag
		elif z >= 300 and z < 500: b.finos.append(p)
		elif z < 300: b.cerca.append(p)
		elif z < 1000: b.simples.append(p)
		else: b.lejanos.append(p)
	b.arena08 = a
	if i in [1, 2, 3, 4, 5] and not (a.maps25 and a.maps25.g.sala.active): tapas(a, i, m)
	atmosfera(a, q, cielo)
	for f in res.get_meta("fuego", []): O.placa(a, "Fuego.gdshader", Vector3(f[0], f[1] - 0.12, f[2]), Vector2(0.8, 1.15)).visibility_range_end = 70.0
	if i == 5: preload("res://Arenas296.gd").bosque(a)
# Sin partida en red no se abre la galeria subterranea: se tapan las dos bajadas que el suelo deja abiertas
static func tapas(a, i, m):
	var v = preload("res://Via01.gd")
	for s in [-1, 1]:
		var p = MeshInstance3D.new()
		p.mesh = BoxMesh.new()
		p.mesh.size = Vector3(10.1, 0.1, 5.3)
		p.position = Vector3(v.X[i] * s, -0.045, v.Z[i])
		p.material_override = O.material_suelto(0)
		a.add_child(p)
static func atmosfera(a, q, cielo):
	var env = a.atmosphere
	var sky = ShaderMaterial.new()
	sky.shader = load(DIR + "Cielo.gdshader")
	sky.set_shader_parameter("fondo", cielo)
	env.sky.sky_material = sky
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.fog_light_color = Color(q.niebla[0])
	env.fog_density = q.niebla[1]
	env.fog_sky_affect = 0.0
	env.ambient_light_color = Color(q.ambiente[0])
	env.ambient_light_energy = q.ambiente[1]
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.0
	env.adjustment_brightness = 1.0
	a.sun.light_color = Color(q.movil[0])
	a.sun.light_energy = q.movil[1]
	a.sun.basis = Basis.looking_at(-q.sol)
