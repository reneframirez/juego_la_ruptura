extends RefCounted

const INK = "16242c"
const GRIP = "27383f"
const RIM = "78939c"
const STEEL = "435665"
const GOLD = "df9e51"
const WALNUT = "8d5036"
const TIP = [0.385, 0.98, 0.92, 0.665, 1.25, 1.095, 1.085, 0.985, 0.51, 0.746, 1.36]
const BACK = [0.129, 0.435, 0.402, 0.326, 0.483, 0.423, 0.455, 0.388, 0.146, 0.34, 0.483]
const SHADES = ["587084", "527377", "955933", "68734f", "788698", "636f4a", "97734e", "875140", "827f71", "3c555d", "9e5e39"]
const ACC = ["7ce0dc", "fbd183", "f69e54", "c1e78c", "8ddaff", "f2ba50", "d6cba3", "ffae73", "ffd897", "7bd2cb", "e7ba70"]
static var library = { }
static var primitives = { }
static var finish
var tool
var w
var main
var stripe
var low = false
func add(form, pos, scale, basis, c):
	if not primitives.has(form):
		var piece
		if form == 0: piece = BoxMesh.new()
		else:
			piece = CylinderMesh.new()
			piece.radial_segments = form
			piece.rings = 0
			piece.top_radius = 0.5; piece.bottom_radius = 0.5
			piece.height = 1.0
		primitives[form] = piece.get_mesh_arrays()
	var arrays = primitives[form]
	var col = Color(c)
	var points = arrays[Mesh.ARRAY_VERTEX]
	var normals = arrays[Mesh.ARRAY_NORMAL]
	var idx = arrays[Mesh.ARRAY_INDEX]
	tool.set_color(col)
	for i in idx:
		tool.set_normal(basis * normals[i])
		tool.add_vertex(pos + basis * (points[i] * scale))
func b(x, y, z, sx, sy, sz, c, tilt = 0.0, roll = 0.0):
	add(0, Vector3(x, y, z), Vector3(sx, sy, sz), Basis(Vector3.RIGHT, tilt) * Basis(Vector3.BACK, roll), c)
func tube(x, y, z, r, h, c, axis = 0, n = 12):
	var basis = Basis(Vector3.RIGHT, PI * 0.5) if axis == 0 else (Basis(Vector3.BACK, PI * 0.5) if axis == 1 else Basis.IDENTITY)
	add(6 if low else n, Vector3(x, y, z), Vector3(2.0 * r, h, 2.0 * r), basis, c)
func get_mesh(design, group, option = 0, cheap = false):
	var key = Vector4i(design, group, option, int(cheap))
	if library.has(key): return library[key]
	low = cheap
	w = design
	main = SHADES[w]
	stripe = ACC[w]
	tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	match group:
		0: receiver()
		1: feed()
		2: slide()
		3: optic(option)
		4: front(option)
		5: handle(option)
		6:
			receiver(); feed(); slide(); optic(option % 3); front(int(option / 3) % 3); handle(int(option / 9))
		7: rig(option)
		8: visor(option)
		9: guard(option)
		10: panel(option)
	if not finish:
		finish = ShaderMaterial.new()
		finish.shader = preload("res://Equipo.gdshader")
		finish.set_shader_parameter("atlas", preload("res://Taller09.png"))
	tool.set_material(finish)
	tool.index()
	var mesh = tool.commit()
	library[key] = mesh
	return mesh
