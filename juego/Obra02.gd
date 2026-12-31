extends "res://Via01.gd"
var mid
var side
func block02(x0, y, z0, w, h, d, col, physical = false):
	piece(mid + Vector3(side * x0, y, z0), Vector3(w, h, d), col, 0.0, physical, physical)
func sign02(msg, x0, y, z0, px, col):
	a.sign3(msg, mid + Vector3(side * x0, y, z0), -side * PI * 0.5, px, col)
	var l = a.get_child(-1)
	l.visibility_range_end = 25.0
	l.double_sided = false
func finish02(exterior = false):
	var material = ShaderMaterial.new()
	material.shader = preload("res://Obra02.gdshader")
	material.set_shader_parameter("coarse", load("res://frente296/grano2.jpg"))
	material.set_shader_parameter("lamp", Vector3(0.46, 0.93, 1.0) if side < 0 else Vector3(1.0, 0.58, 0.32))
	material.set_shader_parameter("origin", Vector2(mid.x, mid.z))
	material.set_shader_parameter("exterior", exterior)
	emit("GaleriaAlta" if exterior else ("Darsena" if side < 0 else "Archivo"), null)
	var model = a.get_child(-1)
	model.material_override = material
	model.visibility_range_end = 108.0 if exterior else 67.0
	model.visibility_range_end_margin = 3.0
func init02(world):
	a = world
	i = 2
	z = 0.0
	var cube = BoxMesh.new()
	cube.size = Vector3.ONE
	unit = cube.get_mesh_arrays()
func room(world, s, base_z):
	init02(world)
	side = s
	mid = Vector3(s * 44.0, 0.0, base_z)
	var cold = s < 0
	var accent = "8fffee" if cold else "ff5844"
	var iron = "223646" if cold else "413738"
	var wall = "456578" if cold else "927864"
	var trim = "edb54c" if cold else "e4ccab"
	var light = "b9f5ff" if cold else "ffe4c0"
	block02(0, 0.49, 0, 18.4, 0.35, 30.1, "546376" if cold else "857763", true)
	a.get_child(-1).set_meta("roof", true)
	block02(0, 5.47, 0, 18.5, 0.38, 30.2, iron, true)
	block02(9.12, 2.91, 0, 0.28, 5.3, 30.0, wall, true)
	for k in [-1.0, 1.0]:
		block02(0, 2.91, k * 15, 18.3, 5.3, 0.36, wall, true)
		block02(0, 2.21, k * 14.75, 18.3, 0.35, 0.06, accent)
		block02(8.92, 1.87, k * 7.9, 0.11, 0.21, 13.9, trim)
		for j in [-1.0, 1.0]:
			block02(4.25 * j, 2.94, 5.9 * k, 0.69, 4.74, 0.75, wall, true)
			for yy in [1.65, 2.28]: block02(4.25 * j, yy, 5.9 * k, 0.73, 0.135, 0.78, accent)
			block02(4.25 * j, 4.97, 7.9 * k, 0.88, 0.22, 2.84, iron)
			block02(4.25 * j, 4.83, 7.9 * k, 0.49, 0.06, 2.52, light)
			block02(5.98 * j, 0.679, 8.98 * k, 5.15, 0.021, 0.114, trim)
		block02(0, 5.08, k * 5.9, 18.1, 0.35, 0.8, wall)
		block02(4.55 * k, 4.73, 0, 0.22, 0.4, 29.8, trim)
		for n in 5:
			block02(-8.0 + 4 * n, 2.32, k * 14.63, 0.23, 4.59, 0.18, iron)
		for j in 3:
			block02(-5.8 + j * 5.8, 1.24, k * 12.7, 2.55, 1.16, 1.64, iron, true)
			block02(-5.8 + j * 5.8, 1.58, k * 12.7, 2.59, 0.08, 1.68, trim)
	if cold:
		for k in [-1.0, 1.0]:
			block02(0, 4.43, k * 0.49, 10.24, 0.43, 0.29, trim)
			block02(0.94, 3.87, k * 0.34, 0.05, 1.36, 0.05, iron)
		block02(0.94, 3.21, 0, 0.68, 0.4, 0.85, trim)
		block02(0, 1.32, 0, 3.38, 1.32, 6.8, iron, true)
		for j in 9:
			block02(0, 1.33, -3.17 + j * 0.79, 3.46, 1.29, 0.11, wall)
		block02(0, 2.01, 0, 3.62, 0.11, 6.94, accent)
		for j in range(-3, 4):
			block02(8.7, 3.64, j * 3.0, 0.46, 2.52, 0.39, wall)
	else:
		for k in [-1.0, 1.0]:
			block02(k * 1.75, 1.96, 0, 0.99, 2.6, 6.82, iron, true)
			for j in 5:
				block02(k * 1.75, 0.86 + j * 0.56, 0, 1.06, 0.065, 6.89, trim)
				for l in 6:
					block02(k * 1.75, 1.1 + j * 0.53, (l - 2.5) * 1.09, 1.03, 0.41, 0.93, "ad9982" if (l + j) % 3 else "7c6c59")
					block02(k * 1.75, 1.16 + j * 0.53, (l - 2.5) * 1.09, 1.07, 0.059, 0.29, accent if l == j else trim)
			for n in [0, 1]:
				var dz = k * (4.55 + n * 6.2)
				block02(8.24, 1.31, dz, 1.53, 1.29, 2.37, wall, true)
				block02(8.24, 1.96, dz, 1.64, 0.12, 2.48, light)
				block02(8.82, 3.0, dz, 0.09, 0.33, 1.42, accent)
				block02(8.82, 3.0, dz, 0.11, 1.42, 0.33, accent)
	for k in [-1.0, 1.0]:
		block02(-8.94, 4.75, k * 9.0, 0.47, 0.96, 4.32, iron)
		block02(-8.69, 4.22, k * 9.0, 0.14, 0.08, 4.2, accent)
		sign02("SALIDA   /   " + ("TALLER" if cold else "FARMACIA"), -8.66, 4.69, k * 9.0, 0.005, light)
		block02(3.15 * k, 0.677, 0, 0.084, 0.019, 14.0, trim)
	block02(8.43, 1.59, 0, 1.0, 1.85, 2.04, iron, true)
	block02(8.19, 2.65, 0, 0.55, 1.34, 3.34, iron)
	block02(7.89, 2.1, 0, 0.046, 0.067, 3.28, accent)
	sign02("312   /   ALMA" if cold else "312   /   FICHA", 7.87, 2.78, 0, 0.007, light)
	sign02("E    /    RECUPERAR", 7.85, 2.38, 0, 0.004, accent)
	finish02()
