extends RefCounted

const TITLES = ["VIADUCTO", "DIQUE SECO", "ANDÉN 03", "CRIPTA", "LÍNEA SUR", "MINA VIEJA"]
const X = [24.0, 34.0, 21.0, 43.0, 40.0, 28.0]
const Z = [-34.5, -17.0, -43.0, 38.0, -46.0, 9.0]
const ACCENT = ["ffd182", "ee9b4e", "41ecdf", "ffc272", "f05dcc", "ffd875"]
const WALL = ["515869", "325361", "305364", "947557", "404269", "79543a"]
const TRIM = ["b79054", "ad6946", "b9cbd0", "d8b17b", "9b76cc", "bc8651"]
const DEPTH = 4.2
const WIDTH = 2.55
var i
var x
var z
var a
var unit
var verts = PackedVector3Array()
var inks = PackedColorArray()
var uv = PackedVector2Array()
var idx = PackedInt32Array()
var blocks = 0
func solid(p, size, ang = 0.0, nav = false):
	a.wall(p, size)
	var o = a.get_child(-1)
	o.rotation.z = ang
	if not nav: o.set_meta("roof", true)
	return o
func piece(p, size, hex, angle = 0.0, collision = false, nav = false):
	var rot = Basis(Vector3.BACK, angle)
	var first = verts.size()
	var paint = Color(hex)
	var bright = paint.r > 0.92 or paint.g > 0.9
	for n in unit[0].size():
		var normal = unit[1][n]
		var pt = size * unit[0][n]
		var q = rot * pt + p
		verts.append(q)
		var strength = 1.0 if bright else clampf(0.81 + 0.19 * normal.y - .13 * normal.x + 0.06 * normal.z + 0.12 * pt.y, 0.43, 1.14)
		var ink = Color(paint.r * strength, paint.g * strength, paint.b * strength, 1.0)
		inks.append(ink)
		uv.append((Vector2(q.x, q.z) if absf(normal.y) > 0.5 else (Vector2(q.z, q.y) if absf(normal.x) > 0.5 else Vector2(q.x, q.y))) * 0.27)
	for k in unit[12]: idx.append(first + k)
	if collision: solid(p, size, angle, nav)
	blocks += 1
func emit(label, mat):
	if verts.is_empty(): return
	var arr = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_INDEX] = idx
	if mat == null: arr[Mesh.ARRAY_COLOR] = inks; arr[Mesh.ARRAY_TEX_UV] = uv
	var obj = MeshInstance3D.new()
	obj.name = label
	obj.mesh = ArrayMesh.new()
	obj.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = preload("res://Via01.gdshader")
		mat.set_shader_parameter("route", i)
		mat.set_shader_parameter("axis_z", z)
		mat.set_shader_parameter("grain", load("res://frente296/grano%d.jpg" % i))
	obj.material_override = mat
	obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(obj)
	verts = PackedVector3Array(); inks = PackedColorArray(); idx = PackedInt32Array(); uv = PackedVector2Array()
func slab(l, r, t, b):
	var f = verts.size()
	for pt in [Vector3(l, -.003, t), Vector3(r, -.003, t), Vector3(r, -.003, b), Vector3(l, -.003, b)]: verts.append(pt)
	for n in [0, 1, 2, 0, 2, 3]: idx.append(f + n)
	solid(Vector3((l + r) * 0.5, -.21, (t + b) * 0.5), Vector3(r - l, 0.42, b - t))
func open_floor():
	var map = a.maps25.map
	var w = map.w
	var h = map.h
	var viejo = a.get_node_or_null("Escenario")  # los mapas de Mapas08 ya traen el suelo abierto
	for o in viejo.get_children() if viejo else []:
		if o.get_meta("tipo", 0) == 4: o.visible = false
	for o in a.get_children():
		if not o is StaticBody3D or not o.has_meta("roof"): continue
		var shape = o.get_child(0).shape
		if shape is BoxShape3D and shape.size.x >= w * 1.99 and shape.size.z >= h * 1.99:
			o.collision_layer = 0
			o.get_child(0).disabled = true
	slab(-w, w, -h, z - WIDTH)
	slab(-w, w, z + WIDTH, h)
	slab(-w, -x - 5.0, z - WIDTH, z + WIDTH)
	slab(-x + 5.0, x - 5.0, z - WIDTH, z + WIDTH)
	slab(x + 5.0, w, z - WIDTH, z + WIDTH)
	emit("SueloDePasos", a.puente.floor299)
