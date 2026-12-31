extends RefCounted

const DIR = "res://valpo/"
const KEYS = ["agua", "escalera", "hormigon", "ventana"]
const PU = preload("res://Puerto07.gd")
static func altura(z):
	return 3.4 * clampf((-z - 20.0) / 7.0, 0.0, 1.0)
static func archivos():
	var files = [DIR + "Bahia.scn", "res://era/cielo1.jpg"]
	for key in KEYS: files.append(DIR + key + ".png")
	files.append_array(PU.archivos())
	if hay(): files.append_array(["relieve.res", "m6/mallas.res", "m6/luz.res", "m6/cielo.res"].map(func(f): return NUEVO + f))
	return files
# 0.9: las mismas casas con sol y rebotes horneados
const NUEVO = "res://ocaso08/"
const O = preload("res://Ocaso08.gd")
const SOL = Vector3(.601, .669, -.437)
static func hay(): return ResourceLoader.exists(NUEVO + "m6/mallas.res")
static func pintar(mat):
	for key in KEYS: mat.set_shader_parameter(key, load(DIR + key + ".png"))
	for par in [["pintura", "pintura.png"], ["pared", "pared_l.png"], ["adoquin", "adoquin.jpg"], ["calle", "calle.jpg"]]: mat.set_shader_parameter(par[0], load("res://porteno/" + par[1]))
static func horneado(a, b):
	var cielo = O.textura("m6/cielo.res")
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://ocaso08/Bahia08.gdshader")
	pintar(mat)
	mat.set_shader_parameter("luz", O.textura("m6/luz.res"))
	mat.set_shader_parameter("cielo", cielo)
	mat.set_shader_parameter("relieve", O.capas("relieve.res"))
	mat.set_shader_parameter("sol", SOL)
	b.material = mat
	b.floor299 = mat
	var mallas = load(NUEVO + "m6/mallas.res").get_meta("mallas")
	for n in mallas:
		var p = MeshInstance3D.new()
		p.name = n
		p.mesh = mallas[n]
		p.material_override = mat
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.extra_cull_margin = 16.0 if n in ["Barrio0O", "Barrio0E"] else 0.0  # los carros del ascensor salen de su caja
		a.add_child(p)
		if n in ["Ropa", "Palmeras"]:
			if not b.ornamento04:
				b.ornamento04 = mat.duplicate()
				b.ornamento04.shader = Shader.new()
				b.ornamento04.shader.code = mat.shader.code.replace("//CALADO", "if(t.a<.45)discard;")
			p.material_override = b.ornamento04
			b.trim.append(p)
	PU.new().montar(a, b, mat, a.maps25.map.grid, true)
	preload("res://Mapas08.gd").atmosfera(a, {sol = SOL, niebla = ["a9b9c4", .0030], ambiente = ["b9c6d8", 1.0], movil = ["ffe2b8", 1.45]}, cielo)
static func crear(a, b):
	if hay(): return horneado(a, b)
	var env = a.atmosphere
	env.fog_density = 0.0034
	env.fog_sky_affect = 0.025
	env.fog_light_color = Color("b4c4c9")
	env.ambient_light_color = Color("dceaff")
	env.ambient_light_energy = 0.61
	env.adjustment_contrast = 1.035
	env.adjustment_saturation = 1.03
	var sky = ShaderMaterial.new()
	sky.shader = preload("res://era/Fondo.gdshader")
	sky.set_shader_parameter("fondo", load("res://era/cielo1.jpg"))
	env.sky.sky_material = sky
	env.sky_rotation.y = -PI * 0.5
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	a.sun.light_color = Color("ffdca8")
	a.sun.light_energy = 1.06
	a.sun.rotation_degrees = Vector3(-42, 126, 0)
	var scene = load(DIR + "Bahia.scn").instantiate()
	a.add_child(scene)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://valpo/Bahia.gdshader")
	for key in KEYS: mat.set_shader_parameter(key, load(DIR + key + ".png"))
	for par in [["pintura", "pintura.png"], ["pared", "pared_l.png"], ["adoquin", "adoquin.jpg"], ["calle", "calle.jpg"]]: mat.set_shader_parameter(par[0], load("res://porteno/" + par[1]))
	mat.set_shader_parameter("sombra", scene.get_meta("sombra"))
	PU.ascensor(scene)
	b.material = mat
	b.floor299 = mat
	for item in scene.get_children():
		item.material_override = mat
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item.name.begins_with("Detalle"):
			item.visibility_range_end = 67.0
			item.visibility_range_end_margin = 5.0
	PU.new().montar(a, b, mat, a.maps25.map.grid)
