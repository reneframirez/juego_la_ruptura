extends Node3D
const FACTORY = preload("res://Forja292.gd")
var model_id = 0
# Las armas en primera persona y las manos usan modelos detallados de ocaso08 (fusil: 0.8, las otras diez: 0.9)
const NUEVO = "res://ocaso08/"
static var modelos = {}
static var acabado
static var acabado2
var panel
static func modelo(n):
	if modelos.is_empty():
		modelos = load(NUEVO + "fusil.res").get_meta("mallas")
		acabado = ShaderMaterial.new()
		acabado.shader = load(NUEVO + "Fusil.gdshader")
		var t = Texture2DArray.new()
		var l = load(NUEVO + "pulido.res").get_meta("capas")
		if OS.has_environment("LR_SIN_BC"):
			for i in l: i.decompress()
		t.create_from_images(l)
		acabado.set_shader_parameter("pulido", t)
		acabado.set_shader_parameter("ao", load(NUEVO + "fusil_ao.res"))
		for k in modelos: modelos[k].surface_set_material(0, acabado)
		acabado2 = acabado.duplicate()
		acabado2.set_shader_parameter("realce", 2.1)
		acabado2.set_shader_parameter("ao", load(NUEVO + "armas_ao.res"))
		var otras = load(NUEVO + "armas.res").get_meta("mallas")
		for k in otras:
			otras[k].surface_set_material(0, acabado2)
			modelos[k] = otras[k]
	return modelos[n]
func pieza08(n):
	var item = MeshInstance3D.new()
	item.mesh = modelo(n)
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	return item
func fusil08():
	core = pieza08("nucleo")
	mag = pieza08("cargador")
	slide = pieza08("corredera")
	mira = pieza08("mira%d" % (code % 3))
	pieza08("boca%d" % (int(code / 3) % 3))
	grip = pieza08("agarre%d" % int(code / 9))
	panel = pieza08("panel")
	panel.material_override = ShaderMaterial.new()
	panel.material_override.shader = load(NUEVO + "Panel.gdshader")
	if code % 3 == 1: vidrio08()
func vidrio08():
	var vidrio = MeshInstance3D.new()
	vidrio.mesh = QuadMesh.new()
	vidrio.mesh.size = Vector2(0.058, 0.066)
	vidrio.position = Vector3(0, 0.12, -.045)
	vidrio.material_override = ShaderMaterial.new()
	vidrio.material_override.shader = load(NUEVO + "Lente.gdshader")
	vidrio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(vidrio)
# Las otras diez: cuerpo, cargador y corredera propios; miras, bocas y agarres del fusil corridos a su lugar
func otra09(w):
	var a = "a%d_" % w
	core = pieza08(a + "nucleo")
	mag = pieza08(a + "cargador")
	slide = pieza08(a + "corredera")
	var n = code % 3
	mira = pieza08(a + "mira0" if n == 0 else "mira%d" % n)
	if n == 1: vidrio08()
	var m = int(code / 3) % 3
	for x in ([-.031, 0.031] if w == 7 else [0.0]):
		if m == 0 and w in [0, 5, 7, 8, 9]: break # ya traen su propia boca
		var b = pieza08("boca%d" % m)
		var e = 0.78 if w == 7 else (0.86 if w in [0, 8] else 1.0)
		b.scale = Vector3(e, e, 1.0)
		b.position = Vector3(x, [0.008, 0, 0, 0, 0, 0, 0, 0.008, 0.018, 0, 0][w], 0.98 - FACTORY.TIP[w])
	grip = Node3D.new()
	add_child(grip)
	var g = int(code / 9)
	if g > 0 and w not in [0, 8]:
		grip.free()
		grip = pieza08("agarre%d" % g)
		grip.position = Vector3(0, -.016 if w == 2 else -.004, 0.03 if w in [2, 3, 9] else 0.0)
# Al llevar la mira telescopica al ojo el tubo se ensancha y se acorta, para que se vea bien a traves
func al_ojo(t):
	if not mira or code % 3 != 2 or t == ojo: return
	ojo = t
	mira.scale = Vector3(1.0 + 0.45 * t, 1.0 + 0.45 * t, 1.0 - 0.80 * t)
	mira.position = Vector3(0, -0.115 * 0.45 * t, 0.056 * t)
var mira
var ojo = 0.0
func municion(parte):
	if panel: panel.material_override.set_shader_parameter("carga", parte)
var core
var mag
var slide
var grip
var tip = 0.0
var flame
var code = 0
var support_home = Transform3D.IDENTITY
var factory = FACTORY.new()
func piece(part, n = 0):
	var item = MeshInstance3D.new()
	item.mesh = factory.get_mesh(model_id, part, n)
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	return item
func mount(world, w, kit = -1, hands = false, paint = ""):
	model_id = w
	code = kit if kit >= 0 else defaults(w)
	if w == 1 and hands: fusil08()
	elif hands: otra09(w)
	else:
		core = piece(0)
		mag = piece(1)
		slide = piece(2)
		piece(3, code % 3)
		piece(4, int(code / 3) % 3)
		grip = piece(5, int(code / 9))
	tip = FACTORY.TIP[w] + [0.019, 0.102, 0.245][int(code / 3) % 3]
	if paint != "":
		var mat = core.mesh.surface_get_material(0).duplicate()
		mat.set_shader_parameter("coat", Color(paint))
		mat.set_shader_parameter("coated", true)
		core.material_override = mat
	if hands:
		operator27(w)
		if w not in [0, 8]:
			gloves09()
			forearm_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			support_home = forearm_mesh.transform
	flame = Node3D.new()
	add_child(flame)
	flame.position = Vector3(0, 0.006, -tip)
	if world and hands:
		for i in 4:
			var f = world.cone(flame, Vector3(0, 0, -.07), 0.044, 0, 0.2, "ffce65" if i else "c9ffff", 5)
			f.rotation = Vector3(-1.57 + i * 0.14, i * 0.16 * (-1 if i % 2 else 1), i)
	flame.hide()
	cycle_reload(1.0, 0.0)
	return flame
