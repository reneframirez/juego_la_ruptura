extends RefCounted
const C = preload("res://Catalogo28.gd")
var cache = { }
var st
var shapes = { }
var mat
var conifer294 = { }
const STEEL = "42515a"
const INK = "17222a"
const WOOD = "945c37"
const COPPER = "df803b"
const IVORY = "dec9a5"
const PAINT = ["cc693c", "3b7871", "51647c", "bc8149", "b4a690", "99483b", "627555"]
func part(p, size, tint, rot = Vector3.ZERO, model = 0):
	if not shapes.has(model):
		var mesh
		if model == 0: mesh = BoxMesh.new(); mesh.size = Vector3.ONE
		elif model == 3: mesh = SphereMesh.new(); mesh.radius = 0.5; mesh.height = 1.0; mesh.radial_segments = 9; mesh.rings = 4
		else:
			mesh = CylinderMesh.new()
			mesh.radial_segments = 12 if model == 1 else 7
			mesh.height = 1.0
			mesh.rings = 1
			mesh.top_radius = 0.5 if model == 1 else (0.16 if model == 4 else 0.02)
			if model == 4:
				mesh.rings = 0
				mesh.cap_top = false
				mesh.cap_bottom = false
			mesh.bottom_radius = 0.5
		shapes[model] = mesh.get_mesh_arrays()
	var a = shapes[model]
	var b = Basis.from_euler(rot)
	var color = Color(tint)
	var v = a[Mesh.ARRAY_VERTEX]
	var normals = a[Mesh.ARRAY_NORMAL]
	for i in a[Mesh.ARRAY_INDEX]:
		if model == 4: st.set_uv(Vector2(-1.0, -1.0))
		st.set_color(color)
		st.set_normal(b * normals[i])
		st.add_vertex(p + b * (v[i] * size))
func box(x, y, z, w, h, l, tint, rot = 0.0):
	part(Vector3(x, y, z), Vector3(w, h, l), tint, Vector3(rot, 0, 0))
func cylinder(x, y, z, w, h, l, col, kind = 1):
	part(Vector3(x, y, z), Vector3(w, h, l), col, Vector3.ZERO, kind)