func receiver():
	var short = w in [0, 8]
	var wood = w in [2, 7, 10]
	var heavy = w in [5, 6]
	var height = 0.084 if short else (0.142 if heavy else 0.113)
	var span = 0.236 if short else (0.385 if w in [3, 9] else 0.456)
	var z = 0.103 - span * 0.5
	var width = 0.082 if short else (0.129 if heavy else 0.108)
	var x = width * 0.5
	var base = WALNUT if wood else main
	b(0, -.016, z, width, height, span, base)
	b(0, 0.024, z, width * 0.83, 0.062, span + 0.014, INK)
	for s in [-1, 1]:
		b(s * (x - .008), 0.034, z, 0.021, 0.026, span + 0.003, main, 0, s * 0.7)
		b(s * x, 0.008, z, 0.006, 0.007, span * 0.95, RIM)
		b(s * (x + 0.002), -.018, 0.035, 0.008, 0.037, 0.095, GRIP)
		b(s * (x + 0.008), -.008, 0.028, 0.006, 0.009, 0.061, stripe, -.24)
		if not low:
			for i in 4:
				tube((x + 0.004) * s, -.032, 0.075 - i * 0.052, 0.006, 0.006, RIM, 1, 8)
			for i in 3:
				b((x + 0.004) * s, -.018, -.073 - i * 0.015, 0.008, 0.036, 0.008, INK if i else stripe, -.42)
	b(0, -.119, 0.025, 0.067, 0.195, 0.084, INK, -.237)
	b(0, -.212, 0.048, 0.075, 0.022, 0.094, GRIP, -.17)
	for j in (1 if low else 6):
		b(0, -.091 - j * 0.018, 0.02 + j * 0.0045, 0.072, 0.009, 0.085, base if j == 0 else GRIP, -.22)
	b(0, -.119, -.067, 0.032, 0.014, 0.107, INK)
	b(0, -.09, -.115, 0.031, 0.062, 0.016, INK, 0.23)
	b(0, -.085, -.045, 0.017, 0.049, 0.013, GOLD, -.27)

	if not low:
		var rear = 0.112
		b(0, 0.019, rear, width * 0.84, 0.063, 0.014, GRIP)
		b(0, 0.043, rear + 0.007, width * 0.78, 0.012, 0.009, RIM)
		for s in [-1, 1]:
			b(s * width * 0.29, 0.046, rear + 0.012, 0.011, 0.015, 0.007, stripe)
			b(s * width * 0.36, 0.043, z, 0.009, 0.012, span * 0.69, STEEL)
			for j in 3:
				b(s * width * 0.31, 0.016 - j * 0.01, rear + 0.008, 0.023, 0.005, 0.009, INK)
		b(0, 0.019, rear + 0.009, width * 0.29, 0.014, 0.01, INK)
		b(0, 0.019, rear + 0.015, width * 0.16, 0.005, 0.006, "7eeeed")
		for j in (3 if short else 6):
			b(0, 0.057, 0.067 - j * 0.016, width * 0.71, 0.008, 0.008, STEEL if j else stripe)
		if w in [1, 3, 5, 6, 9]:
			b(-x - .005, -.013, -.17, 0.009, 0.049, 0.115, INK)
			for j in 4: b(-x - .011, -.008, -.13 - j * 0.022, 0.008, 0.039, 0.01, stripe if j == 0 else main, 0.32)
	var muzzle = TIP[w]
	var end = muzzle - .045
	if w == 7:
		for s in [-1, 1]:
			tube(s * 0.036, 0.012, -(end + 0.21) * 0.5, 0.035, end - .21, STEEL)
			tube(s * 0.036, 0.012, -end, 0.037, 0.026, GOLD)
		b(0, 0.043, -.576, 0.016, 0.014, 0.67, INK)
		b(0, -.039, -.471, 0.129, 0.054, 0.363, WALNUT)
	else:
		tube(0, 0.004, -(end + 0.113) * 0.5, 0.029 if w not in [2, 8] else 0.035, end - .113, INK)
		if w in [0, 8]:
			b(0, -.018, -.184, 0.073, 0.053, 0.133, main)
			for j in 4: b(0, -.048, -.143 - j * 0.028, 0.067, 0.013, 0.016, INK)
		if w == 2:
			tube(0, -.046, -.556, 0.026, 0.58, STEEL)
			for i in 5:
				tube(-.068, -.008, 0.051 - .047 * i, 0.019, 0.099, "ab412b", 2)
				tube(-.068, 0.043, 0.051 - .047 * i, 0.02, 0.014, GOLD, 2)
	if short: return
	var reach = BACK[w]
	if wood:
		b(0, -.038, 0.219, 0.088, 0.104, 0.29, WALNUT, 0.24)
		b(0, -.064, reach - .078, 0.096, 0.167, 0.158, main, -.08)
		b(0, 0.017, reach - .092, 0.081, 0.033, 0.16, WALNUT)
	else:
		tube(0, 0.009, (reach + 0.088) * 0.5, 0.039, reach - .088, STEEL)
		b(0, 0.022, reach - .102, 0.098, 0.079, 0.183, main)
		b(0, -.057, reach - .103, 0.046, 0.033, 0.208, GRIP, 0.59)
		b(0, -.018, reach - .03, 0.084, 0.17, 0.049, main)
		b(0, 0.058, reach - .113, 0.076, 0.021, 0.134, INK)
	b(0, -.041, reach, 0.098, 0.209, 0.029, INK, -.08)
	if w not in [2, 7]:
		var length = [0.0, 0.43, 0.0, 0.239, 0.45, 0.392, 0.398, 0.0, 0.0, 0.28, 0.403][w]
		var t = -.317 - length * 0.5
		b(0, -.002, t, 0.105, 0.093, length, base)
		b(0, 0.045, t, 0.071, 0.018, length, STEEL)
		for s in [-1, 1]:
			b(0.055 * s, -.023, t, 0.012, 0.019, length * 0.96, INK)
			b(0.063 * s, -.023, t, 0.006, 0.007, length * 0.48, stripe)
			for i in (2 if low else int(length / 0.038)):
				b(0.054 * s, 0.016, -.332 - i * 0.038, 0.011, 0.035, 0.021, INK, -.38)
		if w in [4, 10, 5]:
			for s in [-1, 1]:
				b(s * 0.052, -.065, t - .007, 0.019, 0.022, length * 0.92, INK, -.14)
				b(s * 0.052, -.085, t - .16, 0.031, 0.041, 0.054, STEEL)
		if w == 6: b(0, -.054, -.52, 0.094, 0.037, 0.345, WALNUT)
		if w == 9:
			tube(0, 0.004, -.661, 0.062, 0.163, GRIP, 0, 16)
			for j in 4: tube(0, 0.004, -.607 - j * 0.03, 0.064, 0.009, main)
		if w == 5:
			b(0, 0.033, -.1, 0.135, 0.058, 0.356, main)
			for j in 6: tube(-.071 - j * 0.016, 0.011, -.179, 0.009, 0.106, GOLD)
	if not low:
		for i in range(8 if w in [2, 7] else 14): b(0, 0.06, 0.058 - i * 0.024, 0.071, 0.012, 0.014, STEEL)
		for s in [-1, 1]:
			b(s * x, 0.014, -.24, 0.01, 0.035, 0.15, INK)
			b(s * (x + 0.003), 0.014, -.23, 0.011, 0.026, 0.078, RIM)
			for i in 4: b(s * (x + 0.01), 0.014, -.259 + i * 0.014, 0.004, 0.014, 0.004, GRIP)
