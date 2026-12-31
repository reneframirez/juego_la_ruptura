extends Node3D
const STEEL = "303e47"
const LIGHT = "d7d7bf"
const RUST = "b44130"
const BLUE = "376475"
const GOLD = "ea8833"
var materials = { }
var rng = RandomNumberGenerator.new()

func mat(hex):
	if not materials.has(hex):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(hex)
		m.roughness = 0.89
		if hex in ["ff5322", "8fffee", "ffce65"]:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[hex] = m
	return materials[hex]

func block(parent, pos, size, tint, solid = false):
	var b = MeshInstance3D.new()
	b.mesh = BoxMesh.new()
	b.mesh.size = size
	b.material_override = mat(tint)
	parent.add_child(b)
	b.position = pos
	if solid:
		var body = StaticBody3D.new()
		body.collision_layer = 5
		parent.add_child(body)
		body.position = pos
		var col = CollisionShape3D.new()
		col.shape = BoxShape3D.new()
		col.shape.size = size
		body.add_child(col)
	return b

func cone(parent, pos, r, t, h, color, n = 9):
	var b = MeshInstance3D.new()
	b.mesh = CylinderMesh.new()
	b.mesh.radial_segments = n
	b.mesh.rings = 1
	b.mesh.bottom_radius = r
	b.mesh.top_radius = t
	b.mesh.height = h
	b.material_override = mat(color)
	parent.add_child(b)
	b.position = pos
	return b

func beam(a, b, w, color):
	var stick = block(self, (a + b) * 0.5, Vector3(w, w, a.distance_to(b)), color)
	stick.look_at(b, Vector3.UP, true)

func sign3(txt, pos, angle, scale_px, tint = LIGHT):
	var tag = Label3D.new()
	tag.text = txt
	tag.font_size = 80
	tag.pixel_size = scale_px
	tag.outline_size = 0
	tag.modulate = Color(tint)
	tag.position = pos
	tag.rotation.y = angle
	add_child(tag)

func tower(x, z):
	var base = Vector3(x, 0, z)
	block(self, base + Vector3.UP * 0.55, Vector3(3.3, 1.1, 3.3), "666967", true)
	for i in 7:
		var y = 1.0 + i * 2.4
		var r = 1.46 - i * 0.16
		var color = RUST if i % 2 == 0 else LIGHT
		for side in 4:
			var a = Vector3(1, 0, 1).rotated(Vector3.UP, side * PI / 2)
			var b = a.rotated(Vector3.UP, PI / 2)
			var p = base + a * r + Vector3.UP * y
			var q = base + a * (r - .16) + Vector3.UP * (y + 2.4)
			beam(p, q, 0.14, color)
			beam(p, base + b * r + Vector3.UP * y, 0.1, color)
			beam(p, base + b * (r - .16) + Vector3.UP * (y + 2.4), 0.08, color)
			beam(q, base + b * r + Vector3.UP * y, 0.08, color)
		if i == 4 or i == 5:
			var dish = cone(self, base + Vector3(0.8 if i == 4 else -.7, y + 1.4, 0.94), 0.25, 0.83, 0.45, LIGHT, 16)
			dish.rotation.x = 1.2
			dish.rotation.y = 0.65 if i == 4 else -.65
	cone(self, base + Vector3.UP * 18.5, 0.15, 0.09, 2.7, STEEL)
	cone(self, base + Vector3.UP * 20, 0.22, 0.22, 0.43, "ff5322")