static func defaults(i):
	return [0, 1, 0, 1, 2, 1, 1, 0, 0, 7, 2][i]
var settled299 = false
func cycle_reload(t, kick):
	var resting = t >= 0.99999 and kick < 0.0002
	if resting and settled299: return
	settled299 = resting
	t = clampf(t, 0.0, 1.0)
	var i = model_id
	var lift = sin(PI * t)
	var out = smoothstep(0.09, 0.34, t) * (1.0 - smoothstep(0.48, 0.75, t))
	var fit = sin(PI * smoothstep(0.62, 0.8, t))
	var pull = sin(PI * smoothstep(0.69, 0.97, t))
	var travel = Vector3(-.038, -.249, 0.082) * out + Vector3.UP * 0.018 * fit
	var roll = -.28 * out
	var bolt = 0.052 * pull + 0.035 * kick
	var arm = Vector3(0.038 * lift, -.102 * lift, 0.232 * lift) + travel * 0.74
	mag.transform = Transform3D.IDENTITY
	slide.transform = Transform3D.IDENTITY
	mag.visible = true
	match i:
		0:
			travel = Vector3(-.018, -.224, 0.049) * out
			bolt = 0.079 * pull + 0.058 * kick
			roll = -.1 * out
		1:
			travel.z += 0.086 * out
			roll -= 0.12 * out
		2:
			travel = Vector3(0.014, -.089, 0.114) * (1.0 - smoothstep(0.11, 0.87, t))
			mag.visible = t > 0.035 and t < 0.92
			bolt = 0.093 * kick
			arm = Vector3(0.011, -.075, 0.254) * lift + Vector3.BACK * bolt
		3:
			travel = Vector3(-.109, -.293, -.049) * out; roll = -.54 * out
			arm.z -= 0.077 * lift
		4:
			travel = Vector3(-.061, -.183, 0.044) * out; bolt = 0.169 * pull + 0.022 * kick
			slide.rotation.z = 0.58 * pull
			arm.x -= 0.049 * lift
		5:
			travel = Vector3(-.22, -.236, -.049) * out
			roll = -.66 * out; slide.rotation.x = 0.56 * lift
			arm.x -= 0.15 * out
		6:
			travel = Vector3(-.01, -.214, 0.13) * out
			mag.rotation.x = -.61 * out
			arm.y -= 0.037 * out
		7:
			var fold = sin(PI * smoothstep(0.06, 0.92, t))
			slide.rotation.x = -.46 * fold
			travel = Vector3(-.012, 0.079, 0.162) * out
			arm = Vector3(0.04, -.17, 0.191) * fold; bolt = 0.0
		8:
			travel = Vector3(-.134, -.014, 0.048) * out; roll = TAU * smoothstep(0.24, 0.67, t)
			bolt = 0.0
		9:
			travel = Vector3(0.045, -.28, -.093) * out
			roll = 0.26 * out; arm.x += 0.052 * out
		10:
			var handle = sin(PI * smoothstep(0.03, 0.98, t))
			bolt = 0.178 * handle + 0.025 * kick
			slide.rotation.z = 0.81 * handle
			travel = Vector3(-.042, -.105, 0.023) * out
			arm = Vector3(0.121, -.04, 0.294) * handle
	if t > 0.001 and t < 0.999 and i not in [2, 7, 8]:

		var arc = sin(PI * smoothstep(0.26, 0.66, t))
		var catch = sin(PI * smoothstep(0.66, 0.765, t)) - .32 * sin(PI * smoothstep(0.765, 0.84, t))
		var offset = Vector3(-.074 * arc, 0.02 * catch, 0.081 * arc)
		travel += offset
		arm += offset * 0.9
		roll -= 0.29 * arc
		mag.rotation.x += 0.12 * arc
		if i in [1, 3, 6, 9]: bolt += 0.035 * sin(PI * smoothstep(0.79, 0.94, t))
	mag.position = travel
	mag.rotation.z = roll
	slide.position.z = bolt
	if forearm_mesh:
		forearm_mesh.transform = support_home
		forearm_mesh.position += arm
		forearm_mesh.rotation.z = -.22 * out - .13 * fit
		forearm_mesh.rotation.x = -.17 * out + 0.12 * fit

var forearm_mesh
static var gloves = { }
func gloves09():
	gloves[0] = modelo("izquierda")
	forearm_mesh = pieza08("izquierda")


func operator27(_design):
	gloves[1] = modelo("derecha")
	pieza08("derecha")