func feed():
	if w == 2:
		tube(0, -.062, -.212, 0.021, 0.107, "b13a25")
		tube(0, -.062, -.155, 0.023, 0.012, GOLD)
	elif w == 7:
		for s in [-1, 1]:
			tube(s * 0.032, 0.013, -.31, 0.026, 0.141, "993923")
			tube(s * 0.032, 0.013, -.236, 0.027, 0.014, GOLD)
	elif w == 8:
		tube(0, 0.015, -.122, 0.073, 0.14, STEEL, 0, 16)
		for i in 8:
			var a = i * PI * 0.25
			tube(0.055 * cos(a), 0.015 + 0.055 * sin(a), -.122, 0.014, 0.133, INK)
			tube(0.048 * cos(a), 0.015 + 0.048 * sin(a), -.051, 0.011, 0.01, GOLD)
	elif w == 5:
		b(-.032, -.153, -.207, 0.201, 0.186, 0.189, "576348")
		b(-.032, -.065, -.207, 0.211, 0.034, 0.202, GRIP)
		for i in 3: b(-.032, -.116 - .052 * i, -.207, 0.208, 0.014, 0.195, INK)
		b(-.132, -.141, -.207, 0.008, 0.038, 0.079, GOLD)
	elif w == 0:
		b(0, -.149, 0.032, 0.058, 0.184, 0.063, GRIP, -.19)
		b(0, -.237, 0.05, 0.074, 0.023, 0.085, main)
	else:
		var span = [0.0, 0.238, 0.0, 0.251, 0.139, 0.0, 0.177, 0.0, 0.0, 0.205, 0.107][w]
		var deep = 0.064 if w in [3, 9] else 0.115
		var bend = [0.0, 0.22, 0.0, -.135, 0.06, 0.0, 0.14, 0.0, 0.0, -.28, 0.0][w]
		var z = -.18 - span * 0.46 * sin(bend)
		b(0, -.044 - span * 0.5, z, 0.072, span, deep, GRIP, bend)
		if not low:
			b(0, -.061 - span * 0.72, -.18 - (span * 0.72 + 0.017) * sin(bend), 0.078, 0.016, deep + 0.008, stripe, bend)
			b(-.039, -.046 - span * 0.45, z, 0.007, span * 0.46, deep * 0.23, INK, bend)
			for pin in 3:
				var h = span * (0.29 + pin * 0.13)
				b(-.043, -.044 - h, -.18 - h * sin(bend), 0.004, 0.007, deep * 0.154, GOLD, bend)
		b(0, -.04 - span, z - sin(bend) * span * 0.5, 0.081, 0.025, deep + 0.011, main, bend)
		for j in 3: b(0, -.092 - j * 0.034, -.18 - (0.048 + j * 0.034) * sin(bend), 0.075, 0.008, deep + 0.001, INK, bend)