func cargo(x, z, w, d, tint):
	var p = Vector3(x, 1.37, z)
	block(self, p, Vector3(w, 2.74, d), tint, true)
	for side in [-1, 1]:
		for i in int(w / 0.4):
			block(self, p + Vector3(-w / 2 + 0.18 + i * 0.4, 0, side * d / 2), Vector3(0.085, 2.6, 0.07), tint)
		for i in int(d / 0.4):
			block(self, p + Vector3(side * w / 2, 0, -d / 2 + 0.18 + i * 0.4), Vector3(0.07, 2.6, 0.085), tint)
		for yy in [-1.28, 1.28]:
			block(self, p + Vector3(0, yy, side * d / 2), Vector3(w + 0.07, 0.15, 0.11), STEEL)
		if w > 4:
			sign3("VG   /   04", p + Vector3(0, 0.25, side * (d / 2 + 0.06)), 0 if side == 1 else PI, 0.007)

func depot(x, z, angle):
	var house = Node3D.new()
	add_child(house)
	house.position = Vector3(x, 0, z)
	house.rotation.y = angle
	block(house, Vector3(0, 2.5, 0), Vector3(14, 5, 6), BLUE)
	block(house, Vector3(0, 5, 0), Vector3(14.8, 0.3, 6.8), STEEL)
	for i in 7:
		block(house, Vector3(i * 2 - 6, 3.5, 3.03), Vector3(1.8, 1.15, 0.09), STEEL)
		for j in 3:
			block(house, Vector3(i * 2 - 6 + (j - 1) * 0.53, 3.5, 3.12), Vector3(0.46, 0.9, 0.1), "ffce65" if i % 3 == 1 else "93a8a5")
	for i in [-1, 1]:
		block(house, Vector3(i * 6.9, 2.5, 3), Vector3(0.2, 5, 0.2), LIGHT)
	block(house, Vector3(0, 1.35, 3.1), Vector3(4, 2.7, 0.14), STEEL)
	block(house, Vector3(0, 2.68, 3.35), Vector3(4.4, 0.16, 0.7), GOLD)