func create(parent, key, p = Vector3.ZERO, angle = 0.0):
	if not cache.has(key):
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var code = key.get_slice("_", 0)
		var idx = int(key.get_slice("_", 1))
		match code:
			"radio293": post293(idx)
			"puesto294": supply294(idx)
			"auto": motor(idx)
			"casa": house(idx)
			"carga", "molino", "tubo", "nivel", "peldaños", "tunel", "restos": layers(code, idx)
			"pieza": structure(idx)
			"bicho": critter(idx)
			"pino": pine(idx)
			"torre": landmark(idx)
			"arma": weapon(idx)
			_: loot(idx)
		st.index()
		cache[key] = st.commit()
		if not mat:
			mat = ShaderMaterial.new()
			mat.shader = preload("res://Cordillera28.gdshader")
			mat.set_shader_parameter("grain", load("res://Concrete034_1K-JPG_Color.jpg"))
	var m = MeshInstance3D.new()
	parent.add_child(m)
	m.mesh = cache[key]
	if key.begins_with("pino_"):
		if not conifer294.has(key):
			var leaves = ShaderMaterial.new()
			leaves.shader = preload("res://huellas/Abeto.gdshader")
			leaves.set_shader_parameter("needles", load("res://huellas/pino.png"))
			leaves.set_shader_parameter("seco", key == "pino_1")
			conifer294[key] = leaves
		m.material_override = conifer294[key]
	elif key in ["auto_0", "auto_1", "auto_4", "auto_5"]:
		m.mesh = preload("res://Chatarra07.gd").malla(int(key.right(1)), int(key.right(1)))
		m.material_override = preload("res://Chatarra07.gd").material(0.25)
	else: m.material_override = mat
	m.position = p
	m.rotation.y = angle
	m.visibility_range_end = 158
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
func house(t):
	var skin = PAINT[t % 7]
	box(0, 0.046, 0, 10.2, 0.11, 8.2, WOOD)
	box(0, 1.6, -4, 10, 3.2, 0.2, skin)
	for side in [-1, 1]:
		box(side * 5, 1.6, 0, 0.22, 3.2, 8, skin)
		box(side * 3, 1.6, 4, 4.0, 3.2, 0.21, skin)
		box(side * 3, 1.7, 4.13, 2.15, 1.22, 0.08, "34515c")
		for h in [1.04, 2.34, 1.72]: box(side * 3, h, 4.2, 2.4, 0.076, 0.1, IVORY)
		for dx in [-1.13, 0, 1.13]: box(side * 3 + dx, 1.7, 4.22, 0.08, 1.4, 0.1, IVORY)
		for j in 3: box(side * 3, 0.27 + j * 0.19, 4.13, 4, 0.075, 0.07, WOOD)
		for dx in [1.02, 4.97]: box(side * dx, 1.64, 4.13, 0.2, 3.3, 0.32, IVORY)
		box(0, 3.93, side * 2.32, 11.4, 0.19, 4.96, STEEL, side * 0.29)
		for i in range(-11, 12): box(i * 0.49, 4.01, side * 2.32, 0.055, 0.086, 4.97, "7a8178", side * 0.29)
		for j in range(6): box(0, 3.3 + j * 0.205, side * 0.01, 10.0, 0.21, 8.1 - j * 1.35, skin)
		box(side * 4.95, 1.61, -4, 0.25, 3.22, 0.3, IVORY)
	box(0, 2.97, 4, 2.2, 0.6, 0.2, skin)
	box(0, 3, 4.21, 4.28, 0.63, 0.12, INK)
	box(0, 3.36, 4.23, 4.52, 0.074, 0.52, COPPER)
	box(0, 2.6, 4.2, 0.82, 0.052, 0.33, "ffcc65")
	box(-2, 4.54, -1.3, 0.6, 1.7, 0.66, "6c5047")
	box(-2, 5.4, -1.3, 0.8, 0.16, 0.82, INK)
	for i in range(-4, 5): box(i * 1.03, 0.104, 0, 0.025, 0.008, 8, INK)
	for i in [-1, 1]:
		box(i * 4, 1.08, 0, 0.4, 2.16, 3.2, STEEL)
		for h in [0.16, 0.66, 1.18, 1.72, 2.21]:
			box(i * 3.76, h, 0, 1, 0.065, 3.32, IVORY)
			for j in [-1, 0, 1]: box(i * 3.66, h + 0.19, j, 0.44, 0.32, 0.6, PAINT[(j + t + 3) % 7])
	box(0.1, 1, -3.4, 6, 0.1, 1.1, IVORY)
	for i in [-1, 1]: box(i * 2.8, 0.53, -3.4, 0.18, 1, 0.86, WOOD)
	box(0, 1.37, -3.45, 1.2, 0.6, 0.6, STEEL)
	box(0.05, 1.38, -3.13, 0.98, 0.42, 0.04, "57b199")
func motor(t):
	bike(t) if t in [2, 3] else car(t)
func wheel(x, y, z, r, wide):
	for k in [-1, 1]:
		for j in [0, 1, 2]:
			part(Vector3(k * (x + j * 0.012), y, z), Vector3(r * [2.0, 1.26, 0.53][j], wide + j * 0.025, r * [2.0, 1.26, 0.53][j]), [INK, "a2a2a0", STEEL][j], Vector3(0, 0, PI * 0.5), 1)