func slide():
	if w in [0, 8]:
		var z = -.13 if w == 0 else -.301
		b(0, 0.027, z, 0.092, 0.069, 0.443 if w == 0 else 0.261, main)
		for i in 6: b(0, 0.028, z + 0.113 - i * 0.017, 0.098, 0.056, 0.009, INK, 0.25)
		b(0, 0.048, z - .039, 0.095, 0.017, 0.106, STEEL)
	elif w == 2:
		tube(0, -.024, -.481, 0.069, 0.265, WALNUT)
		for j in 9: tube(0, -.024, -.364 - j * 0.029, 0.072, 0.009, "512d23")
	elif w == 7:
		b(0, 0.036, -.21, 0.136, 0.045, 0.241, STEEL)
		b(0, 0.061, -.106, 0.043, 0.022, 0.064, GOLD)
	else:
		b(0.056, 0.017, -.151, 0.032, 0.034, 0.146, RIM)
		tube(0.085, 0.017, -.096, 0.014, 0.08, INK, 1)
		if w in [4, 10]:
			b(0.115, -.005, -.085, 0.114, 0.024, 0.029, STEEL, 0, -.62)
			tube(0.16, -.037, -.085, 0.029, 0.046, GOLD)
func optic(n):
	if n == 0:
		for s in [-1, 1]:
			b(s * 0.029, 0.081, 0.012, 0.017, 0.05, 0.033, INK)
			b(s * 0.029, 0.098, 0.031, 0.008, 0.009, 0.004, "93ffdd")
		b(0, 0.073, -TIP[w] + 0.119, 0.009, 0.058, 0.015, STEEL)
		b(0, 0.104, -TIP[w] + 0.119, 0.008, 0.008, 0.012, stripe)
	elif n == 1:
		b(0, 0.065, -.025, 0.122, 0.023, 0.111, INK)
		for s in [-1, 1]:
			b(s * 0.057, 0.114, -.015, 0.012, 0.091, 0.03, GRIP)
			b(s * 0.055, 0.12, 0.002, 0.009, 0.042, 0.006, stripe)
			b(s * 0.045, 0.162, -.015, 0.012, 0.04, 0.033, STEEL, 0, s * 0.88)
		b(0, 0.173, -.015, 0.073, 0.012, 0.031, STEEL)
	else:
		b(0, 0.064, -.078, 0.089, 0.024, 0.233, INK)
		var count = 10 if low else 20
		for j in count:
			var a = TAU * j / count
			b(0.054 * cos(a), 0.115 + 0.054 * sin(a), -.082, 0.011, 0.346 / count, 0.254, GRIP, 0, a)
			for z in [0.049, -.216]:
				b(0.061 * cos(a), 0.115 + 0.061 * sin(a), z, 0.022, 0.41 / count, 0.039, STEEL if j % 3 else main, 0, a)
		tube(0, 0.181, -.071, 0.024, 0.041, INK, 2)
		tube(0, 0.194, -.071, 0.025, 0.009, stripe, 2)
		tube(0.069, 0.115, -.067, 0.024, 0.046, INK, 1)
