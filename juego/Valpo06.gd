extends RefCounted

const DIR = "res://valpo/"
const KEYS = ["adoquin", "agua", "calamina_celeste", "escalera", "hormigon", "mural", "ventana"]
static func altura(z):
	return 3.4 * clampf((-z - 20.0) / 7.0, 0.0, 1.0)
static func archivos():
	var files = [DIR + "Bahia.scn", "res://era/cielo1.jpg"]
	for key in KEYS: files.append(DIR + key + ".png")
	return files
static func crear(a, b):
	var env = a.atmosphere
	env.fog_density = 0.0021
	env.fog_sky_affect = 0.025
	env.fog_light_color = Color("96b9d0")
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
	a.sun.light_color = Color("ffe4bc")
	a.sun.light_energy = 1.06
	a.sun.rotation_degrees = Vector3(-42, 126, 0)
	var scene = load(DIR + "Bahia.scn").instantiate()
	a.add_child(scene)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://valpo/Bahia.gdshader")
	for key in KEYS: mat.set_shader_parameter(key, load(DIR + key + ".png"))
	mat.set_shader_parameter("sombra", scene.get_meta("sombra"))
	b.material = mat
	b.floor299 = mat
	for item in scene.get_children():
		item.material_override = mat
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item.name.begins_with("Detalle"):
			item.visibility_range_end = 67.0
			item.visibility_range_end_margin = 5.0