func label(t, p, angle):
	a.sign3(t, p, angle, 0.005, "fff0c7")
	var tag = a.get_child(-1)
	tag.visibility_range_end = 38.0
	tag.outline_size = 5
	tag.double_sided = false
func viaduct():

	piece(Vector3(0, 4.29, z), Vector3(48.38, 0.42, 4.8), WALL[i], 0, true)
	for f in [-1, 1]:
		piece(Vector3(0, 4.52, z + f * 1.88), Vector3(48.0, 0.024, 0.11), ACCENT[i])
		piece(Vector3(0, 4.86, z + f * 2.35), Vector3(48.0, 0.76, 0.18), TRIM[i], 0, true)
		piece(Vector3(0, 5.27, z + f * 2.35), Vector3(48.0, 0.1, 0.22), ACCENT[i])
		for j in range(-23, 24, 3):
			piece(Vector3(j, 4.55, z + f * 2.36), Vector3(0.22, 1.58, 0.24), "364150")
		for j in [8.0, 19.0]:
			piece(Vector3(f * j, 3.83, z), Vector3(0.41, 0.54, 5.0), "655345")
		piece(Vector3(f * 8, 5.19, z + f * 1.32), Vector3(1.5, 1.38, 1.76), "625043", 0, true)
		piece(Vector3(f * 8, 5.82, z + f * 1.32), Vector3(1.55, 0.085, 1.8), TRIM[i])
		piece(Vector3(f * 22, 7.75, z), Vector3(0.26, 0.84, 4.82), "293945")
		for side in [-1, 1]: piece(Vector3(f * 22, 5.96, z + side * 2.21), Vector3(0.24, 3.21, 0.24), TRIM[i])
		label(TITLES[0], Vector3(f * 22.15, 7.76, z), f * PI / 2)