func build():
	rng.seed = 4196
	var world = WorldEnvironment.new()
	var env = Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("38688c")
	sky.sky_horizon_color = Color("ffd09d")
	sky.sky_curve = 0.56
	sky.sun_angle_max = 11
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b6c8dd")
	env.ambient_light_energy = 0.65
	env.fog_enabled = true
	env.fog_light_color = Color("acb9c3")
	env.fog_density = 0.005
	env.fog_sky_affect = 0.08
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.light_color = Color("ffcd94")
	sun.light_energy = 1.31
	sun.rotation_degrees = Vector3(-23, -157, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 65
	add_child(sun)
	block(self, Vector3(0, -.31, 0), Vector3(170, 0.6, 170), "71795c")
	var ground = block(self, Vector3(0, -.16, 0), Vector3(42, 0.32, 42), "8c8b7e", true)
	var surface = ShaderMaterial.new()
	surface.shader = preload("res://Suelo.gdshader")
	ground.material_override = surface
	for i in range(-20, 21, 4):
		for side in [-1, 1]:
			block(self, Vector3(side * 3, 0.008, i), Vector3(0.12, 0.016, 2.3), "f2c467")
			block(self, Vector3(i, 0.008, side * 3), Vector3(2.3, 0.016, 0.12), "f2c467")
	for side in [-1, 1]:
		block(self, Vector3(0, 1.24, side * 21), Vector3(42, 2.48, 0.4), "566064", true)
		block(self, Vector3(side * 21, 1.24, 0), Vector3(0.4, 2.48, 42), "566064", true)
		for i in range(-20, 21, 4):
			block(self, Vector3(i, 1.35, side * 20.8), Vector3(0.23, 2.7, 0.3), STEEL)
			block(self, Vector3(side * 20.8, 1.35, i), Vector3(0.3, 2.7, 0.23), STEEL)
		depot(-side * 8, side * 24.5, PI if side == 1 else 0)
		depot(side * 24.5, side * 6, -side * PI / 2)
		cargo(-side * 11, side * 9, 6.4, 2.8, "bc602c")
		cargo(side * 11, side * 9, 2.8, 6.4, BLUE)
		cargo(side * 15, 0, 5.9, 2.7, "7d4239")
		for x in [-1, 1]:
			crate(Vector3(x * 4, 0, side * 6))
			crate(Vector3(x * 17, 0, side * 15))
		for x in [-7, 7]:
			block(self, Vector3(x, 1.02, side * 1.65), Vector3(0.54, 2.04, 3.35), "676b64", true)
			block(self, Vector3(x, 1.84, side * 1.65), Vector3(0.57, 0.17, 3.34), GOLD)
	tower(0, 0)
	for side in [-1, 1]:
		sign3("ESTACIÓN    /    04", Vector3(0, 0.56, side * 1.66), 0 if side == 1 else PI, 0.0032)
		for x in [-18, 18]:
			var pole = Vector3(x, 0, side * 19.5)
			cone(self, pole + Vector3.UP * 4, 0.135, 0.105, 8, STEEL)
			block(self, pole + Vector3.UP * 7.82, Vector3(1.9, 0.16, 0.22), STEEL)
			for offset in [-.68, 0, 0.68]:
				block(self, pole + Vector3(offset, 8.02, 0), Vector3(0.14, 0.36, 0.14), LIGHT)
			block(self, pole + Vector3(0, 6.9, 0), Vector3(1.6, 0.6, 0.3), STEEL)
			block(self, pole + Vector3(0, 6.9, -side * 0.16), Vector3(1.45, 0.43, 0.06), "ffce65")
			for k in 12:
				var a = k / 12.0
				var b = (k + 1) / 12.0
				beam(Vector3(x, 8.12 - 6 * a * (1 - a), 39 * a - 19.5), Vector3(x, 8.12 - 6 * b * (1 - b), 39 * b - 19.5), 0.035, STEEL)
		for offset in [-.68, 0.68]:
			for k in 12:
				var a = k / 12.0
				var b = (k + 1) / 12.0
				beam(Vector3(36 * a - 18 + offset, 8.12 - 7 * a * (1 - a), side * 19.5), Vector3(36 * b - 18 + offset, 8.12 - 7 * b * (1 - b), side * 19.5), 0.034, STEEL)
	for i in 36:
		var dir = Vector3.FORWARD.rotated(Vector3.UP, i * 0.175)
		var h = rng.randf_range(14, 39)
		var ctr = dir * rng.randf_range(78, 114)
		var c = cone(self, ctr + Vector3.UP * h * 0.43, 37, 1, h, ["495564", "596374", "36495a"][i % 3], 7)
		c.rotation.z = rng.randf_range(-.38, 0.38)
		if h > 30:
			cone(c, Vector3.UP * h * 0.41, 8, 1, h * 0.19, "e6e5de", 7)
	for i in 145:
		var dir = Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU)
		var p = dir * rng.randf_range(32, 69)
		var h = rng.randf_range(6, 18)
		cone(self, p + Vector3.UP * h * 0.23, 0.21, 0.13, h * 0.46, "5b4639", 6)
		for j in 3:
			cone(self, p + Vector3.UP * (0.4 + j * 0.17) * h, h * (0.155 - j * 0.027), 0, h * 0.45, ["233f3b", "2b4d46", "3b5846"][j], 7)
	for i in 125:
		var p = Vector3(rng.randf_range(-20, 20), 0.009, rng.randf_range(-20, 20))
		var patch = block(self, p, Vector3(rng.randf_range(0.04, 0.36), 0.012, rng.randf_range(0.06, 0.17)), "79796d")
		patch.rotation.y = rng.randf() * PI

func crate(p):
	block(self, p + Vector3.UP * 0.59, Vector3(1.8, 1.18, 1.8), "62584a", true)
	for i in [-1, 1]:
		block(self, p + Vector3(0, 0.6 + i * 0.51, 0), Vector3(1.85, 0.13, 1.85), STEEL)
		block(self, p + Vector3(i * 0.6, 0.6, 0), Vector3(0.1, 1.21, 1.86), "c79549")

