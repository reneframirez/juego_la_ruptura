extends RefCounted
# Valparaiso grande: el plano esta en herramientas/valpo10/plano.py, la malla la arma casas.py y la luz viene horneada.
# Todo se carga al entrar; se dibuja por sectores: C_ (muros y calles), F_ (detalle fino, solo cerca) y fondo. Lo tapado por casas lo quita Sector27.
const V6 = preload("res://Valpo06.gd")
const O = preload("res://Ocaso08.gd")
const PU = preload("res://Puerto07.gd")
const DIR = "res://ocaso08/"
const FINO = [20.0, 30.0, 44.0, 62.0, 80.0]
static func archivos():
	var l = V6.KEYS.map(func(k): return V6.DIR + k + ".png")
	l.append_array(PU.archivos())
	l.append_array(["relieve.res", "m7/mallas.res", "m7/luz.res", "m6/cielo.res"].filter(func(f): return ResourceLoader.exists(DIR + f)).map(func(f): return DIR + f))
	return l
static func crear(a, b):
	var cielo = O.textura("m6/cielo.res")
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://ocaso08/Bahia08.gdshader")
	V6.pintar(mat)
	mat.set_shader_parameter("luz", O.textura("m7/luz.res"))
	mat.set_shader_parameter("cielo", cielo)
	mat.set_shader_parameter("relieve", O.capas("relieve.res"))
	mat.set_shader_parameter("sol", V6.SOL)
	b.material = mat
	b.floor299 = mat
	b.ornamento04 = mat.duplicate()
	b.ornamento04.shader = Shader.new()
	b.ornamento04.shader.code = mat.shader.code.replace("//CALADO", "if(t.a<.45)discard;")
	b.valpo10 = true
	var mallas = load(DIR + "m7/mallas.res").get_meta("mallas")
	for n in mallas:
		var p = MeshInstance3D.new()
		p.name = n
		p.mesh = mallas[n]
		p.material_override = mat
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		a.add_child(p)
		if n.begins_with("F_"): b.finos.append(p)
		elif n.begins_with("Fondo"): p.extra_cull_margin = 16.0
		elif n.begins_with("Ropa") or n.begins_with("Palmeras"):
			p.material_override = b.ornamento04
			b.trim.append(p)
	var pu = PU.new()
	pu.rng.seed = 1536
	# Plantas de balcones, jardineras y muros, juntas por sector para que tambien se puedan ocultar
	var sector = {}
	for q in a.maps25.map.get("verde", []):
		var k = floori((q[0] + 104.0) / 35.0)
		if not sector.has(k): sector[k] = [[], []]
		var lista = sector[k][int(q[4])]
		if q[5]: pu.cuelga(lista, Vector3(q[0], q[1], q[2]), q[3], q[6], q[7])
		else: pu.mata(lista, Vector3(q[0], q[1], q[2]), q[3], 2)
	for k in sector:
		for n in pu.sembrar(a, sector[k][0], sector[k][1]): b.trim.append(n)
	var verde = []; var flor = []
	for fila in range(1, 6):
		for s in [-1.0, 1.0]:
			var x = 5.5
			while x < 104.0:
				pu.mata(flor if pu.rng.randf() < 0.16 else verde, Vector3(s * x, PU.TOPES[fila - 1] - 0.4, -72.0 - 9.0 * fila), pu.rng.randf_range(3.6, 6.6), 2 if pu.rng.randf() < 0.75 else 1)
				x += pu.rng.randf_range(3.6, 10.5)
	for n in pu.sembrar(a, verde, flor): b.trim.append(n)
	b.trim.append(pu.gaviotas(a))
	preload("res://Mapas08.gd").atmosfera(a, {sol = V6.SOL, niebla = ["a9b9c4", .0026], ambiente = ["b9c6d8", 1.0], movil = ["ffe2b8", 1.45]}, cielo)
static func calidad(b, v):
	for p in b.finos: p.visibility_range_end = FINO[v] + 17.0  # se mide al centro del sector