func car(t):
	var paint = PAINT[t]
	var h = 1.06 if t in [0, 5, 4] else 0.85
	box(0, h * 0.72, 0, 2.02, 0.7, 4.64, paint)
	box(0, h * 0.57, 0, 2.04, 0.095, 4.65, INK)
	for k in [-1, 1]:
		box(1.028 * k, h * 0.81, -.48, 0.06, 0.41, 0.51, IVORY)
		box(1.07 * k, h * 0.85, -.48, 0.016, 0.23, 0.33, STEEL)
		box(0.73 * k, h + 0.23, -1.55, 0.08, 0.026, 0.85, INK)
		box(0.94 * k, h + 0.04, -1.9, 0.22, 0.22, 0.7, INK)
		box(k * 1.035, h + 0.07, 0.32, 0.032, 0.065, 1.6, STEEL)
		box(k * 1.05, h + 0.09, -.55, 0.082, 0.58, 0.053, INK)
		for z in [-1.55, 1.55]: box(k * 1.025, h - .33, z, 0.107, 0.12, 0.91, STEEL)
	box(0, h * 0.41, 0, 1.74, 0.24, 4.2, INK)
	box(0, h + 0.17, -1.71, 2.0, 0.15, 1.28, paint, -.06)
	var back = 0.54 if t == 0 else (1.98 if t in [4, 5] else 1.4)
	var top = h + 1.14 if t == 4 else h + 0.93
	box(0, top, (back - .87) / 2, 2.02, 0.16, back + 1.0, paint)
	box(0, (top + h + 0.1) * 0.5, -1.04, 1.93, top - h, 0.08, "274351", -.34)
	box(0, (top + h + 0.1) * 0.5, back, 1.9, top - h, 0.08, "344f55")
	for j in [-1, 1]:
		box(j * 0.935, (top + h) * 0.5, -1.04, 0.107, top - h + 0.1, 0.13, paint, -.34)
		for k in [0.07, back]: box(j * 0.94, (top + h) * 0.5, k, 0.125, top - h, 0.13, paint)
		box(j * 0.95, h + 0.13, 0.37, 0.135, 0.18, 3.43, paint)
		box(j * 0.36, h + 0.31, -.12, 0.52, 0.69, 0.26, INK, -.22)
		box(j * 0.36, h + 0.22, 0.015, 0.37, 0.58, 0.14, WOOD, -.22)
		box(j * 1.12, h + 0.49, -.86, 0.3, 0.16, 0.16, INK)
		box(j * 1.022, h - .04, 0.04, 0.046, 0.08, 0.28, IVORY)
		for k in [-1, 1]:
			box(j * 0.725, h - .04, 2.34 * k, 0.4, 0.21, 0.06, "ffec9f" if k < 0 else "fc502a")
			box(0, h - .43, 2.35 * k, 2.08, 0.17, 0.19, STEEL)
		if t == 4: box(j * 0.92, h + 0.54, 1.12, 0.19, 0.96, 1.95, paint)
		if t == 0: box(j * 0.91, h + 0.27, 1.46, 0.15, 0.41, 1.76, paint)
	if t == 0:
		box(0, h + 0.12, 1.5, 1.72, 0.05, 1.56, STEEL)
		box(0, h + 0.3, 2.22, 1.94, 0.36, 0.2, paint)
	for i in 5: box(0, h - .23 + i * 0.075, -2.36, 0.86, 0.045, 0.065, INK)
	for k in [-1, 1]:
		wheel(0.95, 0.46, k * 1.5, 0.47, 0.32)
		box(0, h - .18, k * 2.414, 0.48, 0.135, 0.019, "e8d099")
func bike(t):
	for k in [-1, 1]: wheel(0.014, 0.39, 0.9 * k, 0.4, 0.11 if t == 2 else 0.21)
	box(0, 0.64, 0, 0.12, 0.19, 1.8, COPPER)
	box(0, 0.94, -.72, 0.11, 1.05, 0.12, STEEL, 0.23)
	box(0, 1.43, -.81, 0.93, 0.1, 0.1, INK)
	box(0, 0.96, 0.33, 0.33, 0.16, 0.8, INK)
	if t == 3: box(0, 0.86, -.24, 0.46, 0.6, 0.8, "ae4432")
func supply294(i):
	var color = preload("res://Cuenca26.gd").COLOR[i]
	var case_color = "34484a" if i != 3 else "98372c"
	var h = 1.12 if i >= 7 else 0.59
	box(0, h * 0.5, 0, 1.12, h, 0.78, case_color)
	box(0, h, 0, 1.17, 0.11, 0.84, "2c302e")
	for k in [-1, 1]:
		box(k * 0.36, h + 0.061, 0, 0.08, 0.016, 0.85, "bdb4a3")
		box(0, h * 0.72, k * 0.398, 0.43, 0.11, 0.027, color)
	if i >= 10:
		box(0, h + 0.3, 0, 0.74, 0.49, 0.45, "222e33")
		box(0, h + 0.31, 0.235, 0.54, 0.29, 0.037, color)
		box(-.32, h + 0.95, 0, 0.032, 1.26, 0.032, "687577")
