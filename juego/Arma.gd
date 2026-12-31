extends Node3D
const FACTORY = preload("res://Forja292.gd")
var model_id = 0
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
func sweep(mesh, points, radii, shade):
	var tangent = Vector3.FORWARD
	for i in range(points.size() - 1):
		var dir = (points[i + 1] - points[i]).normalized()
		var edge = dir.cross(Vector3.UP if absf(dir.y) < 0.92 else Vector3.FORWARD).normalized()
		if i > 0 and tangent.dot(edge) < 0: edge = -edge
		tangent = edge
		var up = dir.cross(edge)
		for j in 12:
			for t in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				var end = i + t.x
				var theta = (j + t.y) * TAU / 12.0
				var n = cos(theta) * edge + sin(theta) * up
				mesh.set_normal(n)
				mesh.set_color(Color(shade))
				mesh.add_vertex(points[end] + n * radii[end])
func gloves09():
	if not gloves.has(0):
		var gl = SurfaceTool.new()
		gl.begin(Mesh.PRIMITIVE_TRIANGLES)

		sweep(gl, [Vector3(-.287, -.257, 0.169), Vector3(-.207, -.203, -.097), Vector3(-.142, -.13, -.278), Vector3(-.101, -.098, -.348)], [0.094, 0.081, 0.074, 0.057], "37413c")
		for j in 4:
			var q = Vector3(-.14 + 0.011 * j, -.13 + 0.008 * j, -.272 - .018 * j)
			sweep(gl, [q, q + Vector3(0.009, 0.006, -.016)], [0.077, 0.077], "30261f" if j == 2 else "191e1f")
		for j in 3:
			var cuff = Vector3(-.187 + j * 0.009, -.18 + j * 0.008, -.141 - j * 0.02)
			sweep(gl, [cuff, cuff + Vector3(0.006, 0.006, -.016)], [0.089, 0.089], "261f19" if j != 1 else "86633b")
		for j in 5:
			var seam = Vector3(-.253 + 0.015 * j, -.211 + 0.012 * j, 0.087 - .041 * j)
			sweep(gl, [seam, seam + Vector3(0.002, 0.003, -.01)], [0.093 - j * 0.001, 0.093 - j * 0.001], "242e2a")
		sweep(gl, [Vector3(-.106, -.105, -.323), Vector3(-.077, -.071, -.391), Vector3(-.047, -.063, -.453)], [0.055, 0.065, 0.044], "262a29")
		for j in 4:
			var z = -.361 - .031 * j
			var q = Vector3(-.068, -.075, z)
			sweep(gl, [q, q + Vector3(0.069, -.011, 0), q + Vector3(0.117, 0.013, 0), q + Vector3(0.13, 0.058, 0)], [0.019, 0.019, 0.016, 0.012], "222423")
		sweep(gl, [Vector3(-.103, -.067, -.362), Vector3(-.092, 0.008, -.396), Vector3(-.054, 0.039, -.451), Vector3(-.037, 0.042, -.475)], [0.032, 0.024, 0.022, 0.011], "453324")
		sweep(gl, [Vector3(-.114, -.069, -.368), Vector3(-.104, -.034, -.411)], [0.026, 0.022], "181c1a")
		gl.index()
		var m = gl.commit()
		var fabric = ShaderMaterial.new()
		fabric.shader = preload("res://Guante.gdshader")
		fabric.set_shader_parameter("atlas", preload("res://Taller09.png"))
		m.surface_set_material(0, fabric)
		gloves[0] = m
	forearm_mesh = MeshInstance3D.new()
	forearm_mesh.mesh = gloves[0]
	add_child(forearm_mesh)



func operator27(design):
	if not gloves.has(1):
		var gl = SurfaceTool.new()
		gl.begin(Mesh.PRIMITIVE_TRIANGLES)
		sweep(gl, [Vector3(0.223, -.235, 0.29), Vector3(0.131, -.176, 0.166), Vector3(0.054, -.142, 0.082), Vector3(0.046, -.098, 0.029)], [0.104, 0.09, 0.067, 0.06], "313c44")
		sweep(gl, [Vector3(0.065, -.159, 0.095), Vector3(0.052, -.089, 0.033), Vector3(0.032, -.058, -.021)], [0.059, 0.061, 0.036], "272c32")
		sweep(gl, [Vector3(0.029, -.099, 0.084), Vector3(-.039, -.055, 0.072), Vector3(-.051, -.045, -.018)], [0.031, 0.023, 0.017], "61513b")
		for i in 4:
			var q = Vector3(0.05, -.056 - i * 0.029, 0.027)
			sweep(gl, [q, q + Vector3(0.012, 0.004, -.071), q + Vector3(-.025, 0.005, -.095), q + Vector3(-.08, 0.009, -.087)], [0.018, 0.018, 0.015, 0.012], "20272c" if i != 0 else "493e32")
		for j in 4:
			var v = Vector3(0.086, -.159, 0.117) + Vector3(0.009, -.005, 0.011) * j
			sweep(gl, [v, v + Vector3(0.011, -.005, 0.012)], [0.09, 0.091], "97633a" if j == 2 else "191f24")
		gl.index()
		var mesh = gl.commit()
		var leather = ShaderMaterial.new()
		leather.shader = preload("res://Guante.gdshader")
		leather.set_shader_parameter("atlas", preload("res://Taller09.png"))
		mesh.surface_set_material(0, leather)
		gloves[1] = mesh
	var glove = MeshInstance3D.new()
	glove.mesh = gloves[1]
	glove.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glove)
