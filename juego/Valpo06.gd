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
	return files
static func crear(a, b):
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