func pine(t):

	cylinder(0, 4.04, 0, 0.52, 8.14, 0.52, WOOD, 4)
	for j in 3:
		var theta = j * PI / 3.0
		var forward = Vector3(sin(theta), 0, cos(theta))
		var right = Vector3(cos(theta), 0, -sin(theta))
		for uv in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_color(Color.WHITE)
			st.set_uv(uv)
			st.set_normal(forward)
			st.add_vertex(Vector3.UP * (10.91 - uv.y * (9.21 - j * 0.27)) + right * (uv.x - .5) * (5.43 + 0.24 * j))
func loot(t):
	if t == 1:
		cylinder(0, 0.36, 0, 1.14, 0.8, 1.25, "736c67", 3)
		cylinder(0.44, 0.22, 0.24, 0.75, 0.44, 0.79, "a29382", 3)
	elif t == 2:
		for i in 5: cylinder(0.24 * sin(i * 2), 0.35, 0.24 * cos(i * 2), 0.4, 0.77, 0.38, "749649", 2)
		for i in 4: cylinder(0.24 * sin(i * 2), 0.59, 0.21 * cos(i * 2), 0.105, 0.105, 0.105, "d45038", 3)
	else:
		box(0, 0.38, 0, 1.16, 0.76, 0.77, PAINT[t % 7])
		box(0, 0.77, 0, 1.22, 0.1, 0.81, INK)
		for i in [-1, 1]: box(i * 0.37, 0.43, 0.4, 0.114, 0.3, 0.075, IVORY)
		box(0, 0.44, 0.4, 0.42, 0.13, 0.07, "ffb747")
func weapon(t):
	if t in [37, 38]:
		for j in range(-3, 4): box(0, 0.135 * j, 0.007 * j * j, 0.043, 0.18, 0.045, WOOD, -.102 * j)
		box(0, 0, 0.12, 0.008, 0.96, 0.008, IVORY)
		box(0, 0, -.35, 0.023, 0.021, 1.1, WOOD)
		if t == 38: box(0, -.14, 0.0, 0.14, 0.16, 0.94, STEEL)
		return
	box(0, 0.18, 0, 0.057, 0.88, 0.06, WOOD)
	box(0, -.18, 0, 0.072, 0.22, 0.072, INK)
	if t in [25, 27, 26]: box(0.04, 0.56, 0, 0.32, 0.18, 0.07, STEEL)
	elif t != 32: box(0, 0.55, 0, 0.077, 0.52, 0.041, "bcc1b6")
func critter(t):
	if t >= 6:
		var paint = PAINT[t % 7]
		box(0, 1.14, 0, 0.55, 0.74, 0.38, paint)
		box(0, 1.731, 0, 0.31, 0.39, 0.34, "ac795b")
		box(0, 1.945, 0.03, 0.36, 0.12, 0.45, INK)
		box(0, 1.79, 0.185, 0.31, 0.074, 0.05, STEEL)
		box(0, 1.23, -.22, 0.46, 0.76, 0.26, WOOD)
		for side in [-1, 1]:
			box(side * 0.15, 0.45, 0, 0.22, 0.89, 0.24, STEEL)
			box(side * 0.155, 0.083, 0.05, 0.246, 0.162, 0.39, INK)
			box(side * 0.353, 1.16, 0.08, 0.16, 0.67, 0.21, paint, -.36)
			box(side * 0.353, 0.87, 0.2, 0.174, 0.31, 0.19, "ae866b", 1.0)
		if t == 8: box(0, 0.98, 0.38, 0.82, 0.15, 0.13, INK)
	else:
		var c = ["9d7d64", "996344", "788e8c", "475b67", "b08f61", "817b6f"][t]
		cylinder(0, 0.76, 0, 0.62, 0.65, 1.27, c, 3)
		cylinder(0, 1.11, 0.65, 0.41, 0.5, 0.54, c, 3)
		box(0, 1.1, 0.92, 0.27, 0.18, 0.25, INK)
		for k in [-1, 1]:
			for j in [-1, 1]: box(0.17 * k, 0.33, j * 0.39, 0.125, 0.66, 0.145, INK)
			cylinder(k * 0.123, 1.4, 0.54, 0.16, 0.57 if t < 2 else 0.3, 0.17, c, 2)
			if t == 3: box(k * 0.51, 0.84, 0.03, 0.94, 0.075, 0.55, INK)
			if t == 1: part(Vector3(k * 0.26, 1.61, 0.53), Vector3(0.063, 0.78, 0.062), IVORY, Vector3(0, 0, -k * 0.47))