func front(n):
	for s in ([-1, 1] if w == 7 else [0]):
		var x = s * 0.036
		var r = 0.038 if w != 7 else 0.034
		var z = -TIP[w]
		tube(x, 0.005, z + 0.021, r, 0.069, STEEL)
		tube(x, 0.005, z - .015, r * 0.74, 0.007, INK)
		if n == 1:
			for i in 3:
				tube(x, 0.005, z - .022 - i * 0.031, r * 1.2, 0.02, GRIP)
				b(x, 0.005, z - .025 - i * 0.031, 0.039, 0.061, 0.032, STEEL)
		elif n == 2:
			tube(x, 0.005, z - .114, r * 1.28, 0.236, INK, 0, 16)
			for i in 6: tube(x, 0.005, z - .029 - i * 0.031, r * 1.32, 0.009, STEEL if i else GOLD)
			tube(x, 0.005, z - .225, r * 1.31, 0.023, GRIP)
func handle(n):
	var short = w in [0, 8]
	var z = 0.025 if short else -.426
	if n == 1:
		if not short: b(0, -.112, z, 0.054, 0.163, 0.067, INK, 0.16)
		for j in 4: b(0, -.097 - j * 0.023, z + 0.004 * j, 0.077, 0.011, 0.088, main, 0.1)
	elif n == 2:
		for s in [-1, 1]:
			b(s * (0.039 if short else 0.06), -.091 if short else -.032, z, 0.009, 0.047, 0.084, stripe, -.38)
		b(0, -.222 if short else -.064, z, 0.094, 0.017, 0.099, INK)
	else: b(0, -.067 if not short else -.137, z, 0.068, 0.018, 0.067, GRIP)


func rig(role):
	var plate = ["25506a", "754231", "4f3966", "25473e"][w]
	var c = ["7de5f3", "ff984b", "d5a6ff", "a8e897"][w]
	for s in [-1, 1]:
		b(s * 0.138, 0.019, 0.156, 0.109, 0.198, 0.079, plate, 0, s * 0.21)
		b(s * 0.15, 0.062, 0.199, 0.086, 0.02, 0.015, c, 0, s * 0.21)
		for j in 3: b(s * 0.138, 0.009 - .03 * j, 0.201, 0.084, 0.009, 0.013, INK)
	if role == 0:
		b(0.157, 0.099, -.203, 0.103, 0.257, 0.096, INK)
		tube(0.159, 0.331, -.204, 0.009, 0.291, STEEL, 2)
		tube(0.159, 0.466, -.204, 0.015, 0.029, c, 2)
		b(-.101, -.032, 0.213, 0.125, 0.147, 0.032, GRIP)
		for i in 3: b(-.1, 0.008 - .033 * i, 0.231, 0.069 - .015 * i, 0.01, 0.005, c)
	elif role == 1:
		b(0, 0.014, -.226, 0.321, 0.418, 0.145, plate)
		b(0, 0.121, -.309, 0.331, 0.076, 0.032, INK)
		for i in 3: b(0, 0.053 - i * 0.072, -.303, 0.316, 0.033, 0.012, c if i == 0 else GRIP)
		tube(0.254, 0.053, -.211, 0.064, 0.398, "495049", 2)
		for i in 5: b(0.013, -.143 + i * 0.057, 0.196, 0.095, 0.035, 0.065, GOLD, -.05)
	else:
		b(0, 0.006, 0.217, 0.141, 0.132, 0.04, "e0d5b4")
		for i in 2: b(0, 0.006, 0.241, 0.029 if i else 0.096, 0.094 if i else 0.031, 0.012, "b34937")
		for s in [-1, 1]:
			tube(s * 0.178, 0.006, -.213, 0.072, 0.366, plate, 2)
			for j in [-1, 1]: tube(s * 0.178, j * 0.11, -.213, 0.074, 0.037, "d9dbbe", 2)