func high(world, s):
	init02(world)
	side = s
	mid = Vector3(0, 0, 33 * s)
	var accent = "86f5ff" if s < 0 else "ffb55d"
	var stone = "3f566c" if s < 0 else "824934"
	block02(0, 3.13, 0, 6.02, 0.28, 4.55, stone, true)
	a.get_child(-1).set_meta("roof", true)
	for k in [-1.0, 1.0]:
		block02(0, 3.38, k * 2.15, 5.94, 0.21, 0.18, stone)
		block02(0, 3.5, k * 2.15, 5.94, 0.07, 0.184, accent)
		block02(0, 6.69, k * 2.08, 11.2, 0.62, 0.28, stone)
		block02(0, 6.32, k * 2.08, 11.19, 0.07, 0.27, accent)
		for x0 in [-5.0, 5.0]:
			block02(x0, 4.87, k * 2.04, 0.29, 3.38, 0.3, stone)
			block02(x0, 4.85, k * 2.04, 0.31, 0.27, 0.32, accent)
		a.sign3("01    /    MIRADOR" if s < 0 else "02    /    MERCADO", mid + Vector3(0, 6.66, k * 2.25), 0 if k > 0 else PI, 0.0055, accent)
		a.get_child(-1).visibility_range_end = 48.0
	for n in 9: block02(n * 1.29 - 5.16, 6.87, 0, 0.61, 0.24, 4.53, stone)
	finish02(true)
func chapter(world, c, anchor, tone):
	init02(world)
	side = 1; mid = anchor
	var steel = "243644"
	for f in [-1, 1]:
		block02(0, 0.028, f * 1.76, 3.58, 0.018, 0.13, tone)
		block02(-1.71, 0.026, f * 1.25, 0.13, 0.018, 1.1, "d6d2c2")
		block02(0.29, 1.93, f * 0.69, 0.12, 3.86, 0.1, steel)
		block02(0.205, 3.12, f * 0.69, 0.062, 1.48, 0.11, tone)
	block02(0.29, 3.86, 0, 0.34, 0.32, 1.87, steel)
	match c:
		3, 8:
			block02(0.19, 4.4, 0, 1.34, 0.14, 5.55, steel)
			block02(-.46, 4.29, 0, 0.08, 0.16, 5.55, tone)
			for k in 7: block02(0.25, 4.55, (k - 3) * 0.82, 1.49, 0.18, 0.13, "cbc8b0")
			block02(0.21, 4.13, 0, 0.29, 0.36, 0.35, "cbc8b0")
		4:
			block02(0.29, 3.99, 0, 0.26, 1.88, 1.88, steel)
			for depth in [-.145, 0.725]:
				block02(depth, 4.06, 0, 0.12, 1.17, 0.38, "ff694c")
				block02(depth, 4.06, 0, 0.13, 0.38, 1.17, "ff694c")
			for f in [-1, 1]:
				block02(0.32, 3.82, 1.85 * f, 2.44, 0.14, 1.82, "cbc8b0")
				block02(-.87, 3.68, 1.85 * f, 0.12, 0.17, 1.83, tone)
		5:
			for f in [-1, 1]:
				block02(0.27, 5.14, f * 0.46, 0.44, 3.22, 0.3, "d08a48")
				block02(0.27, 6.46, f * 1.99, 0.84, 0.65, 3.92, "d08a48")
			for k in 8: block02(-.17, 6.45, k - 3.5, 0.08, 0.46, 0.48, steel)
			block02(0.27, 5.22, -3.7, 0.046, 2.1, 0.064, steel)
			block02(0.27, 4.1, -3.7, 0.68, 0.45, 0.78, tone)
		6:
			block02(0.25, 4.62, 0, 0.25, 2.3, 0.25, steel)
			for k in 3: block02(0.25, 4.14 + k * 0.59, 0, 0.29, 0.11, 2.83 - .68 * k, "cbc8b0")
			block02(0.25, 5.84, 0, 0.3, 0.36, 0.3, "ff5831")
		7:
			for k in 5: block02(0.25, 3.9 + k * 0.28, 0, 0.82, 0.26, 4.35 - .75 * k, "d08a48" if k % 2 == 0 else steel)
			for k in [-1, 1]: block02(0.25, 3.55, 1.6 * k, 0.57, 0.55, 0.57, tone)
		_:
			for k in 7: block02(0.25, 4.0 + 0.14 * (3 - abs(k - 3)), (k - 3) * 0.44, 0.33, 1.0 + 0.36 * (3 - abs(k - 3)), 0.26, "cbc8b0" if k % 2 == 0 else tone)
	finish02(true)
	world.get_child(-1).visibility_range_end = 61.0