func tunnel():
	open_floor()
	var wall = WALL[i]
	var glow = ACCENT[i]
	var trim = TRIM[i]
	var size = 2 * x - 10.0

	for f in [-1.0, 1.0]:
		var angle = f * atan(DEPTH / 10.0)
		var offset = Basis(Vector3.BACK, angle)
		var slope = Vector3(f * x, -DEPTH * 0.5, z)
		piece(slope + offset * Vector3(0, -.14, 0), Vector3(sqrt(100.0 + DEPTH * DEPTH) + 0.04, 0.28, WIDTH * 2.0), wall, angle, true)
		piece(Vector3(f * (x - 5.13), 1.65, z), Vector3(0.26, 3.34, WIDTH * 2 + 0.45), "192d38", 0.0, true, true)
		piece(Vector3(f * (x - 4.97), 2.82, z), Vector3(0.14, 0.94, WIDTH * 2 + 0.5), trim)
		piece(Vector3(f * (x - 5.3), 2.78, z), Vector3(0.115, 0.91, WIDTH * 2 + 0.53), "15232e")
		label(TITLES[i] + "   /   " + ("02" if f > 0 else "01"), Vector3(f * (x - 4.63), 2.8, z), f * PI / 2)
		for side in [-1.0, 1.0]:
			piece(slope + offset * Vector3(0, 0.015, side * 1.99), Vector3(10.76, 0.018, 0.11), glow, angle)
			piece(Vector3(f * x, -1.73, z + side * (WIDTH + 0.1)), Vector3(10.02, 5.22, 0.2), wall, 0, true, true)
			piece(Vector3(f * x, 0.89, z + side * (WIDTH + 0.1)), Vector3(10.18, 0.08, 0.26), glow)
			for j in 5:
				piece(Vector3(f * (x - 4.0 + j * 2.0), 0.4, z + side * (WIDTH + 0.1)), Vector3(0.22, 1.07, 0.28), trim)
			piece(Vector3(f * (x - 5.6), 1.56, z + side * 2.33), Vector3(0.46, 3.18, 0.3), trim)
			piece(Vector3(f * (x - 5.61), 1.6, z + side * 2.16), Vector3(0.28, 2.8, 0.09), glow)
		for j in 6:
			piece(slope + offset * Vector3(f * (3.85 - j * 1.54), 0.015, 0), Vector3(0.047, 0.018, 3.56), "b5bbac", angle)
		piece(Vector3(f * (x - 4.75), 2.82, z), Vector3(0.16, 0.93, WIDTH * 2 + 0.29), "152a32")
		piece(Vector3(f * (x - 4.81), 2.28, z), Vector3(0.43, 0.11, WIDTH * 2), glow)
	emit("Entradas", null)

	piece(Vector3(0, -DEPTH - .15, z), Vector3(size + 0.02, 0.3, 8.4), wall, 0, true)
	piece(Vector3(0, -.52, z), Vector3(size, 0.2, 8.4), "15202c", 0, true)
	for side in [-1.0, 1.0]:
		piece(Vector3(0, -2.32, z + side * 4.26), Vector3(size, 3.9, 0.22), wall, 0, true)
		piece(Vector3(0, -3.54, z + side * 4.12), Vector3(size, 0.12, 0.11), glow)
		piece(Vector3(0, -4.177, z + side * 3.2), Vector3(size, 0.028, 0.11), trim)
		for f in [-1.0, 1.0]:
			piece(Vector3(f * (x - 5.1), -2.32, z + side * 3.35), Vector3(0.24, 3.9, 1.62), wall, 0, true)
			piece(Vector3(f * (x - 6), -1.3, z + side * 3.0), Vector3(0.72, 0.32, 0.62), glow)

	piece(Vector3(0, -2.41, z), Vector3(3.65, 3.66, 1.7), trim, 0, true)
	for k in [-1.0, 1.0]:
		piece(Vector3(k * 1.85, -2.43, z), Vector3(0.09, 3.57, 1.77), wall)
		piece(Vector3(k * 1.91, -2.58, z), Vector3(0.05, 0.12, 1.78), glow)
		piece(Vector3(0, -2.34, z + k * 0.87), Vector3(3.73, 0.96, 0.07), "142935")
		label("SALIDA   ›" if k > 0 else "‹   SALIDA", Vector3(0, -2.32, z + k * 0.93), 0 if k > 0 else PI)
	for n in range(-floori((x - 6) / 5.0), floori((x - 6) / 5.0) + 1):
		var xx = n * 5.0
		for k in [-1.0, 1.0]:
			piece(Vector3(xx, -2.29, z + k * 4.0), Vector3(0.32, 3.85, 0.3), trim)
			piece(Vector3(xx, -.93, z + k * 3.58), Vector3(0.34, 0.35, 1.27), trim)
			piece(Vector3(xx, -.89, z + k * 2.16), Vector3(0.55, 0.23, 1.84), "15242c")
			piece(Vector3(xx, -1.025, z + k * 2.16), Vector3(0.29, 0.05, 1.53), "ffe2ac" if i in [3, 5] else "9df7ff")
			piece(Vector3(xx, -4.17, z + k * 2.01), Vector3(0.32, 0.024, 0.18), glow)
			if i in [3, 5]:
				for j in 3:
					var t = float(j)
					piece(Vector3(xx, -1.89 + t * 0.37, z + k * (3.74 - t * 0.42)), Vector3(0.56, 0.43, 0.72), trim if j % 2 == 0 else wall)
				piece(Vector3(xx, -3.89, z + k * 3.89), Vector3(0.78, 0.6, 0.63), trim)
			elif i == 1:
				for j in 3: piece(Vector3(xx, -2.25 + 0.15 * j, z + k * 3.809), Vector3(0.37, 0.075, 0.068), glow)
			elif i == 4:
				piece(Vector3(xx, -2.09, z + k * 3.79), Vector3(0.095, 2.31, 0.045), glow)
		piece(Vector3(xx, -.79, z), Vector3(0.33, 0.26, 8.13), trim)
	for k in [-1.0, 1.0]:
		if i == 5:
			piece(Vector3(0, -4.156, z + k * 1.19), Vector3(size, 0.081, 0.12), "453837")
		if i == 2:
			piece(Vector3(0, -2.72, z + k * 4.125), Vector3(size, 0.31, 0.1), "db592c")
			piece(Vector3(0, -2.95, z + k * 4.121), Vector3(size, 0.052, 0.1), "f2cc82")
		if i in [1, 2, 4]:
			piece(Vector3(0, -1.04, z + k * 3.61), Vector3(size, 0.15, 0.18), "272f3e")
			piece(Vector3(0, -1.21, z + k * 3.61), Vector3(size, 0.125, 0.128), trim)
func make(world):
	a = world
	i = a.maps25.current
	x = X[i]; z = Z[i]
	var mesh = BoxMesh.new()
	mesh.size = Vector3.ONE
	unit = mesh.get_mesh_arrays()
	if i == 0: viaduct()
	else: tunnel()
	emit("Galeria", null)
	if i > 0:
		var interior = a.get_child(-1)
		interior.set_script(preload("res://Interior02.gd"))
		interior.mouth = x - 5.0
		interior.center = z
	unit = null
	a = null