func landmark(t):
	for k in [-1, 1]:
		for j in [-1, 1]: box(k * 2, 6, j * 2, 0.28, 12, 0.28, STEEL)
	for j in 6: box(0, 1 + j * 2, 0, 4.2, 0.12, 4.2, STEEL)
	if t % 3 == 1:
		cylinder(0, 11.3, 0, 7, 7, 7, COPPER)
		cylinder(0, 16, 0, 7.4, 3, 7.4, STEEL, 2)
	elif t % 3 == 0:
		box(0, 13, 0, 5.55, 3.7, 5.55, WOOD)
		box(0, 14, 0, 5.6, 1.21, 5.6, INK)
		cylinder(0, 16, 0, 9, 3, 9, STEEL, 2)
	else:
		cylinder(0, 18, 0, 0.28, 16, 0.28, IVORY)
		for j in 5: box(0, 12 + j * 3, 0, 5.0 - j, 0.24, 0.25, "f56039")
func structure(t):
	var d = C.DIM[t]
	var w = d[0]
	var h = d[1]
	var l = d[2]
	var tint = STEEL if t in [16, 17, 18, 19, 21, 24, 27, 28, 31] else WOOD
	if t in [0, 4, 6]:
		for j in 10: box(0, h * 0.5, j * 0.3 - 1.35, w, h, 0.297, WOOD if j % 2 else "865334")
		for k in [-1, 1]: box(k, 0, 0, 0.14, 0.15, 3, STEEL)
	elif t in [1, 2, 3, 7, 8, 9, 21, 24, 25]:
		if t == 3:
			box(0, h * 0.5, 0, w, h, 0.08, "447a8b")
			for j in range(-3, 4): box(j * 0.45, h * 0.5, 0, 0.041, h, 0.145, IVORY)
		elif t == 8:
			for j in 13: cylinder(j * 0.224 - 1.344, h * 0.5, 0, 0.25, h, 0.25, tint, 2)
		else:
			for j in 9: box(0, h * (j + 0.5) / 9.0, 0, w, h / 9.0 - .018, l, "948c82" if t == 25 else tint)
		for j in [-1, 1]:
			box(j * 1.39, h * 0.5, 0, 0.16, h + 0.04, l + 0.06, INK)
			box(0, h * 0.5 + h * 0.29 * j, 0, 3, 0.1, l + 0.064, STEEL)
			if t in [2, 21]: box(j * 1.04, 1.3, 0.0, 0.2, 0.13, l + 0.23, COPPER)
	elif t in [5, 20]:
		for j in 12: box(0, (j + 0.5) * 2.8 / 12.0, 1.375 - .25 * j, 1.5, 0.224, 0.27, WOOD)
		if t == 20:
			box(0, 2.8, -2.9, 3, 0.17, 3, WOOD)
			for x in [-1, 1]:
				for z in [-1, 1]: box(x * 1.39, 1.91, -2.9 + z * 1.39, 0.18, 3.82, 0.18, STEEL)
				box(x * 1.4, 3.6, -2.9, 0.08, 0.18, 3, IVORY)
	elif t == 13:
		for j in 9: cylinder(0.42 * sin(j * 0.7), 0.14, 0.42 * cos(j * 0.7), 0.24, 0.28, 0.24, STEEL, 3)
		for j in 4: cylinder(0.137 * sin(j * 2), 0.35, 0.137 * cos(j * 2), 0.28, 0.79 - .08 * j, 0.28, "ff8c23", 2)
	elif t == 14:
		box(0, 0.18, 0, 2, 0.36, 2, WOOD)
		box(0, 0.38, 0, 1.92, 0.05, 1.91, "483426")
		for j in 12: cylinder((j % 4) * 0.41 - .62, 0.5, (j % 3) * 0.5 - .5, 0.35, 0.39, 0.38, "739a42", 2)
	elif t == 23:
		for k in [-1, 1]: part(Vector3(k * 0.653, 0.88, 0), Vector3(0.08, 2.27, 2.6), "bb6d32", Vector3(0, 0, k * 0.64))
		box(0, 0.07, 0, 2.5, 0.14, 2.6, INK)
	elif t in [17, 18, 19, 30, 31]:
		box(0, h * 0.5, 0, 0.136, h, 0.146, tint)
		if t == 19:
			box(0, 1.21, 0, 2, 0.13, 1.4, "235381", 0.39)
			for j in 9: box(-.94 + j * 0.235, 1.29, 0, 0.027, 0.02, 1.42, IVORY, 0.39)
		elif t != 30:
			box(0, h, 0, 0.61, 0.43, 0.45, INK)
			box(0, h, 0.24, 0.53, 0.34, 0.073, "ffcb73" if t != 18 else "e6502c")
	elif t == 15:
		cylinder(0, h * 0.5, 0, w, h, l, "3b6680")
		for j in [0, 1]: cylinder(0, 0.15 + j, 0, w + 0.06, 0.1, l + 0.06, STEEL)
	elif t in [11, 29]:
		box(0, h * 0.5, 0, w, h, l, "506e64")
		box(0, h, -.65, w * 0.86, 0.22, 0.5, IVORY)
	elif t in [12, 26, 27]:
		for k in [-1, 1]:
			for j in [-1, 1]: box(k * w * 0.45, h * 0.5, j * l * 0.43, 0.13, h, 0.14, tint)
		for j in range(4 if t == 26 else 2): box(0, h - j * 0.43, 0, w, 0.1, l, WOOD)
		box(-w * 0.28, h + 0.22, 0, 0.43, 0.41, 0.39, STEEL)
	else:
		box(0, h * 0.5, 0, w, h, l, tint)
		box(0, h, 0, w + 0.06, 0.12, l + 0.05, INK)
		for i in [-1, 1]: box(i * w * 0.32, h * 0.5, l * 0.5, 0.09, h, 0.06, INK)
		box(0, h * 0.67, l * 0.5, 0.36, 0.14, 0.1, COPPER)