func target(p):
	var body = StaticBody3D.new()
	add_child(body)
	body.position = p
	var col = CollisionShape3D.new()
	col.shape = CylinderShape3D.new()
	col.shape.height = 0.23
	col.shape.radius = 0.77
	body.add_child(col)
	col.rotation.x = PI / 2
	for i in 5:
		var r = 0.76 - i * 0.15
		cone(body, Vector3.ZERO, r, r, 0.13 + 0.02 * i, ["26333d", "ff5322", "f5ebc4", "ff5322", "26333d"][i], 32).rotation.x = PI / 2
	block(body, Vector3(0, -p.y * 0.5, 0), Vector3(0.11, p.y, 0.1), STEEL)
	return body

func avatar(body, tint):
	var model = Node3D.new()
	body.add_child(model)
	block(model, Vector3(0, 1, 0), Vector3(0.56, 0.68, 0.4), "303b41")
	block(model, Vector3(0, 1.24, -.21), Vector3(0.53, 0.12, 0.05), tint)
	block(model, Vector3(0, 1.08, 0.22), Vector3(0.43, 0.57, 0.18), "534f42")
	cone(model, Vector3(0, 1.59, 0), 0.24, 0.21, 0.43, STEEL)
	block(model, Vector3(0, 1.59, -.2), Vector3(0.38, 0.17, 0.1), tint)
	for side in [-1, 1]:
		block(model, Vector3(side * 0.15, 0.36, 0), Vector3(0.23, 0.72, 0.26), "364044")
		block(model, Vector3(side * 0.32, 1.18, -.19), Vector3(0.17, 0.19, 0.64), tint)
	block(model, Vector3(0.23, 1.25, -.59), Vector3(0.14, 0.21, 0.37), "202328")
	return model

func pistol(cam):
	var gun = Node3D.new()
	cam.add_child(gun)
	block(gun, Vector3(0.015, -.155, 0.14), Vector3(0.117, 0.125, 0.36), "394947").rotation.x = -.44
	block(gun, Vector3(0, -.08, 0.06), Vector3(0.095, 0.15, 0.148), "584535").rotation.x = -.2
	block(gun, Vector3.ZERO, Vector3(0.081, 0.083, 0.322), "222d35")
	block(gun, Vector3(0, 0.037, -.013), Vector3(0.087, 0.052, 0.309), "556673")
	for i in 6:
		block(gun, Vector3(0, 0.036, 0.052 + i * 0.012), Vector3(0.09, 0.05, 0.006), "26323d")
	block(gun, Vector3(0, 0.004, 0.06), Vector3(0.091, 0.011, 0.115), GOLD)
	for side in [-1, 1]:
		block(gun, Vector3(side * 0.026, 0.07, 0.116), Vector3(0.017, 0.02, 0.028), STEEL)
		block(gun, Vector3(side * 0.026, 0.071, 0.131), Vector3(0.009, 0.009, 0.006), "8fffee")
	block(gun, Vector3(0, 0.071, -.14), Vector3(0.012, 0.017, 0.015), "ff5322")
	block(gun, Vector3(0, 0.028, 0.163), Vector3(0.068, 0.056, 0.009), "3b4954")
	block(gun, Vector3(0, 0.027, 0.169), Vector3(0.024, 0.023, 0.004), "1b2831")
	block(gun, Vector3(0, 0.022, 0.173), Vector3(0.013, 0.006, 0.003), GOLD)
	block(gun, Vector3(-.044, -.017, 0.08), Vector3(0.017, 0.016, 0.079), "1b2831")
	block(gun, Vector3(-.018, -.082, 0.117), Vector3(0.115, 0.069, 0.072), "253339")
	block(gun, Vector3(-.054, -.065, 0.063), Vector3(0.042, 0.051, 0.115), "485454").rotation.x = 0.21
	return gun
