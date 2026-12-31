extends RefCounted
# Zona de prueba 0.8: Puente del Ocaso con luz horneada. Reemplaza el escenario visible; colisiones y reglas no cambian.
const DIR = "res://ocaso08/"
const SOL = Vector3(.521, .455, -.722)
static func archivos():
	return ["mallas.res", "luz.res", "color.res", "relieve.res", "cielo.res", "manchas.res"].map(func(f): return DIR + f)
static var hechas = {}
static func capas(f):
	if hechas.has(f) and hechas[f].get_ref(): return hechas[f].get_ref()
	var t = Texture2DArray.new()
	var l = load(DIR + f).get_meta("capas")
	if crudo():
		l = l.map(func(i): return i.duplicate())
		for i in l: i.decompress()
	t.create_from_images(l)
	hechas[f] = weakref(t)
	return t
# Solo para pruebas en el simulador sin GPU, que descomprime BC7 por CPU y falsea los tiempos
static func crudo(): return OS.has_environment("LR_SIN_BC")
static func textura(f):
	var t = load(DIR + f)
	if not crudo(): return t
	var i = t.get_image()
	i.decompress()
	return ImageTexture.create_from_image(i)
static func crear(a, b):
	var m = ShaderMaterial.new()
	m.shader = load(DIR + "Obra.gdshader")
	m.set_shader_parameter("luz", textura("luz.res"))
	m.set_shader_parameter("color_capas", capas("color.res"))
	m.set_shader_parameter("relieve", capas("relieve.res"))
	m.set_shader_parameter("cielo", textura("cielo.res"))
	m.set_shader_parameter("manchas", load(DIR + "manchas.res"))
	b.material = m
	b.far_mat = m.duplicate()
	b.far_mat.shader = sombreado(true)
	b.floor299 = m
	b.ornamento04 = m
	var mallas = load(DIR + "mallas.res").get_meta("mallas")
	for z in mallas:
		var p = MeshInstance3D.new()
		p.mesh = mallas[z]
		p.material_override = m
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.name = "Obra%d" % z
		a.add_child(p)
		if z >= 9000:
			p.name = "Rastrillo1" if z == 9000 else "Rastrillo3"
			b.gates.append(p)
		elif z >= 300 and z < 500: b.finos.append(p)
		elif z < 300: b.cerca.append(p)
		elif z < 1000: b.simples.append(p)
		else: b.lejanos.append(p)
	b.arena08 = a
	atmosfera(a)
	humo(a)
static func material_suelto(n):
	var m = ShaderMaterial.new()
	m.shader = load(DIR + "Suelto.gdshader")
	m.set_shader_parameter("color_capas", capas("color.res"))
	m.set_shader_parameter("relieve", capas("relieve.res"))
	m.set_shader_parameter("capa", [3.0, 1.0, 6.0, 1.0][n])
	m.set_shader_parameter("tinte", [Vector3(.16, .19, .22), Vector3(.27, .22, .17), Vector3(.20, .11, .055), Vector3(.24, .20, .16)][n])
	return m
static func placa(a, shader, pos, tam):
	var q = MeshInstance3D.new()
	q.mesh = QuadMesh.new()
	q.mesh.size = tam
	q.mesh.center_offset = Vector3(0, tam.y * 0.5, 0)
	q.position = pos
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m = ShaderMaterial.new()
	m.shader = load(DIR + shader)
	m.set_shader_parameter("manchas", load(DIR + "manchas.res"))
	q.material_override = m
	a.add_child(q)
	return q
static func humo(a):
	var i = 0
	for d in [[Vector3(104, 24, -17), Vector2(17, 46)], [Vector3(112, 27, 19), Vector2(13, 38)], [Vector3(38, 26, -70), Vector2(13, 40)]]:
		var h = placa(a, "Humo.gdshader", d[0], d[1])
		h.custom_aabb = AABB(Vector3(-30, -2, -30), Vector3(60, 60, 60))
		h.material_override.set_shader_parameter("semilla", 0.37 + i * 3.1)
		h.material_override.render_priority = -2
		placa(a, "Fuego.gdshader", d[0] - Vector3.UP * 0.6, Vector2(6.5, 6.5))
		i += 1
	for q in [Vector2(74.9, -9.6), Vector2(74.9, 9.6), Vector2(11, -11.6), Vector2(11, -28.4), Vector2(-11, -11.6)]:
		placa(a, "Fuego.gdshader", Vector3(q.x, 1.28, q.y), Vector2(0.8, 1.15)).visibility_range_end = 70.0