func layers(code, idx):
	match code:
		"nivel":
			box(0, 0, 0, 10.5, 0.23, 8.51, STEEL)
			box(0, 1.5, -4, 10, 3, 0.2, IVORY)
			box(-5, 1.5, 0, 0.2, 3, 8, IVORY)
			box(0, 3.14, 0, 10.6, 0.3, 8.5, "463837")
			box(0, 1.5, 4, 10, 3, 0.21, "eee4d2")
			for j in range(-2, 3):
				box(j * 2, 1.65, 4.16, 1.48, 1.67, 0.17, "294050")
				box(j * 2, 1.65, 4.29, 0.069, 1.77, 0.09, IVORY)
			box(0, 0.49, 4.23, 10.1, 0.22, 0.14, "a7483b")
			if idx == 0:
				box(0, 1.8, 4.3, 1.81, 1.81, 0.24, "993324")
				box(0, 1.8, 4.45, 1.52, 0.4, 0.12, IVORY)
				box(0, 1.8, 4.45, 0.4, 1.52, 0.12, IVORY)
		"peldaños":
			for j in 26: box(0, (j + 0.5) * 0.194, 4.1 - j * 0.324, 2.5, 0.23, 0.37, STEEL)
			for j in 8: box(1.2, 0.62 + j * 0.66, 4.2 - j * 1.17, 0.1, 1.22, 0.1, COPPER)
			box(1.2, 3.41, 0, 0.1, 0.085, 9.8, COPPER, 0.53)
		"carga":
			box(0, 1.4, 0, 3, 2.8, 7.2, PAINT[idx])
			for j in [-1, 1]:
				for z in range(17): box(j * 1.5, 1.4, -3.33 + 0.412 * z, 0.13, 2.6, 0.12, STEEL)
				for x in [-1, 1]: box(x, 1.4, j * 3.65, 0.12, 2.66, 0.13, IVORY)
		"tubo":
			for j in range(10): cylinder(0, 1.1 + j * 2.2, 0, 3.44 - j * 0.15, 2.21, 3.44 - j * 0.15, "9f4537" if j % 2 else "cac5ae")
		"molino":
			box(0, 5, 0, 0.44, 10, 0.44, WOOD)
			for i in 7:
				var rot = TAU * i / 7.0
				part(Vector3(-sin(rot) * 2.0, 10 + cos(rot) * 2.0, 0.31), Vector3(0.41, 3.2, 0.18), IVORY, Vector3(0, 0, rot))
		"tunel":
			for j in [-1, 1]: box(4 * j, 2.5, 0, 0.52, 5, 34, "705f58")
			box(0, 5, 0, 8.52, 0.5, 34, STEEL)
			for j in range(-16, 17, 4):
				box(0, 4.6, j, 8, 0.27, 0.37, INK)
				box(0, 4.43, j, 2, 0.11, 0.24, "ffbf6d")
		"restos":
			part(Vector3(0, 1.13, 0), Vector3(2.68, 2.45, 5.3), STEEL, Vector3(0.42, 0, 0.33), 3)
			box(0, 2.03, -3, 0.67, 0.67, 6, INK, 0.29)
			box(0, 2.68, 0, 9.1, 0.15, 0.27, INK)
			box(0, 2.68, 0, 0.27, 0.15, 9.1, INK)
			box(0, 1.68, 1.8, 2.2, 0.97, 0.18, "476778", 0.14)