func visor(role):
	var c = ["79f2ff", "ffb670", "d9aeff", "b2ecaf"][w]
	var shade = ["203746", "67412f", "49385e", "334940"][w]
	b(0, 0.084, 0.133, 0.247, 0.064, 0.066, INK)
	b(0, 0.124, 0.137, 0.244, 0.016, 0.077, shade, -.26)
	for side in [-1, 1]:
		b(side * 0.151, 0.06, 0.01, 0.028, 0.097, 0.077, GRIP)
		b(side * 0.166, 0.062, 0.018, 0.008, 0.027, 0.051, c)
		b(side * 0.094, 0.012, 0.137, 0.023, 0.07, 0.061, shade, 0, -.45 * side)
	b(-.157, 0.014, 0.098, 0.015, 0.015, 0.17, INK, -.37)
	b(-.125, -.015, 0.173, 0.074, 0.027, 0.025, GRIP)
	for s in [-1, 1]:
		b(s * 0.056, 0.09, 0.171, 0.096, 0.032, 0.012, c, 0, s * 0.095)
		b(s * 0.131, 0.058, 0.082, 0.031, 0.108, 0.091, shade, 0, s * 0.22)
		b(s * 0.04, 0.022, 0.143, 0.064, 0.065, 0.064, GRIP, 0, s * 0.34)
		for i in 3: b(s * 0.037, 0.008 + i * 0.014, 0.177, 0.038, 0.006, 0.008, INK)
	if role == 1:
		b(0, 0.156, 0.115, 0.259, 0.035, 0.109, shade)
		for s in [-1, 1]:
			tube(s * 0.047, 0.161, 0.17, 0.038, 0.085, INK)
			tube(s * 0.047, 0.161, 0.214, 0.027, 0.009, c)
	elif role == 2: b(0, 0.151, 0.104, 0.267, 0.033, 0.124, "ecdfbc")
	else: b(0, 0.135, 0.143, 0.264, 0.022, 0.097, shade, -.14)
func guard(side):
	var ink = ["83e8ff", "ff9b48", "ce91dd", "9ad18b"][w]
	b(0, 0.078, 0.004, 0.179, 0.164, 0.189, GRIP)
	b(0, 0.092, 0.002, 0.19, 0.068, 0.197, STEEL if side == 0 else INK)
	b(0, 0.067, 0.002, 0.195, 0.016, 0.201, ink)
	for s in [-1, 1]: b(s * 0.096, 0.114, 0.013, 0.01, 0.02, 0.093, ink, 0.0, 0.05 * s)
func panel(material):
	var wood = material == 0
	for n in 4:
		var z = (n - 1.5) * 0.535
		b(0, 0, z, 0.136, 0.493, 0.523, ["945b38", "81462b"][n % 2] if wood else STEEL)
		for s in [-1, 1]:
			b(0.075 * s, 0, z, 0.024, 0.422, 0.445, "a3643b" if wood else GRIP)
			b(0.092 * s, 0, z, 0.014, 0.039, 0.312, "efb264" if wood else "82d5df")
	for z in [-.96, 0.96]:
		b(0, 0, z, 0.222, 0.507, 0.091, INK)
		for s in [-1, 1]:
			for y in [-.17, 0.17]: tube(0.114 * s, y, z, 0.022, 0.017, RIM, 1, 8)