static func nucleo(nodo, color):
	var lista = []
	var bola = SphereMesh.new()
	bola.radius = 0.44; bola.height = 0.88; bola.radial_segments = 24; bola.rings = 12
	var halo = QuadMesh.new()
	halo.size = Vector2(4.6, 4.6)
	for d in [[bola, "Energia.gdshader"], [halo, "Halo.gdshader"]]:
		var o = MeshInstance3D.new()
		o.mesh = d[0]
		o.material_override = ShaderMaterial.new()
		o.material_override.shader = load(DIR + d[1])
		o.material_override.set_shader_parameter("manchas", load(DIR + "manchas.res"))
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nodo.add_child(o)
		lista.append(o.material_override)
	var aro = ShaderMaterial.new()
	aro.shader = load(DIR + "Anillo.gdshader")
	lista.append(aro)
	for j in 3:
		var r = MeshInstance3D.new()
		r.mesh = TorusMesh.new()
		r.mesh.inner_radius = 0.72 + 0.19 * j
		r.mesh.outer_radius = r.mesh.inner_radius + 0.10
		r.mesh.rings = 36
		r.mesh.ring_segments = 8
		r.material_override = aro
		r.rotation = Vector3(0.5 + j * 1.05, j * 1.9, 0)
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nodo.add_child(r)
	for m in lista: m.set_shader_parameter("color", tono(color))
	return lista
static func tono(c):
	var l = c.srgb_to_linear()
	return Vector3(l.r, l.g, l.b)
static func atmosfera(a):
	var env = a.atmosphere
	var sky = ShaderMaterial.new()
	sky.shader = load(DIR + "Cielo.gdshader")
	sky.set_shader_parameter("fondo", textura("cielo.res"))
	env.sky.sky_material = sky
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.fog_light_color = Color("85707a")
	env.fog_density = 0.0026
	env.fog_sky_affect = 0.0
	env.ambient_light_color = Color("a796b4")
	env.ambient_light_energy = 0.95
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.0
	env.adjustment_brightness = 1.0
	a.sun.light_color = Color("ffd2a6")
	a.sun.light_energy = 1.35
	a.sun.basis = Basis.looking_at(-SOL)
static var cortos = {}
static func sombreado(corto):
	# Se guardan los dos: si uno queda sin uso se borra, y volver a el lo recompila en plena partida
	if not cortos.has(1): cortos[1] = load(DIR + "Obra.gdshader")
	var base = cortos[1]
	if not corto: return base
	if not cortos.has(0):
		var s = Shader.new()
		s.code = base.code.replace("render_mode", "#define SIMPLE\nrender_mode")
		cortos[0] = s
	return cortos[0]
static func calidad(b, v):
	b.material.set_shader_parameter("nivel", v)
	if b.far_mat and b.far_mat != b.material:
		# Minimo usa la version corta del material en todo; Bajo, solo en lo lejano de los mapas sin charcos
		b.material.shader = sombreado(v == 0)
		var seco = float(b.material.get_shader_parameter("charcos") if b.material.get_shader_parameter("charcos") != null else 0.0) <= 0.0
		for p in b.simples + b.lejanos: p.material_override = b.far_mat if v == 0 or (v == 1 and seco) else b.material
	for n in ["Galeria", "Entradas", "GaleriaAlta", "SueloDePasos"] if not b.finos.is_empty() and b.arena08.maps25 and b.arena08.maps25.current > 0 else ["Galeria"]:
		var vieja = b.arena08.get_node_or_null(n)
		if vieja:  # lo mismo ya viene horneado
			vieja.set_script(null)
			vieja.hide()
	var corte = [26.0, 38.0, 60.0, 95.0, 130.0][v]
	for p in b.finos: p.visibility_range_end = [14.0, 26.0, 50.0, 80.0, 120.0][v]
	for p in b.cerca: p.visibility_range_end = corte
	for p in b.simples: p.visibility_range_begin = corte