func post293(j):
	var paint = ["2ea9be", "d96a28", "fcbe42"][j]
	var edge = ["88f5ff", "ffbb65", "efd579"][j]
	if j == 2:
		cylinder(0, 0.18, 0, 0.94, 0.36, 0.94, INK)
		cylinder(0, 1.0, 0, 0.115, 1.7, 0.115, STEEL)
		box(0, 1.08, 0, 0.54, 0.67, 0.32, paint)
		box(0, 1.17, 0.18, 0.45, 0.27, 0.049, INK)
		for m in 3: box(-.13 + 0.13 * m, 1.15, 0.21, 0.052, 0.14, 0.037, edge)
		for i in 3: cylinder(0, 1.86 + 0.15 * i, 0, 0.26, 0.108, 0.26, edge)
		return
	box(0, 0.084, 0, 2.49, 0.17, 1.73, INK)
	for k in [-1, 1]:
		box(k * 1.13, 1.31, -.46, 0.11, 2.62, 0.11, STEEL)
		box(k * 1.13, 1.32, -.385, 0.056, 2.28, 0.041, edge)
		box(k * 1.14, 0.36, 0, 0.17, 0.37, 1.58, STEEL)
	box(0, 2.53, 0, 2.66, 0.16, 1.83, paint, -.08)
	box(0, 2.55, 0.91, 2.67, 0.19, 0.064, edge)
	box(0, 1.3, -.53, 2.16, 2.33, 0.15, INK)
	box(0, 0.6, 0.33, 1.88, 0.93, 0.56, paint)
	box(0, 1.08, 0.33, 2.04, 0.11, 0.71, STEEL)
	box(0, 0.64, 0.625, 1.53, 0.57, 0.059, INK)
	box(0, 0.64, 0.663, 0.14, 0.44, 0.035, edge)
	box(0, 0.64, 0.663, 0.44, 0.14, 0.035, edge)
	box(0.32, 1.38, 0.06, 0.88, 0.51, 0.34, INK)
	box(0.32, 1.43, 0.25, 0.69, 0.22, 0.03, paint)
	for i in 5: box(0.086 + i * 0.096, 1.45, 0.271, 0.052, 0.093, 0.02, edge)
	for i in 3: cylinder(-.8 + i * 0.21, 1.34, 0.27, 0.15, 0.43, 0.15, IVORY if j == 0 else paint)
	for i in 7: box(-.89 + i * 0.3, 2.19, -.42, 0.23, 0.055, 0.08, edge)
	cylinder(0.86, 2.58, -.33, 0.039, 2.3, 0.039, STEEL)
	box(1.15, 3.51, -.33, 0.6, 0.36, 0.05, paint)
