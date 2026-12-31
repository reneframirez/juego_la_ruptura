extends RefCounted
const DIR = "res://era/"
static func exteriores(i):
	var list = []
	if i != 2: list.append(DIR + "cielo%d.jpg" % i)
	if ResourceLoader.exists(DIR + "frente%d.res" % i):
		list.append(DIR + "frente%d.res" % i)
		list.append(DIR + "placas.jpg")
	return list
static func montar(a, b, i):
	var env = a.atmosphere
	var noche = i in [2, 4]
	if i != 2:
		var fondo = load(DIR + "cielo%d.jpg" % i)
		var sky = ShaderMaterial.new()
		sky.shader = preload("res://era/Fondo.gdshader")
		sky.set_shader_parameter("fondo", fondo)
		env.sky.sky_material = sky
		env.sky.radiance_size = Sky.RADIANCE_SIZE_64
		if i in [4, 5]: b.floor299.set_shader_parameter("reflejo", fondo)
		if i == 5: b.material.set_shader_parameter("reflejo", fondo)
		env.fog_light_color = Color(["c5858a", "90a8b6", "193040", "efc493", "433a78", "a8bdae"][i])
		env.fog_density = [0.0028, 0.0038, 0.006, 0.0027, 0.0042, 0.0051][i]
	else:
		env.fog_light_color = Color("154452")
		env.fog_density = 0.009
	env.adjustment_contrast = 1.046 if noche else 1.033
	env.adjustment_saturation = 1.04 if i != 4 else 1.035
	env.adjustment_brightness = 1.01
	instalar(a, b, i)
static func instalar(a, b, i):
	if not ResourceLoader.exists(DIR + "frente%d.res" % i): return
	var item = MeshInstance3D.new()
	item.name = "Arquitectura04"
	item.mesh = load(DIR + "frente%d.res" % i)
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://era/Fachada.gdshader")
	mat.set_shader_parameter("mosaico", load(DIR + "placas.jpg"))
	item.material_override = mat
	if b: b.ornamento04 = mat
	a.add_child(item)

static func inicio(a, i):
	instalar(a, null, i)
	if i == 7:
		a.atmosphere.fog_density = 0.019
		a.atmosphere.fog_light_color = Color("164259")
		return
	var sky = ShaderMaterial.new()
	sky.shader = preload("res://era/Fondo.gdshader")
	sky.set_shader_parameter("fondo", load(DIR + "cielo5.jpg"))
	sky.set_shader_parameter("ambiente", Color.WHITE)
	a.atmosphere.sky.sky_material = sky
	a.atmosphere.sky.radiance_size = Sky.RADIANCE_SIZE_64
