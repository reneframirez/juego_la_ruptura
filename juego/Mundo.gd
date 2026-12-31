extends "res://Valle.gd"
const AZ = "55f3ff"
const OR = "ff893b"
var sun
var icons = []
var waves = []
var groups = { }
var maps25
var stage
var side_id
var needles = []
const MAPS = [
	["503628", "584232", "493b35"],
	["62584a", "5d4333", "92694a", "654936", "634936", "75543b", "78614a"],
	["756f71", "675855", "635658", "514c4c", "615759", "64585a", "878276", "a6a190", "757978"],
	["e4d5b8", "bda88f", "d7c7b1", "cec0ac", "c2b6a5", "d4bf92"],
	[STEEL, "343e47", "68757b", "4f5964", "242d36", "343447", "535958"],
	["58604f", "736d60", "667485", "526679", "434f5a", "687277"]]
func mat(hex):
	if materials.has(hex): return materials[hex]
	for i in MAPS.size():
		if hex not in MAPS[i]: continue
		if i in [0, 2]:
			var incoming = pbr(load("res://pine_bark_Diffuse.jpg") if i == 0 else load("res://castle_brick_01_Diffuse.jpg"), load("res://pine_bark_nor_gl.jpg") if i == 0 else load("res://castle_brick_01_nor_gl.jpg"), 0.52 if i == 0 else 0.22, Vector3(0.86, 0.81, 0.73) if i == 0 else Vector3(0.74, 0.71, 0.7))
			materials[hex] = incoming
			return incoming
		var m = ShaderMaterial.new()
		m.shader = preload("res://Material.gdshader")
		m.set_shader_parameter("atlas", load("res://Atlas.png"))
		m.set_shader_parameter("cell", [Vector2(0, 2), Vector2(0, 1), Vector2(1, 1), Vector2(2, 1), Vector2(1, 2), Vector2(2, 2)][i])
		m.set_shader_parameter("freq", [0.51, 0.31, 0.25, 0.26, 0.36, 0.13][i])
		m.set_shader_parameter("tint", Color(hex).lerp(Color.WHITE, 0.73 if i != 5 else 0.54))
		materials[hex] = m
		return m
	return super.mat(hex)
func light_at(pos, c, energy, radius):
	var l = OmniLight3D.new()
	l.position = pos
	l.light_color = Color(c)
	l.light_energy = energy
	l.omni_range = radius
	local_lights.append(l)
	add_child(l)

var district294
func generate(level, team, host, simulate_ai = true, initial = 2):
	active_detail = initial
	stage = level
	side_id = team
	rng.seed = 3493
	var night = level in [2, 5] or (level == 4 and team == 1)
	var env = Environment.new()
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.045 if level == 2 else 1.16
	env.adjustment_saturation = 0.95
	env.adjustment_brightness = 1.09 if level == 2 else 1.025
	var we = WorldEnvironment.new()
	atmosphere = env
	we.environment = env
	add_child(we)
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("101730" if night else "29638d")
	sky.sky_horizon_color = Color("bb7567" if night else "ffe4bc")
	sky.sky_curve = 0.32
	sky.sun_angle_max = 8
	env.sky.sky_material = sky
	if level in [4, 5]:
		var horizon = ShaderMaterial.new()
		horizon.shader = preload("res://Farallon.gdshader")
		horizon.set_shader_parameter("range_map", load("res://Cordillera.png"))
		horizon.set_shader_parameter("grade", Vector3(0.66, 0.81, 1.19) if level == 4 and team == 0 else (Vector3(0.76, 0.67, 0.73) if level == 5 else Vector3(1.0, 0.82, 0.76)))
		env.sky.sky_material = horizon
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8da6cc" if night else "c7daed")
	env.ambient_light_energy = 0.58 if night else 0.49
	env.fog_enabled = true
	env.fog_light_color = Color("465174" if night else "c8d7d2")
	env.fog_density = 0.005 if level == 5 else (0.012 if night else 0.005)
	env.fog_sky_affect = 0.12
	sun = DirectionalLight3D.new()
	sun.light_color = Color("ffd497")
	sun.light_energy = 0.71 if night else 0.87
	if level == 2:
		sun.light_energy = 0.095
		env.ambient_light_color = Color("7098af")
		env.ambient_light_energy = 0.42
		env.fog_light_color = Color("164055")
		env.fog_density = 0.016
	if level == 1:
		env.fog_light_color = Color("b4ccc0")
		env.fog_density = 0.0123
		env.ambient_light_color = Color("96b9cb")
		env.ambient_light_energy = 0.46
		sun.light_energy = 1.16
		sun.light_color = Color("ffe6b7")
	sun.rotation_degrees = Vector3(-39, -137, 0) if level == 1 else Vector3(-33, -131, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	add_child(sun)
	for col in [AZ, OR, "ff3447", "ff7ecb", "c9ffff"]:
		mat(col).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match level:
		7:
			get_parent().wild.world.build(self)
			return
		1: forest()
		2: metro()
		4:
			if host: court(1 - team, false)
			court(team, true)
		5:
			if duel:
				puente = load("res://Puente.gd").new()
				if maps25 and maps25.propio: maps25.build(self, puente)
				else: puente.build(self)
			else: plaza()
	if duel:
		if not maps25 or maps25.current < 6:
			if not maps25 or not maps25.grande:  # los grandes traen sus barrios en la malla
				district294 = preload("res://Huella294.gd").new()
				district294.install(self, maps25.current if maps25 else 0)
			if maps25 and maps25.g.sala.active:
				via01 = preload("res://Via01.gd").new()
				via01.make(self)
		collapse_static()
		batch()
		navegar()
		return
	if stage == 5:
		control_areas()
		fachada_guerra()
	if stage in [1, 2]: preload("res://era/Era04.gd").inicio(self, stage + 5)
	if stage == 2: estacion20()
	if stage == 1: caseta20(REFUGIOS[0])
	decoration()
	details09()
	landmarks()
	collapse_static()
	batch()
	if stage in [1, 2, 5]:
		navegar()
		if stage == 1 and simulate_ai: build_navigation()


func instance(key, mesh, col, pos, sz, angle = 0.0):
	if key.begins_with("grass") or key == "rock":
		key += "_%d_%d" % [floori(pos.x / 32), floori(pos.z / 32)]
	if not groups.has(key):
		if mesh is ArrayMesh:
			var foliage = mat(col)
			foliage.cull_mode = BaseMaterial3D.CULL_DISABLED
			foliage.backlight_enabled = true
			foliage.backlight = Color("192c0e")
			mesh.surface_set_material(0, foliage)
		else: mesh.material = mat(col)
		groups[key] = [mesh, []]
	groups[key][1].append(Transform3D(Basis(Vector3.UP, angle).scaled_local(sz), pos))
func batch():
	for key in groups:
		var node = MultiMeshInstance3D.new()
		var m = MultiMesh.new()
		if key.begins_with("cloth") or key.begins_with("mist"):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end = 75 if key.begins_with("cloth") else 31
			if key.begins_with("mist"): ornaments.append(node)
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = groups[key][0]
		if key.begins_with("bark"): node.visibility_range_end = 99
		if key.begins_with("abeto"):
			node.visibility_range_end = 241.0 if duel else 137.0
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if key.begins_with("twig"):
			node.visibility_range_end = 58
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.instance_count = groups[key][1].size()
		for i in m.instance_count: m.set_instance_transform(i, groups[key][1][i])
		node.multimesh = m
		if key.begins_with("grass"): features.append([node, 0])
		if key.begins_with("woods"):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			features.append([node, 5])
		if key.begins_with("leaf"): features.append([node, 1])
		if key.begins_with("detail"): features.append([node, 3])
		if key.begins_with("pine") or key == "bark" or key == "trunk":
			if key.begins_with("pine"): node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if key.begins_with("rock"): features.append([node, 2])
		if key.begins_with("leaf"): node.visibility_range_end = 102
		if key.begins_with("grass") or key.begins_with("rock"):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end = 48
		add_child(node)
	groups.clear()
func canopy(seed_number):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gen = RandomNumberGenerator.new()
	gen.seed = seed_number + 527

	for j in 3:
		for k in 9:
			var ang = (k * TAU / 9 + j * 1.74) + gen.randf_range(-.13, 0.13)
			var front = Vector3(sin(ang), 0, cos(ang))
			var side = Vector3(cos(ang), 0, -sin(ang))
			var root = Vector3.UP * (0.11 + j * 0.124)
			var tip = root + front * gen.randf_range(0.395, 0.62) * (1.0 - j * 0.125) - Vector3.UP * gen.randf_range(0.22, 0.44)
			var middle = root.lerp(tip, 0.47)
			var spine = middle + Vector3.UP * 0.108
			for signum in [-1, 1]:
				var wing = middle + side * signum * 0.117 - Vector3.UP * 0.036
				var leaf = wing.lerp(tip, 0.43) + side * signum * 0.09 - Vector3.UP * 0.074
				for tri in [[root, spine, wing], [spine, tip, wing], [spine, leaf, wing]]:
					if signum < 0: tri.reverse()
					for v in tri: st.add_vertex(v)
	st.generate_normals()
	return st.commit()
func tree(p, h, solid = false):
	if needles.is_empty():
		for k in 6:
			var branch_top = CylinderMesh.new()
			branch_top.top_radius = 0.025
			branch_top.bottom_radius = 0.5
			branch_top.height = 1
			branch_top.rings = 0
			branch_top.radial_segments = 7
			needles.append(branch_top)
		var bole = CylinderMesh.new()
		bole.radial_segments = 8
		bole.rings = 1
		bole.top_radius = 0.26
		bole.bottom_radius = 0.65
		bole.height = 1
		needles.append(bole)
	instance("trunk", needles[6], "503628", p + Vector3.UP * h * 0.45, Vector3(0.48, h * 0.9, 0.48), 0.32)
	for j in 6:
		var r = h * (0.49 - .071 * j)
		instance("pine" + str(j), needles[j], ["183b31", "23442d", "295235", "356040", "467043", "57834b"][j], p + Vector3.UP * h * (0.315 + 0.107 * j), Vector3(r, h * 0.31, r), rng.randf() * PI)
	if solid: wall(p + Vector3.UP * 2, Vector3(0.42, 4, 0.42))
func wall(pos, sz):
	var body = StaticBody3D.new()
	body.collision_layer = 5
	var col = CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	col.shape.size = sz
	body.position = pos
	body.add_child(col)
	add_child(body)
var via01
var pavimento20
var barato20
var fino20
func floor_map(p, w, d, grass = false):
	var ground = block(self, p - Vector3.UP * 0.15, Vector3(w, 0.3, d), STEEL, true)
	var surf = ShaderMaterial.new()
	surf.shader = preload("res://Tierra.gdshader") if grass else preload("res://Suelo.gdshader")
	surf.set_shader_parameter("atlas", load("res://Atlas.png"))
	if not grass: surf.set_shader_parameter("tile", Vector2(1, 2) if stage == 2 else (Vector2(2, 1) if stage == 4 and side_id == 0 else Vector2(1, 1)))
	if stage == 5 or (stage == 4 and side_id == 1):
		surf = pbr(load("res://cobblestone_floor_03_Diffuse.jpg"), load("res://cobblestone_floor_03_nor_gl.jpg"), 0.21, Vector3(0.95, 0.98, 1.0))
	if stage == 2 or (stage == 4 and side_id == 0):
		surf = pbr(load("res://MetalPlates006_1K-JPG_Color.jpg"), load("res://MetalPlates006_1K-JPG_NormalGL.jpg"), 0.22, Vector3(0.63, 0.83, 0.91))
		surf.set_shader_parameter("steel", true)
	if stage in [2, 5]:
		surf.shader = preload("res://Urbano.gdshader")
		surf.set_shader_parameter("zone", stage)
		pavimento20 = ground
		fino20 = surf
		barato20 = ShaderMaterial.new()
		barato20.shader = preload("res://Losa.gdshader")
		barato20.set_shader_parameter("albedo", surf.get_shader_parameter("albedo"))
		barato20.set_shader_parameter("zone", stage)
	ground.material_override = surf
	for s in [-1, 1]:
		if stage == 2: wall(Vector3(s * 12, 3, 0), Vector3(0.32, 8, 55))
		else: wall(p + Vector3(s * w * 0.5, 3, 0), Vector3(0.2, 8, d))
		wall(p + Vector3(0, 3, s * d * 0.5), Vector3(w, 8, 0.2))
func rim(p, w, d):
	if stage in [4, 5]:
		var distant = meshes(load("res://CommonTree_2.gltf"))[0]
		for i in 51:
			var a = i * 2.4
			var pt = p + Vector3(sin(a) * (w + 12), 0, cos(a) * (d + 12))
			grow("sierra", distant, Transform3D(Basis(Vector3.UP, a * 0.45).scaled_local(Vector3.ONE * (0.79 + 0.31 * sin(a * 3.0))), pt))
		return
	for i in 39:
		var a = i * 0.161
		var pt = p + Vector3(sin(a) * (w + 30), 0, cos(a) * (d + 31))
		var h = rng.randf_range(16, 34)
		var peak = cone(self, pt, 32, 1, h * 1.68, ["526679", "667485", "434f5a"][i % 3], 7)
		peak.rotation.z = rng.randf_range(-.42, 0.42)
		cone(peak, Vector3.UP * h * 0.72, 5.7, 1, h * 0.28, "d1d8d9", 7)
	for i in 85:
		var u = rng.randf_range(-1, 1)
		var s = 1 if i % 2 else -1
		var gap = rng.randf_range(1, 19)
		var off = Vector3(s * (w + gap), 0, u * d) if i % 4 < 2 else Vector3(u * w, 0, s * (d + gap))
		tree(p + off, rng.randf_range(7, 19))
func column(pos, h, stone, solid = false):
	cone(self, pos + Vector3.UP * h * 0.5, 0.73, 0.56, h, stone, 12)
	for k in [0.19, h - .2]:
		block(self, pos + Vector3.UP * k, Vector3(1.82, 0.38, 1.82), stone)
	for k in [0.59, h - .62]: cone(self, pos + Vector3.UP * k, 0.89, 0.87, 0.26, "b39064", 8)
	if solid: wall(pos + Vector3.UP * h * 0.5, Vector3(1.4, h, 1.4))
func temple(p, w, h):
	var c = "e4d5b8"
	block(self, p + Vector3(0, h * 0.45, -5), Vector3(w, 0.9 * h, 6), "bda88f")
	for i in 7: column(p + Vector3((i - 3) * w / 7, 0, 0), h, c)
	block(self, p + Vector3(0, h, -2), Vector3(w + 1, 1.2, 7), c)
	for i in 7: block(self, p + Vector3(0, h + 0.85 + i * 0.37, -2), Vector3((w + 2) * (1 - i / 7.0), 0.39, 8), "c4986a" if i == 0 else c)
	for s in [-1, 1]: block(self, p + Vector3(s * w * 0.26, h * 0.61, -1.4), Vector3(1.1, h * 0.74, 0.2), AZ)
func keep(p):
	for i in range(-5, 6):
		block(self, p + Vector3(i * 3, 6, 1), Vector3(1.5, 2, 3.4), "635658")
	for x in [-12, 0, 12]:
		var h = 14 if x == 0 else 11
		var q = p + Vector3(x, 0, 0)
		block(self, q + Vector3.UP * h * 0.5, Vector3(7, h, 6), "514c4c")
		for j in 4: block(self, q + Vector3(j * 1.9 - 2.85, h + 0.45, 0), Vector3(1.15, 1.25, 6), "615759")
		for i in [-1, 1]:
			block(self, q + Vector3(i * 1.82, h - 2, 3.05), Vector3(0.4, 1.32, 0.2), "ffce65")
			block(self, q + Vector3(i * 2.1, 4.8, 3.05), Vector3(1.3, 4, 0.16), "973b22")
	block(self, p + Vector3(0, 3, 0), Vector3(34, 6, 5), "675855")
var shafts_light = []
func sunbreaks():
	var mist = ShaderMaterial.new()
	mist.shader = preload("res://Bruma.gdshader")
	for origin in [Vector3(-4, 5, 69), Vector3(-7, 5, 52), Vector3(5, 5, 58), Vector3(-20, 5, 45), Vector3(11, 5, 33), Vector3(18, 5, 4), Vector3(-11, 5, 15), Vector3(26, 5, 46), Vector3(-27, 5, -40), Vector3(-20, 5, -44)]:
		var veil = MeshInstance3D.new()
		veil.mesh = QuadMesh.new()
		veil.mesh.size = Vector2(15, 14)
		veil.material_override = mist
		veil.position = origin
		veil.rotation.y = -.72
		veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		veil.visibility_range_end = 46
		add_child(veil)
		shafts_light.append(veil)
func cabin(p):
	for y in [1.1, 1.64]:
		block(self, p + Vector3(-3.64, y, -1.45), Vector3(0.42, 0.058, 2.4), "674631")
		for j in 5:
			var q = p + Vector3(-3.62, y + 0.156, -2.34 + j * 0.37)
			if j == 3:
				for i in 3: block(self, q + Vector3(0.042 * i, -.085 + i * 0.07, 0), Vector3(0.34, 0.058, 0.31), "cbbd8e" if i % 2 else "815241")
			else:
				cone(self, q, 0.08, 0.069, 0.24, "467565" if j % 2 else "896545")
				cone(self, q + Vector3.UP * 0.164, 0.037, 0.028, 0.086, "292b28")
	for s in [-1, 1]: block(self, p + Vector3(-3.8, 1.28, -1.45 + s * 1.08), Vector3(0.12, 1.13, 0.08), "4c3629")
	for side in [-1, 1]:
		var rail = p + Vector3(4.72, 1.84, 1.35 + 0.48 * side)
		block(self, rail, Vector3(0.12, 3.72, 0.12), GOLD)
		for h in [0.31, 2.81]:
			block(self, rail + Vector3(-.32, h - 1.84, 0), Vector3(0.68, 0.1, 0.1), STEEL)
	for j in 11: block(self, p + Vector3(4.73, 0.26 + 0.32 * j, 1.35), Vector3(0.107, 0.079, 0.94), "ffce65" if j % 5 == 0 else "68757b")
	sign3("↑", p + Vector3(4.09, 2.34, 3.82), 0, 0.009, "ffce65")
	block(self, p + Vector3(0, 5.035, 0), Vector3(0.36, 0.16, 8.4), "4f5964")
	for s in [-1, 1]:
		block(self, p + Vector3(s * 4, 1.63, 0), Vector3(0.26, 3.26, 7), "5d4333", true).material_override = mosaico(2, 2)
		block(self, p + Vector3(s * 2.66, 1.63, 3.45), Vector3(2.64, 3.26, 0.24), "92694a", true).material_override = mosaico(2)
		block(self, p + Vector3(s * 2.1, 4.05, 0), Vector3(5.2, 0.25, 8.3), "343e47").rotation.z = -s * 0.38
		for j in 14:
			var rib = block(self, p + Vector3(s * 2.16, 4.17, -4.0 + j * 0.615), Vector3(5.14, 0.045, 0.05), "4f5964")
			rib.rotation.z = -s * 0.38
		var roof = StaticBody3D.new()
		roof.collision_layer = 5
		roof.set_meta("roof", true)
		roof.position = p + Vector3(s * 2.1, 4.05, 0)
		roof.rotation.z = -s * 0.38
		var shape = CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = Vector3(5.19, 0.25, 8.3)
		roof.add_child(shape)
		add_child(roof)
		for j in 9:
			block(self, p + Vector3(s * 2.7, 0.18 + j * 0.36, 3.6), Vector3(2.53, 0.046, 0.08), "6c472e")
		block(self, p + Vector3(s * 2.66, 1.82, 3.7), Vector3(1.2, 1, 0.12), "ffce65")
		for k in [-1, 0, 1]: block(self, p + Vector3(s * 2.66 + k * 0.57, 1.82, 3.8), Vector3(0.08, 1.17, 0.08), STEEL)
		block(self, p + Vector3(s * 1.29, 1.6, 3.7), Vector3(0.21, 3.25, 0.23), STEEL)

	for side in [-1, 1]:
		block(self, p + Vector3(side * 2.61, 1.63, -3.45), Vector3(2.78, 3.26, 0.24), "654936", true).material_override = mosaico(2)
	block(self, p + Vector3(0, 0.44, -3.45), Vector3(2.44, 0.88, 0.24), "654936", true)
	block(self, p + Vector3(0, 3.07, -3.45), Vector3(2.44, 0.38, 0.24), "654936", true)
	block(self, p + Vector3(0, 0.874, -3.45), Vector3(2.58, 0.068, 0.48), "927954")
	var desk = p + Vector3(-3.12, 0.83, -1.74)
	block(self, desk, Vector3(1.15, 0.13, 2.54), "92694a")
	for j in [-1, 1]:
		block(self, desk + Vector3(0, -.42, j * 0.91), Vector3(1, 0.83, 0.13), "493b35")
	for j in 5:
		block(self, desk + Vector3(0.13, j * 0.017 + 0.075, -.35), Vector3(0.64, 0.012, 0.51), "d4bf92").rotation.y = j * 0.15
	cone(self, desk + Vector3(0, 0.24, 0.64), 0.095, 0.088, 0.32, "ffce65")
	for j in 4:
		block(self, p + Vector3(3.65, 0.53 + j * 0.59, -1.41), Vector3(0.54, 0.08, 3.18), "754f3b")
		for i in 3: block(self, p + Vector3(3.62, 0.74 + j * 0.59, -2.48 + i * 0.82), Vector3(0.42, 0.33, 0.6), "48453c" if j % 2 else "684934")
	block(self, p + Vector3(0, 3.55, 3.45), Vector3(6, 0.75, 0.2), "634936")
	block(self, p + Vector3(0, 4.18, 3.45), Vector3(3.6, 0.6, 0.2), "75543b")
	block(self, p + Vector3(2.8, 3.9, -2), Vector3(0.65, 3.6, 0.69), "64585a")
	block(self, p + Vector3(2.8, 5.68, -2), Vector3(0.83, 0.21, 0.85), STEEL)
	block(self, p + Vector3(2.8, 5.79, -2), Vector3(0.52, 0.03, 0.55), "101d26")
	wall(p + Vector3(2.8, 4.8, -2), Vector3(0.65, 1.98, 0.69))
	get_child(-1).set_meta("roof", true)
	light_at(p + Vector3.UP * 2.5, "ffbf70", 2.3, 6)
func camp23(point):
	var q = tierra(point)
	for s in [-1, 1]:
		block(self, q + Vector3(s * 0.65, 0.86, 0), Vector3(2.15, 0.07, 3.3), "6c6c4b" if s < 0 else "8c7549").rotation.z = -s * 0.87
		cone(self, q + Vector3(0, 0.73, 1.49 * s), 0.056, 0.045, 2.1, "51382a")
		block(self, q + Vector3(s * 0.52, 0.069, 0.07), Vector3(0.74, 0.17, 2.31), "484637")
	for i in 9:
		var p = q + Vector3(2.36 + sin(i * 0.7) * 0.49, 0.1, cos(i * 0.7) * 0.49)
		cone(self, p, 0.2, 0.095, 0.25, "544f4a", 6)
	for i in 4: block(self, q + Vector3(2.36, 0.14 + i * 0.046, 0), Vector3(0.15, 0.12, 0.74), "312721").rotation.y = i * 2.2
	block(self, q + Vector3(1.76, 0.26, 1.56), Vector3(0.82, 0.47, 0.64), "61422e")
	block(self, q + Vector3(1.76, 0.51, 1.56), Vector3(0.34, 0.025, 0.42), "ffce65").rotation.y = 0.36
func forest():
	sunbreaks()
	grove()
	preload("res://Expedicion24.gd").sites(self)
	for q in preload("res://Ambiente23.gd").CAMPS: camp23(q)
	block(self, Vector3(0, -1.16, 0), Vector3(300, 0.8, 340), "435944")
	rim(Vector3.ZERO, 55, 90)
	temple(Vector3(0, 24, -102), 48, 20)
	block(self, Vector3(0, 10, -110), Vector3(55, 28, 22), "878276")
	for j in range(-3, 4):
		block(self, Vector3(j * 7, 9, -98), Vector3(2.6, 26, 3), "a6a190")
	block(self, Vector3(0, 23, -98), Vector3(51, 3, 4), "d4bf92")
	for x in [-34, 34]:
		for i in 6: block(self, Vector3(x, 2, -96 - i * 6), Vector3(16 - i, 14 + i * 6, 10), "687277")
	for p in [Vector3(-14, 0, 42), Vector3(24, 0, 1), Vector3(-25, 0, -46), Vector3(26, 0, 55), Vector3(-30, 0, 11), Vector3(30, 0, -38)]: cabin(p)
	for s in [-1, 1]:
		for j in 8:
			var p = Vector3(s * (5 + j * 6), 0, -86)
			block(self, p + Vector3.UP * 4, Vector3(6, 8, 6), "757978", true)
			block(self, p + Vector3(2, 4, 3), Vector3(0.9, 10, 1.7), "535958", true)
			block(self, p + Vector3(0, 7, 3.1), Vector3(5, 0.22, 0.25), GOLD)
		block(self, Vector3(s * 2.65, 2, -83), Vector3(0.8, 4, 1), STEEL, true)
	block(self, Vector3(0, 5.6, -85), Vector3(6, 3.2, 5), STEEL)
	block(self, Vector3(0, 2.1, -88), Vector3(5, 4.2, 0.3), "172431", true)
	sign3("PRESA    04", Vector3(0, 5, -82.4), 0, 0.012)
	tower(-16, -72)
	scenery()
	for p in [Vector3(-4, 0, 69), Vector3(5, 0, 62), Vector3(4, 0, 28), Vector3(-3, 0, 8), Vector3(3, 0, -26), Vector3(-4, 0, -57), Vector3(3, 0, -69)]: crate(p)
func core(p):
	for y in [0.15, 2.85]:
		cone(self, p + Vector3.UP * y, 1, 1, 0.3, STEEL, 16)
		cone(self, p + Vector3.UP * (y + 0.02), 1.03, 1.03, 0.076, AZ, 16)
	for i in 4: block(self, p + Vector3(0.77, 1.5, 0).rotated(Vector3.UP, i * PI / 2), Vector3(0.12, 2.9, 0.12), STEEL)
	cone(self, p + Vector3.UP * 1.5, 0.28, 0.28, 2.8, AZ)
	for j in 4: waves.append(cone(self, p + Vector3.UP * (0.68 + 0.55 * j), 0.6, 0.6, 0.07, "c9ffff", 5))
	light_at(p + Vector3.UP * 2, AZ, 4, 9)
func metro():
	floor_map(Vector3(0, 0, 41.5), 24, 138)
	tunnels()
	block(self, Vector3(0, 6.2, 0), Vector3(25, 0.5, 56), "242d36")
	for z in range(-25, 26, 5):
		block(self, Vector3(0, 5.89, z), Vector3(24, 0.2, 0.22), "101d26")
		for s in [-1, 1]:
			block(self, Vector3(s * 11.65, 2.5, z), Vector3(0.34, 5, 0.27), "243443")
			for j in 3:
				block(self, Vector3(s * 10.5, 0.88, z + j * 0.96), Vector3(1.6, 0.16, 0.88), "77514b")
				block(self, Vector3(s * 11.12, 1.36, z + j * 0.96), Vector3(0.15, 1, 0.88), "92433a")
	for s in [-1, 1]:
		if s < 0: block(self, Vector3(0, 3, s * 27.5), Vector3(24, 6, 0.35), STEEL)
		block(self, Vector3(s * 12, 3, 0), Vector3(0.5, 6, 55), "68757b")
		for y in [1.3, 4.1]: block(self, Vector3(s * 11.67, y, 0), Vector3(0.3, 0.12, 55), AZ if s < 0 else OR)
		for x in [3, 4, 9]: cone(self, Vector3(s * x, 5.5, 0), 0.21, 0.21, 55, STEEL).rotation.x = PI / 2
		for z in range(-24, 25, 8):
			block(self, Vector3(s * 6, 3, z), Vector3(1, 6, 1), "4f5964", true)
			block(self, Vector3(s * 6, 3.45, z), Vector3(1.11, 0.18, 1.12), "ff3447")
			block(self, Vector3(s * 5.8, 4, z), Vector3(0.85, 0.26, 1.46), "ff3447")
			block(self, Vector3(s * 10.8, 0.52, z), Vector3(1.4, 1.04, 4), STEEL, true)
			if z % 16 == 0: light_at(Vector3(s * 5, 3.4, z), "ff583b", 2.5, 9)
			block(self, Vector3(0, 5.84, z), Vector3(2, 0.12, 0.6), "c9ffff")
		for z in [-11, 9]: crate(Vector3(s * 3, 0, z))
		block(self, Vector3(s * 2, 0.02, 0), Vector3(0.12, 0.02, 55), GOLD)
	reactor(Vector3(0, 0, -17))
	for side in [-1, 1]:
		var col = AZ if side == -1 else OR
		for z in range(-24, 26, 8):
			var seat = Vector3(side * 6, 0, z)
			beam(seat + Vector3(0, 3.45, 0), seat + Vector3(-side * 2.5, 6, 0), 0.47, "343e47")
			beam(seat + Vector3(-side * 0.5, 3.45, 0), seat + Vector3(-side * 3.0, 6, 0), 0.074, col)
			for y in [0.26, 1.12, 2.96, 4.72]:
				block(self, seat + Vector3.UP * y, Vector3(1.22, 0.18, 1.17), STEEL)
			kit(load("res://cargo_A_stacked.gltf"), Vector3(side * 10.78, 1.04, z), 1.38, PI / 2)
			block(self, Vector3(3.69 * side, 0.02, z), Vector3(0.078, 0.04, 6.9), col)
			for u in range(7):
				block(self, Vector3(side * 4.19, 0.02, z + u - 3), Vector3(0.54, 0.019, 0.075), GOLD).rotation.y = 0.59 * side
			if z % 16 != 0: light_at(Vector3(3 * side, 2, z), col, 1.75, 8.0)
		for j in 2:
			var rail = side * (1.025 + 0.165 * j)
			block(self, Vector3(rail, 0.032, 5.8), Vector3(0.095, 0.05, 42), STEEL)
	for z in range(-14, 26, 2):
		block(self, Vector3(0, 0.018, z), Vector3(2.71, 0.021, 0.23), "101d26")
		for k in [-1, 1]: block(self, Vector3(0.25 * k, 0.035, z), Vector3(0.58, 0.016, 0.068), "c9ffff").rotation.y = -.46 * k
	for j in 2:
		var anchor = [Vector3(-9, 0, 78), Vector3(9, 0, 38)][j]
		kit(load("res://containers_B.gltf"), anchor + Vector3(0, 0, -1.23), 3.0, 0)
		var console = anchor + Vector3(0, 1.36, -1.2)
		block(self, console, Vector3(2.16, 1.43, 0.36), STEEL, true)
		block(self, console + Vector3(0, 0, 0.19), Vector3(1.94, 1.19, 0.04), "071920")
		var col = AZ if j == 0 else OR
		sign3(["ARCA    /    01", "RUPTURA    /    02"][j], console + Vector3(0, 0.33, 0.24), 0, 0.0026, col)
		for k in 25:
			var h = 0.48 * absf(sin(k * 1.23) * cos(k * 0.39)) + 0.045
			var pulse = block(self, console + Vector3(k * 0.064 - .77, -.143, 0.242), Vector3(0.031, h, 0.021), col)
			feeds[j].append(pulse)
			sleepers.append(pulse)
		light_at(anchor + Vector3.UP * 2.45, col, 2.2, 6.0)
	vault()
	sign3("04", Vector3(-9, 4.35, -27.2), 0, 0.018, AZ)
func court(team, detail):
	var p = Vector3(team * 180, 0, 0)
	floor_map(p, 48, 56)
	var stone = "d7c7b1" if team == 0 else "64585a"
	var c = AZ if team == 0 else OR
	if detail:
		rim(p, 26, 31)
		if team == 0: temple(p + Vector3(0, 0, -28), 31, 10)
		else: keep(p + Vector3(0, 0, -32))
	for s in [-1, 1]:
		block(self, p + Vector3(s * 24, 2, 0), Vector3(1, 4, 56), stone, true)
		block(self, p + Vector3(0, 1.3, s * 28), Vector3(48, 2.6, 1), stone, true)
		for i in range(-24, 25, 6):
			var q = p + Vector3(s * 19, 0, i)
			if team == 0: column(q, 6, stone, true)
			else:
				block(self, q + Vector3.UP * 2.5, Vector3(1.5, 5, 1.5), "493b35", true)
				cone(self, q + Vector3.UP * 5.5, 0.99, 0.04, 1.35, "392d29")
			block(self, q + Vector3(0, 3, 0), Vector3(1.55, 0.22, 1.55), c)
			if detail and i % 12 == 0: light_at(q + Vector3(-s * 1.8, 3, 0), c, 1.7, 7)
		block(self, p + Vector3(s * 19, 6, 0), Vector3(2, 0.54, 54), stone)
		for z in [-10, 10]:
			crate(p + Vector3(s * 8, 0, z))
			block(self, p + Vector3(s * 10, 1, z), Vector3(2, 2, 2), stone, true)
	if detail:
		for s in [-1, 1]:
			for z in [-19, 0, 19]:
				var post = p + Vector3(s * 15, 0, z)
				cone(self, post + Vector3.UP * 1.6, 0.18, 0.12, 3.2, "4e4040")
				if team == 1:
					cone(self, post + Vector3.UP * 3.6, 0.46, 0.03, 1.25, OR, 7)
					cone(self, post + Vector3.UP * 3.3, 0.49, 0.17, 0.75, "ffce65", 5)
					light_at(post + Vector3.UP * 3.6, OR, 2.5, 8)
				else:
					cone(self, post + Vector3.UP * 3.1, 0.54, 0.05, 1.4, AZ, 5)
					cone(self, post + Vector3.UP * 2.25, 0.04, 0.53, 0.4, AZ, 5)
	if detail:
		for j in 3:
			var fig = preload("res://Figura.gd").new()
			add_child(fig)
			fig.position = p + Vector3(-4.6 + 1.44 * j, 0, 14.1)
			fig.rotation.y = PI + 0.14
			fig.dress(rigs, j, team, c)
			cone(self, fig.position + Vector3.UP * 0.025, 0.72, 0.72, 0.05, stone, 20)
		decorate(p, team, c, stone)
	if detail: settlement(p, team, c)
	if detail: sign3("A R C A" if team == 0 else "R U P T U R A", p + Vector3(0, 4, -26.8), 0, 0.025, c)

func gallery(x, z, w, d, h = 3.65):
	var c = AZ if x < 0 else "ff7ecb"
	var stone = "cec0ac" if x < 0 else "343447"
	block(self, Vector3(x, h * 0.5, z), Vector3(w, h, d), stone, true)
	block(self, Vector3(x, h + 0.03, z), Vector3(w + 0.12, 0.22, d + 0.12), STEEL)
	block(self, Vector3(x, h - .33, z), Vector3(w + 0.06, 0.075, d + 0.06), c)
func plaza():
	floor_map(Vector3.ZERO, 300, 300)
	districts()
	rim(Vector3.ZERO, 148, 148)
	temple(Vector3(0, 0, 155), 42, 16)
	keep(Vector3(0, 0, -158))
	for s in [-1, 1]:
		block(self, Vector3(0, 2, s * 150), Vector3(300, 4, 0.5), STEEL, true)
		var neon = AZ if s < 0 else "ff7ecb"
		for j in range(-60, 61, 8):
			var h = rng.randf_range(14, 36)
			var p = Vector3(s * 154, 0, j)
			block(self, p + Vector3.UP * h * 0.5, Vector3(6, h, 7.99), "343447")
			for k in range(4, int(h), 4):
				block(self, p + Vector3(-s * 3.05, k, 0), Vector3(0.16, 0.23, 6.3), neon)
		for j in range(-48, 49, 8):
			var h = rng.randf_range(9, 19)
			var p = Vector3(s * 24, 0, j)
			if abs(j) in [16, 40]:
				block(self, p + Vector3.UP * h * 0.5, Vector3(4, h, 6), "343447", true)
				for k in range(4, int(h), 3):
					block(self, p + Vector3(0, k, 0), Vector3(4.16, 0.22, 6.14), neon)
			column(Vector3(s * 21, 0, j), 7, "c2b6a5", true)
			if j % 16 == 0: light_at(Vector3(s * 19, 3, j), neon, 2, 11)
		block(self, Vector3(s * 21, 7, 0), Vector3(2, 0.8, 99), "968984")
		for z in [-32, -16, 16, 32]:
			beam(Vector3(s * 23, 11, z), Vector3(0, 8, z + 5), 0.06, STEEL)
			beam(Vector3(0, 8, z + 5), Vector3(-s * 23, 11, z), 0.06, STEEL)
		for z in [-42, -30, -19, -9, 9, 19, 30, 42]:
			column(Vector3(s * 7, 0, z), 6, "cec0ac", true)
			crate(Vector3(s * 13, 0, z))
			block(self, Vector3(s * 8, 1, z), Vector3(4, 2, 1.2), "756f71", true)
		for i in 3: block(self, Vector3(s * 12, 0.75, i * 1.55 - 1.55), Vector3(2, 1.5, 1.5), STEEL, true)
		for x in [-4, 4]: crate(Vector3(x, 0, s * 15))
		for i in 9: block(self, Vector3(s * 5, 0.01, i * 12 - 48), Vector3(0.07, 0.02, 9), AZ)
		for x in [-12, 12]:
			gallery(x, s * 49, 13, 1.25, 2.7)
			sign3("ARCHIVO" if x < 0 else "BAZAR", Vector3(x, 1.75, s * 49.66), 0 if s > 0 else PI, 0.006, AZ if x < 0 else "ff7ecb")
		for z in [-1, 1]:
			for row in [[28, 28, 1, 15], [32, 9, 13, 1], [37, 17, 1, 15], [48, 21, 12, 1], [46, 11, 1, 10], [40, 37, 13, 1], [46, 32, 1, 11], [33, 46, 1, 10], [51, 47, 12, 1], [15, 34, 9, 1], [17, 15, 1, 8]]:
				gallery(row[0] * s, row[1] * z, row[2], row[3])
			light_at(Vector3(s * 38, 3, z * 32), neon, 3, 11)
			for x in [31, 42, 51]:
				crate(Vector3(x * s, 0, z * 6))
				column(Vector3(x * s, 0, z * 54), 5, "cec0ac", true)
			gallery(s * 39, z * 27, 6, 1.3, 1.21)
			gallery(s * 18, z * 25, 5, 1.25, 1.24)
			for j in 8:
				block(self, Vector3(s * (26 + j * 4), 0.014, z * 2), Vector3(2.44, 0.018, 0.11), neon)
			for j in 4: block(self, Vector3(s * 26, 0.017, z * (12 + j * 11)), Vector3(0.12, 0.02, 6), neon)
		if s < 0:
			for sign_z in [-1, 1]:
				gallery(-29, sign_z * 41, 9, 1, 2.9)
				gallery(-53, sign_z * 34, 1, 13, 2.9)
				for x in [-36, -49]:
					column(Vector3(x, 0, sign_z * 14), 5, "cec0ac", true)
				block(self, Vector3(-42.5, 5.4, sign_z * 14), Vector3(16, 0.72, 3.5), "cec0ac")
				block(self, Vector3(-42.5, 4.98, sign_z * 14), Vector3(16, 0.11, 3.5), neon)
		else:
			for sign_z in [-1, 1]:
				gallery(51, sign_z * 40, 9, 1, 3)
				gallery(31, sign_z * 17, 6, 1, 2.3)
				for x in [31, 40, 49]:
					var q = Vector3(x, 0, sign_z * 51)
					for dx in [-2, 2]: cone(self, q + Vector3(dx, 1.8, 0), 0.103, 0.103, 3.6, STEEL)
					block(self, q + Vector3.UP * 3.68, Vector3(5, 0.21, 4), "973b22")
					block(self, q + Vector3.UP * 3.55, Vector3(5, 0.08, 4), neon)
		gallery(33 * s, 0, 1, 7)
		gallery(51 * s, 0, 1, 8)
		for z in [-4, 4]: column(Vector3(s * 42, 0, z), 6, "cec0ac", true)
		block(self, Vector3(s * 42, 6, 0), Vector3(7, 0.72, 12), STEEL)
		light_at(Vector3(s * 42, 4, 0), neon, 3, 12)
	for i in 48:
		var a = i * TAU / 48
		block(self, Vector3(0, 0.026, 6).rotated(Vector3.UP, a), Vector3(0.62, 0.045, 0.16), "ffce65").rotation.y = a
	core(Vector3.ZERO)
func item(pos, col, txt):
	var b = Node3D.new()
	b.position = pos
	add_child(b)
	block(b, Vector3.UP * 0.39, Vector3(1.16, 0.78, 0.8), STEEL)
	block(b, Vector3.UP * 0.72, Vector3(1.21, 0.1, 0.84), col)
	for s in [-1, 1]: block(b, Vector3(s * 0.39, 0.39, 0), Vector3(0.09, 0.8, 0.83), "909387")
	var tag = Label3D.new()
	tag.text = txt
	tag.position = Vector3.UP * 1.56
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = 0.007
	tag.font_size = 34
	tag.outline_size = 8
	tag.modulate = Color(col)
	tag.visibility_range_end = 17
	b.add_child(tag)
	var beacon = block(b, Vector3.UP * 1.1, Vector3.ONE * 0.25, col)
	beacon.rotation_degrees = Vector3(45, 0, 45)
	icons.append(b)
var rigs = { }
func avatar(body, tint):
	var fig = preload("res://Figura.gd").new()
	body.add_child(fig)
	fig.dress(rigs, 3, 0, tint)
	return fig
func pistol(camera):
	var root = Node3D.new()
	camera.add_child(root)
	return root
func unit(kind, team, guard292 = false):
	var b = StaticBody3D.new()
	b.collision_layer = 2
	b.collision_mask = 0
	add_child(b)
	var col = CollisionShape3D.new()
	b.add_child(col)
	if stage == 4:
		col.shape = SphereShape3D.new()
		col.shape.radius = 0.71
		for i in 5:
			var r = 0.72 - .145 * i
			cone(b, Vector3(0, 0, 0.022 * i), r, r, 0.036, ["b82026", "eee4cc", "b82026", "eee4cc", "ff3447"][i], 32).rotation.x = PI / 2
		block(b, Vector3(0, -.92, -.08), Vector3(0.12, 1.27, 0.15), STEEL)
	else:
		col.shape = CapsuleShape3D.new()
		col.shape.radius = 0.51
		col.shape.height = 2.12
		var fig = preload("res://Figura.gd").new()
		b.add_child(fig)
		fig.position.y = -1.06
		if guard292:
			fig.dress(rigs, 3, 0, "f26d57")
			fig.harness(1)
			fig.gear292(1, 1)
			fig.arm292(1, 4)
			fig.bones.get_node("Arca").material_override.set_shader_parameter("uniforme", true)
		else: fig.dress(rigs, kind, team, [AZ, OR, "ed4630"][team], stage in [2, 7])
		if stage in [2, 7]: fig.infect(kind)
		b.set_meta("rig", fig)
		footprint(b)
	return b

var sleepers = []
var cells = []
var feeds = [[], []]
var reactor_mat
var relay_mask = -1
const ALMA = Vector3(2.31, 0, -19.0)
func kit(scene, p, sz, rot):
	var item = scene.instantiate()
	add_child(item)
	item.position = p
	item.scale = Vector3.ONE * sz
	item.rotation.y = rot
	return item
func reactor(p):
	var pivot = p + Vector3.UP * 2.72
	var ball = MeshInstance3D.new()
	ball.mesh = SphereMesh.new()
	ball.mesh.radius = 1.11
	ball.mesh.height = 2.22
	reactor_mat = ShaderMaterial.new()
	reactor_mat.shader = preload("res://Plasma.gdshader")
	ball.material_override = reactor_mat
	add_child(ball)
	ball.position = pivot
	for j in 3:
		var rotor = Node3D.new()
		add_child(rotor)
		rotor.position = pivot
		rotor.rotation.y = j * 2.0
		waves.append(rotor)
		var rim = MeshInstance3D.new()
		rim.mesh = TorusMesh.new()
		rim.mesh.inner_radius = 1.29 + j * 0.239
		rim.mesh.outer_radius = 1.38 + j * 0.239
		rim.mesh.rings = 64
		rim.mesh.ring_segments = 8
		rim.material_override = mat([AZ, "c9ffff", OR][j])
		rotor.add_child(rim)
		rim.rotation.x = 0.52 + j * 0.49
		for k in 4:
			var v = Vector3(0, 0, 1.34 + j * 0.239).rotated(Vector3.UP, PI * 0.5 * k + j)
			var tooth = block(rim, v, Vector3(0.38, 0.19, 0.16), STEEL)
			tooth.rotation.y = PI * 0.5 * k + j
	for side in [-1, 1]:
		for i in 6:
			var r = 2.0 - i * 0.18
			var q = pivot + Vector3.UP * side * (2.7 - i * 0.148)
			cone(self, q, r, r, 0.16, STEEL if i % 3 != 1 else (AZ if side < 0 else OR), 36)
	light_at(pivot, AZ, 3.7, 9.0)
	block(self, p + Vector3.UP * 2.0, Vector3(2.55, 4.0, 2.55), "101d26", true).hide()
func relay_state(mask):
	if relay_mask == mask: return
	relay_mask = mask
	for i in 2:
		if mask & (1 << i):
			for part in feeds[i]: part.material_override = mat("8fffee")
			light_at([Vector3(-4, 2, 78), Vector3(4, 2, 38)][i], "8fffee", 2.1, 8.0)
func vault():
	for s in [-1, 1]:
		for j in 4:
			var p = Vector3(s * (2.31 + j * 1.78), 0, -19.72 + abs(j) * 0.36)
			var color = AZ if s < 0 else OR
			cone(self, p + Vector3.UP * 1.54, 0.78, 0.78, 3.16, STEEL, 12)
			block(self, p + Vector3.UP * 1.5, Vector3(1.5, 3.0, 1.51), STEEL, true)
			for h in [0.26, 2.92]:
				cone(self, p + Vector3.UP * h, 0.88, 0.88, 0.32, STEEL, 14)
				cone(self, p + Vector3.UP * h, 0.89, 0.89, 0.076, color, 14)
			block(self, p + Vector3(0, 1.58, 0.77), Vector3(1.34, 2.4, 0.08), "102230")
			var glass = block(self, p + Vector3(0, 1.58, 0.82), Vector3(1.26, 2.34, 0.032), "133e50")
			sleepers.append(glass)
			cells.append(glass)
			for side in [-1, 1]:
				block(self, p + Vector3(side * 0.66, 1.58, 0.84), Vector3(0.095, 2.4, 0.18), STEEL)
				block(self, p + Vector3(side * 0.66, 1.58, 0.946), Vector3(0.041, 2.29, 0.015), color)
			var fig = preload("res://Figura.gd").new()
			add_child(fig)
			fig.position = p + Vector3(0, 0.6, 1.084)
			fig.rotation.y = PI
			var child_cell = s == 1 and j == 0
			fig.dress(rigs, 0 if j % 2 == 1 else 1, 1, color)
			fig.scale = Vector3.ONE * (0.73 if child_cell else (0.93 if j % 2 else 1.0))
			if child_cell: fig.position.y += 0.25
			var cover = MeshInstance3D.new()
			cover.mesh = QuadMesh.new()
			cover.mesh.size = Vector2(1.33, 2.25)
			cover.material_override = ShaderMaterial.new()
			cover.material_override.shader = preload("res://Cristal.gdshader")
			cover.material_override.set_shader_parameter("opacity", 0.94 if child_cell else 0.68)
			cover.material_override.set_shader_parameter("tint", Color(color))
			cover.position = p + Vector3(0, 1.56, 1.48)
			add_child(cover)
			if child_cell:
				for k in 35:
					var h = 0.12 * exp(-.12 * (k - 16) * (k - 16)) * sin(k * 1.53)
					block(self, p + Vector3((k - 17) * 0.029, 1.5 + h, 1.533), Vector3(0.024, 0.04, 0.015), "ffce65")
			fig.set_active(false)
			fig.weapon.hide()
			fig.left.hide()
			fig.anim.play("Idle_FoldArms" if j % 2 == 0 else "Idle", 0.0)
			fig.anim.advance(0.15 + j * 0.22)
			fig.anim.pause()
			fig.body.rotation.x = 0.085
			if j > 1: features.append([fig, 4])
			var id = 312 - j if s > 0 else 308 - j
			sign3(("ALMA   /   " if id == 312 else "Nº   ") + str(id), p + Vector3(0, 2.44, 1.515), 0, 0.0018, "ffce65" if id == 312 else "c9ffff")
		for k in 3:
			for j in 12:
				var a = Vector3(s * (7.9 - k * 0.43), 5.65, 0)
				var start = a + Vector3(0, -sin(j * PI / 6) * (k * 0.42 + 0.5) - 1.49, j * 4 - 24)
				var finish = a + Vector3(0, -sin((j + 1) * PI / 6) * (k * 0.42 + 0.5) - 1.49, j * 4 - 20)
				beam(start, finish, 0.088, "101d26")
	sign3("A R C A", Vector3(-4.4, 3.78, -19.1), 0, 0.009, AZ)
	sign3("R U P T U R A", Vector3(4.4, 3.78, -19.1), 0, 0.009, OR)
func reveal(w):
	if w < 0: return
	reactor_mat.set_shader_parameter("pulse", 1.0 if w > 0 else 0.15)
	for idx in cells.size():
		var pane = cells[idx]
		var change = pane.create_tween()
		change.tween_interval(idx * 0.145)
		change.tween_callback(func(): pane.material_override = mat(AZ if idx < 4 or w == 0 else OR))
	light_at(Vector3((w - 1) * 3, 3, -16), [AZ, OR, "c9ffff"][w], 2.7, 8)
func decorate(p, team, c, stone):
	for s in [-1, 1]:
		if team == 0:
			kit(load("res://structure_tall.gltf"), p + Vector3(11 * s, 0, -31), 5.6, 0)
			kit(load("res://cargo_A_stacked.gltf"), p + Vector3(s * 10, 2.0, 10), 1.84, PI / 2)
			kit(load("res://lights.gltf"), p + Vector3(s * 7, 0, 13.2), 3.86, PI)
			light_at(p + Vector3(s * 7, 3, 13.8), AZ, 2.35, 7.0)
		else:
			kit(load("res://banner_patternA_red.glb"), p + Vector3(s * 9.9, 1.07, 10.58), 1.72, 0.0)
			kit(load("res://torch_lit.glb"), p + Vector3(s * 8.66, 2.34, 10.89), 1.3, 0.0)
			kit(load("res://sword_shield_gold.glb"), p + Vector3(s * 10, 1.02, 11.1), 0.79, 0.0)
			light_at(p + Vector3(s * 8.66, 2.82, 11.58), OR, 3.06, 6.5)
	if team == 1:
		kit(load("res://chest_gold.glb"), p + Vector3(6.82, 0.08, 14), 0.84, -.42)
	else:
		kit(load("res://containers_B.gltf"), p + Vector3(7.35, 0, 14.6), 3.4, 0)
	light_at(p + Vector3(-3.1, 2.9, 16.7), "ffd4a4", 2.35, 5.6)
	light_at(p + Vector3(4, 2, 16), "f9efd5", 1.88, 4.4)
	sign3("ARSENAL   /   1   2   3", p + Vector3(4.6, 2.8, 14.2), 0, 0.0036, c)
	for x in [-14, 14]:
		sign3("CAMPO DE TIRO", p + Vector3(x, 3.13, -22.4), 0, 0.006, c)
		for j in 5: block(self, p + Vector3(x + j * 1.71 - 3.42, 1.31, -23), Vector3(1.66, 2.62, 0.62), stone)

	for s in [-1, 1]:
		for j in 4:
			var q = p + Vector3(s * (3.9 + j * 1.75), 0, -26.92)
			block(self, q + Vector3.UP * 3.17, Vector3(1.25, 4.1, 0.115), "214d64" if team == 0 else "84271f")
			block(self, q + Vector3(0, 3.63, 0.088), Vector3(0.54, 0.54, 0.042), c).rotation.z = 0.785
			block(self, q + Vector3(0, 2.42, 0.087), Vector3(0.08, 1.68, 0.04), c)
		for j in 8:
			var q = p + Vector3(s * 19, 0, -21 + j * 6)
			block(self, q + Vector3.UP * 5.32, Vector3(1, 1.05, 5.95), stone)
			block(self, q + Vector3.UP * 4.79, Vector3(1.06, 0.104, 5.95), c)
			if team == 1:
				for i in 3: block(self, q + Vector3(0, 6.79, i * 2 - 2), Vector3(1.85, 1.21, 1), stone)
			else:
				var h = rng.randf_range(8, 21)
				block(self, q + Vector3(s * 10, h * 0.5, 0), Vector3(5, h, 5.9), STEEL)
				for y in range(6, int(h), 2): block(self, q + Vector3(s * 7.41, y, 0), Vector3(0.19, 0.21, 3.78), c)
		for z in [-13, -3, 7, 17]:
			block(self, p + Vector3(s * 6, 0.029, z), Vector3(0.13, 0.035, 8), c)
	var table = p + Vector3(4.6, 0, 14)
	block(self, table + Vector3(0, 1.35, 0), Vector3(3.66, 2.26, 0.23), STEEL if team == 0 else "92694a")
	for j in 3:
		var weapon = preload("res://Arma.gd").new()
		add_child(weapon)
		weapon.position = table + Vector3(-.37, 0.736 + j * 0.718, 0.27)
		weapon.rotation.y = -PI / 2
		weapon.scale = Vector3.ONE * 1.43
		weapon.mount(self, j)
		for element in weapon.get_children():
			if element is MeshInstance3D and (element.position.y < -.071 or (element.position.x < -.045 and element.position.y < 0)): element.hide()
func scenery():
	for pt in [Vector3(-7.4, 0, 71), Vector3(-27, 0, -13)]:
		for j in 10:
			var pos = pt + Vector3(0.79, 0.15, 0).rotated(Vector3.UP, j * 0.628)
			cone(self, pos, 0.291, 0.203, 0.345, "58604f", 7)
		for j in 6:
			var log = cone(self, pt + Vector3(0, 0.38, 0), 0.139, 0.108, 1.56, "503628")
			log.rotation = Vector3(0.79, j * 1.047, 0.27)
			cone(self, pt + Vector3(0.28, 0.54, 0).rotated(Vector3.UP, j), 0.24, 0.01, 1.11 - .099 * j, OR if j % 2 else "ffce65", 5).rotation.z = 0.118 * j
		light_at(pt + Vector3.UP, "ff8330", 4, 6)
		for i in 2: cone(self, pt + Vector3(-2.2, 0.34 + i * 0.51, 0), 0.34, 0.31, 3.08, "503628").rotation.x = PI / 2
		var tent = pt + Vector3(0, 0, -4)
		for side in [-1, 1]:
			block(self, tent + Vector3(side * 0.86, 1, 0), Vector3(2.66, 0.065, 3.35), "77724f").rotation.z = side * -.88
			cone(self, tent + Vector3(0, 1, side * 1.69), 0.058, 0.044, 2.28, "503628")
	for pt in [Vector3(31, 0, -28), Vector3(-20, 0, -59)]:
		for i in 4:
			column(pt + Vector3(2.4 * i, 0, 0), [4.0, 6.0, 6.0, 2.7][i], "cec0ac", true)
		block(self, pt + Vector3(3.6, 6.44, 0), Vector3(4.32, 0.94, 1.83), "cec0ac")
	for pt in [Vector3(26, 0, 55), Vector3(-30, 0, 11), Vector3(30, 0, -38)]:
		sign3("04    /    REFUGIO", pt + Vector3(0, 3.52, 3.61), 0, 0.0033)
	for x in [-1, 1]:
		for j in 38:
			var q = Vector3(x * rng.randf_range(10, 48), -.48, rng.randf_range(-84, 86))
			if q.distance_to(Vector3(26, 0, 55)) < 7 or q.distance_to(Vector3(-30, 0, 11)) < 7 or q.distance_to(Vector3(30, 0, -38)) < 7: continue
			if abs(q.z - 40 + q.x * 0.24) < 6 or abs(q.z + 4 - q.x * 0.22) < 6 or abs(q.z + 49 + 0.18 * q.x) < 6: continue
			var r = rng.randf_range(0.75, 2.23)
			q.y += altura(q)
			instance("rockLarge", pebble, "58604f", q, Vector3(r * 1.35, r * 1.23, r * 1.75), q.z)


const REFUGIOS = [Vector3(-14, 0, 42), Vector3(24, 0, 1), Vector3(-25, 0, -46), Vector3(26, 0, 55), Vector3(-30, 0, 11), Vector3(30, 0, -38)]
func curso(x):
	return 21.5 + sin(0.148 * x) * 2.6 + sin(x * 0.31) * 0.8
func altura(p):
	if stage == 7: return preload("res://Cuenca26.gd").elev(p.x, p.z, get_parent().wild.town294, get_parent().wild.ridge295)
	var x = p.x
	var z = p.z
	var factor = smoothstep(5.0, 19.0, absf(x)) * smoothstep(-70.0, -55.0, z)
	var channel = absf(z - curso(x))
	if channel < 4.0: return -.48 * (1.0 - smoothstep(0.9, 3.1, channel))
	if factor < 0.001: return 0.0
	for h in REFUGIOS:
		factor *= smoothstep(6.5, 15.0, Vector2(h.x - x, h.z - z).length())
	for t in [Vector2(11, 38), Vector2(22, -26), Vector2(-27, -13), Vector2(19, 61), Vector2(-27, 16), Vector2(35, -28), Vector2(-16, -59), Vector2(-8, 70)]:
		factor *= smoothstep(5.5, 11.0, t.distance_to(Vector2(x, z)))
	return factor * smoothstep(4.0, 10.0, channel) * (2.1 + 1.4 * sin(x * 0.163 + z * 0.05) + 0.98 * cos(z * 0.185 - x * 0.087) + 0.33 * sin(z * 0.44 + x * 0.35))
func tierra(p):
	return Vector3(p.x, altura(p), p.z)
func riverbed():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(-55, 55):
		for z in range(-90, 90):
			var a = tierra(Vector3(x, 0, z))
			var b = tierra(Vector3(x + 1, 0, z))
			var c = tierra(Vector3(x + 1, 0, z + 1))
			var d = tierra(Vector3(x, 0, z + 1))
			for pt in [a, b, c, a, c, d]: st.add_vertex(pt)
	st.index()
	st.generate_normals()
	var ground = MeshInstance3D.new()
	ground.mesh = st.commit()
	add_child(ground)
	ground.create_trimesh_collision()
	ground.get_child(0).collision_layer = 5
	var mat_ground = ShaderMaterial.new()
	mat_ground.shader = preload("res://Tierra.gdshader")
	mat_ground.set_shader_parameter("luz", load("res://Luz.png"))
	mat_ground.set_shader_parameter("floor_color", load("res://forest_ground_04_Diffuse.jpg"))
	mat_ground.set_shader_parameter("floor_normal", load("res://forest_ground_04_nor_gl.jpg"))
	mat_ground.set_shader_parameter("bank", load("res://Ground024_1K-JPG_Color.jpg"))
	mat_ground.set_shader_parameter("bank_normal", load("res://Ground024_1K-JPG_NormalGL.jpg"))
	mat_ground.set_shader_parameter("fallen", load("res://forest_Diffuse.jpg"))
	mat_ground.set_shader_parameter("fallen_normal", load("res://forest_nor_gl.jpg"))
	relief.append(mat_ground)
	ground.material_override = mat_ground
	var water = block(self, Vector3(0, -.203, 21.5), Vector3(111, 0.05, 15), "234642")
	var wet = ShaderMaterial.new()
	wet.shader = preload("res://Agua.gdshader")
	water.material_override = wet
	for s in [-1, 1]:
		wall(Vector3(s * 55, 4, 0), Vector3(0.2, 16, 180))
		wall(Vector3(0, 4, s * 90), Vector3(110, 16, 0.2))
		for i in 96:
			var x = rng.randf_range(-54, 54)
			var pt = tierra(Vector3(x, 0, curso(x) + s * rng.randf_range(1.3, 2.35)))
			var r = rng.randf_range(0.07, 0.45)
			instance("rockBank", pebble, "58604f", pt, Vector3(r, r * 0.7, r * 1.36), x)
var cards = []
var timber
var fir294
var twig294
var pebble
func grow(key, mesh, tr):
	if not groups.has(key): groups[key] = [mesh, []]
	groups[key][1].append(tr)
func leaves(p, cell, w, h, angle, roll = 0.0):
	var basis = Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, roll)
	var size = 46 if cell < 2 else 32
	var key = ("leaf" if cell < 2 else "grassFrond") + str(cell) + "_%d_%d" % [floori(p.x / size), floori(p.z / size)]
	grow(key, cards[cell], Transform3D(basis.scaled_local(Vector3(w, h, 1)), p))
func branch(a, b, r, twig = false):
	var dir = b - a
	var basis = Basis(Quaternion(Vector3.UP, dir.normalized()))
	grow(("twig" if twig else "bark") + "%d/%d" % [floori(a.x / 48), floori(a.z / 48)], twig294 if twig else timber, Transform3D(basis.scaled_local(Vector3(r, dir.length(), r)), (a + b) * 0.5))
var old_oaks = []
func oak(at, h, r, solid):
	var p = tierra(at) if stage == 1 else at
	old_oaks.append(p)
	var crest = p + Vector3(rng.randf_range(-.98, 0.98), h * 0.79, rng.randf_range(-.82, 0.82))
	if (duel and not solid and fposmod(at.x * 53.0 + at.z * 97.0, 1.0) < 0.33) or (stage == 7 and fposmod(at.x * 53.0 + at.z * 97.0, 1.0) < 0.74):
		if solid: wall(p + Vector3.UP * 2.5, Vector3(r * 1.26, 5.4, r * 1.26))
		if not fir294:
			var arbol = preload("res://Arte28.gd").new().create(self, "pino_0")
			fir294 = arbol.mesh
			fir294.surface_set_material(0, arbol.material_override)
			arbol.free()
		var size = Vector3(1.65 * r, h * 0.104, 1.65 * r)
		grow("abeto%d/%d" % [floori(at.x / 48), floori(at.z / 48)], fir294, Transform3D(Basis(Vector3.UP, at.z).scaled_local(size), p))

		for j in 15: rng.randf()
		return
	branch(p - Vector3.UP * 0.37, crest, r)
	if solid: wall(p + Vector3.UP * 2.5, Vector3(r * 1.26, 5.4, r * 1.26))
	for j in 5:
		var ang = rng.randf() * TAU
		var axis = Vector3(cos(ang), 0, -sin(ang))
		var start = p.lerp(crest, 0.49 + 0.085 * j)
		var end = start + axis * h * rng.randf_range(0.14, 0.27) + Vector3.UP * h * 0.154
		branch(start, end, r * 0.375, true)
		if absf(at.x) < 38:
			branch(p + Vector3.UP * r * 0.92, p + axis * r * 2.5 - Vector3.UP * 0.16, r * 0.52, true)
			leaves((start + end) * 0.5, 1, h * 0.32, h * 0.28, ang, 0.29)
		leaves(end, 0, h * 0.55, h * 0.42, ang + 0.48, rng.randf_range(-.78, 0.78))
	leaves(crest, 0, h * 0.7, h * 0.56, at.x, 0.8)
	leaves(crest, 0, h * 0.7, h * 0.56, at.x + 1.6, -.54)
func grove(only_assets = false):
	for j in 4:
		var quad = QuadMesh.new()
		var m = ShaderMaterial.new()
		m.shader = preload("res://Follaje.gdshader")
		m.set_shader_parameter("hoja", load("res://Fronda.png"))
		m.set_shader_parameter("cell", Vector2(j % 2, int(j / 2)))
		m.set_shader_parameter("luz", load("res://Luz.png"))
		m.set_shader_parameter("high", 1.0 if j < 2 else 0.0)
		if only_assets: m.set_shader_parameter("autumn", true)
		quad.material = m
		cards.append(quad)
	timber = CylinderMesh.new()
	timber.radial_segments = 6
	timber.rings = 0
	timber.top_radius = 0.255
	timber.bottom_radius = 0.69
	timber.cap_top = false
	timber.cap_bottom = false
	timber.height = 1
	timber.material = mat("503628")
	timber.material.set_shader_parameter("bark", true)
	twig294 = timber.duplicate()
	twig294.radial_segments = 3
	pebble = SphereMesh.new()
	pebble.rings = 2
	pebble.radial_segments = 6
	if only_assets: return
	riverbed()
	for p in [Vector3(-5.6, 0, 76), Vector3(3.15, 0, 73), Vector3(-3.6, 0, 64), Vector3(4.5, 0, 65), Vector3(6.7, 0, 77), Vector3(-11, 0, 74), Vector3(-5.3, 0, 56), Vector3(6, 0, 53)]:
		oak(p, rng.randf_range(9.0, 15.0), rng.randf_range(0.62, 0.94), true)
	for i in 470:
		var p = Vector3(rng.randf_range(-55, 55), 0, rng.randf_range(-83, 89))
		var x = p.x
		var z = p.z
		var skip = absf(x - 2.5 * sin(z * 0.085)) < 3.8 or absf(z - curso(x)) < 3.0 or absf(z - 40 + x * 0.24) < 2.6 or absf(z + 4 - x * 0.22) < 3 or absf(z + 49 + 0.18 * x) < 3.0
		for t in REFUGIOS:
			if p.distance_to(t) < 7.25: skip = true
		for t in [Vector3(-7, 0, 69), Vector3(11, 0, 36), Vector3(22, 0, -28), Vector3(-27, 0, -15), Vector3(-2, 0, 81), Vector3(-14, 0, 54), Vector3(24, 0, 14), Vector3(-25, 0, -33)]:
			if p.distance_to(t) < 5.0: skip = true
		for q in preload("res://Expedicion24.gd").SITES:
			if p.distance_to(q) < 5.9: skip = true
		if skip: continue
		oak(p, rng.randf_range(8.3, 18.9), rng.randf_range(0.29, 0.77), true)
	for i in 7000:
		var p = Vector3(rng.randf_range(-53, 53), 0, rng.randf_range(-83, 87))
		var skip = absf(p.x - 2.5 * sin(p.z * 0.085)) < 1.44 or absf(p.z - curso(p.x)) < 1.62
		for t in REFUGIOS:
			if p.distance_to(t) < 4.84: skip = true
		if skip: continue
		var fern = i % 5 == 0
		var r = rng.randf_range(0.43, 1.07) if fern else rng.randf_range(0.15, 0.55)
		var q = tierra(p) + Vector3.UP * r * 0.44
		for j in 2: leaves(q, 2 if fern else 3, r * 1.63, r, i + j * 1.56)
	for i in 520:
		var p = Vector3(rng.randf_range(-52, 52), 0, rng.randf_range(-84, 86))
		var r = rng.randf_range(0.05, 0.32)
		instance("rockBank", pebble, "58604f", tierra(p), Vector3(r, r * 0.51, r * 1.32), i)

var red
func navegar():
	red = AStarGrid2D.new()
	red.region = Rect2i(-54, -88, 109, 171) if stage == 1 else (Rect2i(-54, -26, 109, 135) if stage == 2 else Rect2i(-148, -148, 297, 297))
	if stage == 7: red.region = Rect2i(-497, -497, 995, 995)
	if duel:
		var w = int(maps25.map.w) if maps25 else 90
		var h = int(maps25.map.h) if maps25 else 45
		red.region = Rect2i(-w + 1, -h + 1, w * 2 - 1, h * 2 - 1)
	red.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	red.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	red.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	red.update()
	if stage == 2:
		for x02 in range(-54, 55):
			if abs(x02) <= 34: continue
			for z02 in range(-26, 109):
				if abs(z02 - (90 if x02 < 0 else 52)) > 14: red.set_point_solid(Vector2i(x02, z02))
	for obstacle in get_children():
		if obstacle.has_meta("roof") or not obstacle is StaticBody3D or not obstacle.collision_layer & 4: continue
		var shape = obstacle.get_child(0).shape
		if not shape is BoxShape3D: continue
		var p = obstacle.position
		var extent = shape.size * 0.5

		var ground_level = altura(p) if stage in [1, 7] else 0.0
		if not duel and (p.y + extent.y < ground_level + 0.22 or p.y - extent.y > ground_level + 2.25): continue
		for x in range(ceili(p.x - extent.x - .54), floori(p.x + extent.x + 0.54) + 1):
			for z in range(ceili(p.z - extent.z - .54), floori(p.z + extent.z + 0.54) + 1):
				if red.is_in_bounds(x, z): red.set_point_solid(Vector2i(x, z))
	if stage == 7 and get_parent().wild.ridge295: preload("res://Altura295.gd").path_grid(red)
func cell(p):
	var key = Vector2i(roundi(p.x), roundi(p.z))
	if red.is_in_boundsv(key) and not red.is_point_solid(key): return key

	var best = Vector2i.ZERO
	var margin = INF
	for r in range(1, 6):
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				if maxi(absi(x), absi(y)) != r: continue
				var q = key + Vector2i(x, y)
				if not red.is_in_boundsv(q) or red.is_point_solid(q): continue
				var distance = Vector2(q).distance_squared_to(Vector2(p.x, p.z))
				if distance < margin:
					margin = distance
					best = q
		if margin < (r + 0.5) * (r + 0.5): return best
	return best
func path(a, b):
	return red.get_id_path(cell(a), cell(b))
func free_place(pos):
	var q = cell(pos)
	var pt = Vector3(q.x, 0, q.y)
	if stage in [1, 7]: pt = tierra(pt)
	elif duel and maps25: pt.y = maps25.suelo(pt)
	return pt + Vector3.UP * 1.06
func jefe(body, n):
	var rig = body.get_meta("rig")
	var size = [1.74, 1.55, 2.23][n]
	rig.scale *= size
	var col = body.get_child(0)
	col.shape.radius = 0.52 * size
	col.shape.height = 2.12 * size
	col.position.y = 1.06 * (size - 1.0)
	rig.crown_for(n)
func crystal():
	var prism = Node3D.new()
	add_child(prism)
	cone(prism, Vector3.UP * 0.21, 0.245, 0.001, 0.42, "ffce65", 6)
	cone(prism, -Vector3.UP * 0.21, 0.001, 0.245, 0.42, "ffce65", 6)
	cone(prism, Vector3.UP * 1.35, 0.026, 0.009, 2.8, "ffce65", 8)
	for j in 3: block(prism, Vector3.ZERO, Vector3(0.037, 0.605, 0.035), "c9ffff").rotation.z = j * PI / 3
	prism.hide()
	return prism

var features = []
var relief = []
var surface_map
var grouped = { }
var special_meshes = { }
var active_detail = 2
var atmosphere
var climate = 0
var precipitation
func pbr(img, bump, freq, hue):
	var m = ShaderMaterial.new()
	m.shader = preload("res://Superficie.gdshader")
	m.set_shader_parameter("albedo", img)
	m.set_shader_parameter("bump", bump)
	m.set_shader_parameter("freq", freq)
	m.set_shader_parameter("hue", hue)
	relief.append(m)
	return m
func meshes(scene):
	var tmp = scene.instantiate()
	var arr = []
	for node in tmp.find_children("*", "MeshInstance3D", true, false):
		arr.append(node.mesh)
	if tmp is MeshInstance3D: arr.append(tmp.mesh)
	tmp.free()
	return arr
func prop(key, mesh, p, size, angle):
	var bucket = "detail" + key + "_%d_%d" % [floori(p.x / 30), floori(p.z / 30)]
	grow(bucket, mesh, Transform3D(Basis(Vector3.UP, angle).scaled_local(Vector3.ONE * size), p))
func decoration():
	var barrels = meshes(load("res://wooden_barrels_01.glb")) if stage != 2 else []
	if stage == 1:
		if active_detail == 0:
			deferred_forest = true
			return
		restore_forest()
		var rocks = meshes(load("res://rock_moss_set_01.glb"))
		var trunks = meshes(load("res://tree_stump_01.glb"))
		var ferns = meshes(load("res://fern_02.glb"))
		var rand_local = RandomNumberGenerator.new()
		rand_local.seed = 127
		for i in 155:
			var x = rand_local.randf_range(-49, 49)
			var z = rand_local.randf_range(-78, 76)
			if abs(x) < 3: continue
			var q = tierra(Vector3(x, 0, z))
			var valid = true
			for c in REFUGIOS:
				if q.distance_to(c) < 5.8: valid = false
			if not valid: continue
			var s = rand_local.randf_range(0.65, 1.75)
			prop("fern" + str(i % 4), ferns[i % 4], q, s, i * 1.7)
			if i % 4 == 0: prop("stump", trunks[0], q - Vector3.UP * 0.07, s, i)
			elif i % 2 == 0: prop("roc" + str(i % 6), rocks[i % 6], q - Vector3.UP * 0.14, s, i)
		for i in 48:
			var x = rand_local.randf_range(-45, 45)
			var q = tierra(Vector3(x, 0, curso(x) + (2.0 if i % 2 else -2.0)))
			prop("roc" + str(i % 6), rocks[i % 6], q - Vector3.UP * 0.14, rand_local.randf_range(0.54, 1.44), i)
		for j in 6:
			var c = REFUGIOS[j]
			prop("barrel", barrels[0], c + Vector3(3.24, 0, 4.4), 1.14, j)
			prop("barrel", barrels[0], c + Vector3(2.38, 0, 4.52), 0.92, j - .47)
		for j in 3:
			prop("roc" + str(j), rocks[j], Vector3(2.25 + j * 0.7, -.1, 77.5 - j * 0.37), 1.21 + j * 0.26, j)
			prop("fern" + str(j), ferns[j], Vector3(1.9 + j * 0.52, 0, 78 - j * 0.29), 1.5, j)
		prop("stump", trunks[0], Vector3(-4.84, 0, 74.56), 1.93, 1.22)
		for p in [Vector3(-3.86, 0, 75), Vector3(-4.92, 0, 75.4), Vector3(-5.63, 0, 72), Vector3(-3.96, 0, 70)]:
			prop("fern0", ferns[0], p, 1.62, p.x)
	elif stage in [4, 5]:
		for s in [-1, 1]:
			for j in 5:
				var pt = Vector3(side_id * 180 if stage == 4 else 0, 0, 0)
				pt += Vector3(s * (20.8 if stage == 4 else 54), 0, j * 9 - 18)
				prop("barrel", barrels[0], pt, 1.15, j)
var deferred_forest = false
func set_detail(v):
	if stage == 7: get_parent().wild.world.detail295(v)
	if district294: district294.apply(v)
	if duel: puente.quality(v)
	if is_instance_valid(pavimento20):
		pavimento20.material_override = barato20 if v == 0 else fino20
	if stage == 1 and v > 0 and deferred_forest:
		deferred_forest = false
		active_detail = v
		decoration()
		batch()
	active_detail = v
	atmosphere.adjustment_enabled = v > 0
	for l in local_lights:
		if stage == 7 or duel: l.visible = v >= 2
		l.distance_fade_enabled = true
		l.distance_fade_begin = [12.0, 17.0, 26.0, 40.0, 61.0][v]
		l.distance_fade_length = 6.0
	for piece in ornaments:
		piece.visible = v >= 1
	for mote in motes:
		mote.visible = v >= 2
		mote.emitting = v >= 2
	for sheet in shafts_light: sheet.visible = climate == 0 and v >= 1
	sun.shadow_enabled = v >= 2 and (not duel or v >= 3)
	sun.directional_shadow_max_distance = 32 if v == 2 else (76 if v == 4 else 59)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if v == 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	for m in relief:
		m.set_shader_parameter("relief", v >= 2)
	for entry in features:
		var node = entry[0]
		var type = entry[1]
		match type:
			0:
				node.multimesh.visible_instance_count = int(node.multimesh.instance_count * [0.19, 0.44, 0.76, 1.0, 1.0][v])
				node.visibility_range_end = [18, 27, 39, 56, 72][v]
			1:
				node.multimesh.visible_instance_count = maxi(1, int(node.multimesh.instance_count * [0.42, 0.68, 0.85, 1.0, 1.0][v]))
				node.visibility_range_end = [59, 76, 90, 105, 133][v]
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if v >= (3 if stage == 7 else 2) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			2:
				node.visibility_range_end = [14, 22, 32, 47, 64][v]
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			3:
				node.visible = v >= 1
				node.visibility_range_end = [17, 25, 38, 55, 78][v]
			4: node.visible = v >= 1
			5:
				node.visible = v >= 1
				node.visibility_range_end = [20, 32, 52, 74, 98][v]
	if is_instance_valid(precipitation):
		precipitation.visible = v > 0
		precipitation.emitting = v > 0 and climate in [1, 2]
func collapse_static():

	var batches = { }
	for n in get_children():
		if not n is MeshInstance3D or not n.visible or n in waves or n in sleepers or n.get_child_count() > 0: continue
		if not n.material_override: continue
		if n == pavimento20: continue
		var geo = n.mesh
		var key = str(n.material_override.get_instance_id())
		var sz = Vector3.ONE
		if geo is BoxMesh:
			key += "Box"
			sz = geo.size
		elif geo is CylinderMesh and geo.bottom_radius > 0:
			key += "Rod" + str(snappedf(geo.top_radius / geo.bottom_radius, 0.01)) + "x" + str(geo.radial_segments)
			sz = Vector3(geo.bottom_radius, geo.height, geo.bottom_radius)
		else: continue
		if not batches.has(key): batches[key] = []
		batches[key].append([n, sz])
	for key in batches:
		var items = batches[key]
		if items.size() < 2: continue
		var src = items[0][0]
		var geo = src.mesh.duplicate()
		if geo is BoxMesh: geo.size = Vector3.ONE
		else:
			geo.top_radius /= geo.bottom_radius
			geo.bottom_radius = 1.0
			geo.rings = 0
			geo.height = 1.0
		geo.material = src.material_override
		for entry in items:
			var n = entry[0]
			var tr = n.transform
			tr.basis = tr.basis.scaled_local(entry[1])
			if stage == 5 and not duel and items.size() > 82:
				var sector = int(tr.origin.x > 28) - int(tr.origin.x < -28)
				grow("static" + key + "_" + str(sector), geo, tr)
			else: grow("static" + key, geo, tr)
			n.free()

var beacons = []
func control_areas():
	for j in 2:
		var point = Vector3(-94.0 if j == 0 else 94.0, 0, 0)
		var mark = Node3D.new()
		add_child(mark)
		mark.position = point
		beacons.append(mark)
		var c = AZ if j == 0 else "ff7ecb"
		for k in 28:
			var a = TAU * k / 28
			block(mark, Vector3(sin(a) * 5, 0.045, cos(a) * 5), Vector3(0.91, 0.047, 0.122), "ffce65").rotation.y = a
		for s in [-1, 1]:
			var p = point + Vector3(3.8 * s, 0, 0)
			cone(self, p + Vector3.UP * 1.4, 0.29, 0.15, 2.8, STEEL)
			cone(self, p + Vector3.UP * 2.92, 0.24, 0.01, 0.63, c)
			cone(self, p + Vector3.UP * 2.56, 0.05, 0.23, 0.35, c)
		var tag = Label3D.new()
		mark.add_child(tag)
		tag.position.y = 3.35
		tag.text = "OESTE   /   02" if j == 0 else "ESTE   /   01"
		tag.modulate = Color(c)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.font_size = 48
		tag.pixel_size = 0.009
		tag.visibility_range_end = 38
func set_beacon_owner(j, f):
	for obj in beacons[j].get_children():
		if obj is MeshInstance3D: obj.material_override = mat("ffce65" if f < 0 else (AZ if f == 0 else OR))
func weather(w):
	climate = w
	for card in cards: card.material.set_shader_parameter("gust", [0.93, 2.35, 3.6, 0.18][w])
	for sheet in shafts_light: sheet.visible = w == 0 and active_detail >= 1
	if not is_instance_valid(precipitation):
		precipitation = CPUParticles3D.new()
		precipitation.amount = 260
		precipitation.lifetime = 1.1
		precipitation.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		precipitation.emission_box_extents = Vector3(11, 0, 11)
		precipitation.direction = Vector3(0.12, -1, 0)
		precipitation.spread = 4.0
		precipitation.initial_velocity_min = 12.0
		precipitation.initial_velocity_max = 16.0
		precipitation.mesh = BoxMesh.new()
		precipitation.mesh.size = Vector3(0.009, 0.33, 0.009)
		precipitation.mesh.material = mat("9ebfd3")
		precipitation.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(precipitation)
	precipitation.emitting = w in [1, 2] and active_detail > 0
	precipitation.visible = active_detail > 0
	var time_shift = create_tween().set_parallel()
	time_shift.tween_property(sun, "light_color", Color(["ffe6b5", "d2e3f0", "ff955c", "9dbbfa"][w]), 2.4)
	time_shift.tween_property(sun, "light_energy", [1.19, 0.66, 0.87, 0.4][w], 2.4)
	time_shift.tween_property(atmosphere, "fog_light_color", Color(["95b9ae", "90a9ae", "cf7054", "405270"][w]), 2.4)
	time_shift.tween_property(atmosphere, "fog_density", [0.012, 0.017, 0.012, 0.018][w], 2.4)
	time_shift.tween_property(atmosphere, "ambient_light_energy", [0.59, 0.58, 0.55, 0.52][w], 2.4)
	if atmosphere.sky.sky_material is ShaderMaterial:
		time_shift.tween_property(atmosphere.sky.sky_material, "shader_parameter/ambiente", Color(["fff9e9", "bfd4e5", "ffad7c", "465785"][w]), 2.4)
	else:
		time_shift.tween_property(atmosphere.sky.sky_material, "sky_top_color", Color(["336792", "506579", "493e62", "101c34"][w]), 2.4)
		time_shift.tween_property(atmosphere.sky.sky_material, "sky_horizon_color", Color(["fae9ce", "939ca6", "ffae67", "596779"][w]), 2.4)
func restore_forest():
	var roots = meshes(load("res://pine_roots.glb"))
	var old = meshes(load("res://dead_tree_trunk.glb"))[0]
	var plants = [meshes(load("res://Flower_3_Group.gltf"))[0], meshes(load("res://Bush_Common_Flowers.gltf"))[0], meshes(load("res://Mushroom_Common.gltf"))[0]]
	var trees = [meshes(load("res://CommonTree_2.gltf"))[0], meshes(load("res://DeadTree_1.gltf"))[0], meshes(load("res://TwistedTree_3.gltf"))[0]]
	for i in trees.size():
		var tree_mesh = trees[i]
		for j in tree_mesh.get_surface_count():
			var mat_tree = tree_mesh.surface_get_material(j)
			if mat_tree is StandardMaterial3D:
				mat_tree.albedo_color = Color("9d997b" if j == 0 else "a8bf7c")
				if j > 0:
					mat_tree.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					mat_tree.alpha_scissor_threshold = 0.4
					mat_tree.cull_mode = BaseMaterial3D.CULL_DISABLED
	var seeded = RandomNumberGenerator.new()
	seeded.seed = 7826
	for j in old_oaks.size():
		var at = old_oaks[j]
		if j % 5 == 0:
			prop("roots" + str(j % 2), roots[j % 2], at - Vector3.UP * 0.04, seeded.randf_range(1.45, 2.7), j)
		if j % 11 == 0:
			var id = j % 3
			var tr = Transform3D(Basis(Vector3.UP, j).scaled_local(Vector3.ONE * [1.34, 0.85, 0.65][id]), at - Vector3.UP * 0.18)
			grow("woods" + str(id) + "_" + str(floori(at.z / 40)), trees[id], tr)
		if j % 2 == 0:
			var type = j % 3
			var q = tierra(at + Vector3(0.97, 0, 0.76).rotated(Vector3.UP, j))
			prop("shrub" + str(type), plants[type], q - Vector3.UP * 0.02, [0.31, 0.83, 0.58][type], j)
	for j in 10:
		var pt = [Vector3(-2.4, 0, 72), Vector3(4.8, 0, 50), Vector3(-10, 0, 54), Vector3(-19, 0, 48), Vector3(20, 0, 13), Vector3(31, 0, 10), Vector3(-19, 0, -33), Vector3(-31, 0, -39), Vector3(4, 0, -25), Vector3(-7, 0, -65)][j]
		pt = tierra(pt)
		for k in 3:
			var q = pt + Vector3(0, 0.245 if k == 2 else -.04, 0.21 * (k - 1) if k < 2 else -.09)
			grow("fallen", old, Transform3D(Basis(Vector3.UP, PI if k == 0 else 0.0).scaled_local(Vector3(4.5, 4.6, 4.4)), q))
		wall(pt + Vector3(0, 0.32, -.09), Vector3(3.7, 0.64, 0.55))
	for j in 31:
		var x = seeded.randf_range(-35, 35)
		var pt = tierra(Vector3(x, 0, curso(x) + (-1 if j % 2 else 1) * seeded.randf_range(1.8, 2.8)))
		prop("flowers", plants[0], pt, 0.21 + seeded.randf() * 0.19, j)


var nav_area
var nav_count = 0
func build_navigation():
	var region = NavigationRegion3D.new()
	region.use_edge_connections = false
	var mesh = NavigationMesh.new()
	var points = PackedVector3Array()
	var rect = red.region
	var w = rect.size.x + 1
	for z in range(rect.position.y, rect.end.y + 1):
		for x in range(rect.position.x, rect.end.x + 1): points.append(Vector3(x - .5, 0, z - .5))
	mesh.vertices = points
	var faces = []
	for z in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if red.is_point_solid(Vector2i(x, z)): continue
			var a = (z - rect.position.y) * w + x - rect.position.x
			faces.append(PackedInt32Array([a, a + 1, a + w + 1, a + w]))
	mesh.set("polygons", faces)
	region.navigation_mesh = mesh
	add_child(region)
	nav_area = region
func route_for(a, b):
	if nav_area:
		var nav_map = nav_area.get_navigation_map()
		if NavigationServer3D.map_get_iteration_id(nav_map) > 0:
			var u = cell(a)
			var v = cell(b)
			var end = Vector3(v.x, 0, v.y)
			var pts = NavigationServer3D.map_get_path(nav_map, Vector3(u.x, 0, u.y), end, true)
			if pts.size() > 1 and pts[-1].distance_to(end) < 0.7:
				var ret = []
				for q in pts: ret.append(Vector2(q.x, q.z))
				nav_count += 1
				return ret
	return path(a, b)

var flicker = []
var shield
var gate
var turnstile
var trail
func lining(img, nor, c):
	var skin = pbr(img, nor, 0.26, c)
	return skin
func tubes(q, length_m, col):
	block(self, q, Vector3(0.33, 0.18, length_m + 0.1), STEEL)
	block(self, q - Vector3.UP * 0.101, Vector3(0.2, 0.035, length_m), col)
func guide(txt, q, sz = 0.004):
	var width = maxf(2.8, txt.length() * sz * 58.0)
	block(self, q, Vector3(width, 0.83, 0.18), "101d26")
	block(self, q + Vector3(-width * 0.5, 0.0, 0.1), Vector3(0.106, 0.82, 0.066), GOLD)
	sign3(txt, q + Vector3(0, 0, 0.11), 0, sz, "c9ffff")
var esmalte20
func carriage(z, side):
	if not esmalte20:
		esmalte20 = ShaderMaterial.new()
		esmalte20.shader = preload("res://Esmalte.gdshader")
		esmalte20.set_shader_parameter("placas", load("res://Piedra.png"))
		esmalte20.set_shader_parameter("rust", load("res://MetalPlates004_1K-JPG_Color.jpg"))
	var x = side * 3.28
	var red = "823c30"
	for s in [-1, 1]:
		var edge = x + s * 1.83
		for h in [0.22, 3.09]:
			block(self, Vector3(edge, h, z), Vector3(0.15, 0.39, 19), red if h < 1 else STEEL)
		for j in range(-4, 5):
			var q = Vector3(edge, 0, z + j * 2.0)
			if abs(j) == 3: continue
			if j in [-1, 2]:
				block(self, q + Vector3.UP * 1.59, Vector3(0.182, 3.18, 1.99), STEEL, true)
				for face in [-1, 1]: fachada(q + Vector3(face * 0.101, 1.54, 0), Vector2(1.988, 3.02), face * PI / 2, 1)
				continue
			block(self, q + Vector3.UP * 0.84, Vector3(0.16, 1.58, 1.98), red, true).material_override = esmalte20
			block(self, q + Vector3.UP * 2.7, Vector3(0.17, 0.45, 1.99), STEEL)
			block(self, q + Vector3(0, 2, 0.85), Vector3(0.18, 0.95, 0.23), "4f5964")
			block(self, q + Vector3(0, 1.28, 0), Vector3(0.19, 0.059, 2.0), "d7c7b1")
			for h in [1.61, 2.44]:
				block(self, q + Vector3.UP * h, Vector3(0.214, 0.074, 1.97), "101d26")
			block(self, q + Vector3(0, 2.0, -.95), Vector3(0.224, 0.89, 0.11), "101d26")
			if j % 2 == 0:
				block(self, q + Vector3(-s * 0.4, 0.51, 0), Vector3(0.73, 0.17, 1.7), "76473a")
				cone(self, q + Vector3(-s * 0.88, 1.5, 0.58), 0.045, 0.045, 3.0, STEEL)
		var q = Vector3(x, 0, z + s * 9.5)
		for k in [-1, 1]:
			fachada(q + Vector3(k * 1.23, 1.52, s * 0.26), Vector2(1.26, 2.96), PI if s < 0 else 0.0, 1)
			block(self, q + Vector3(k * 1.23, 1.58, 0), Vector3(1.27, 3.14, 0.32), red, true)
			block(self, q + Vector3(k * 1.23, 2.14, s * 0.18), Vector3(0.93, 0.93, 0.074), "111c25")
			cone(self, q + Vector3(k * 1.29, 0.81, s * 0.24), 0.163, 0.163, 0.13, "ffce65", 14).rotation.x = PI / 2
		block(self, q + Vector3(0, 2.94, 0), Vector3(3.72, 0.61, 0.4), STEEL)
		for j in 28: block(self, Vector3(x + s * 1.88, 0.28, z - 9 + j * 0.67), Vector3(0.054, 0.062, 0.11), STEEL)
	block(self, Vector3(x, 3.32, z), Vector3(3.94, 0.36, 19.6), "343e47")
	for t in [-6, 0, 6]:
		tubes(Vector3(x, 3.07, z + t), 2.5, "ffce65")
		light_at(Vector3(x, 2.47, z + t), "ffae61", 1.55, 4.5)
	guide("04   /   SIN SERVICIO", Vector3(x, 2.99, z + 9.78), 0.00275)
func tunnels():
	atmosphere.fog_density = 0.022
	atmosphere.fog_light_color = Color("164353")
	atmosphere.ambient_light_energy = 0.49
	atmosphere.ambient_light_color = Color("728697")
	sun.light_energy = 0.022
	var tile = lining(load("res://Tiles074_1K-JPG_Color.jpg"), load("res://Tiles074_1K-JPG_NormalGL.jpg"), Vector3(0.48, 0.63, 0.61))
	var stone = lining(load("res://Concrete034_1K-JPG_Color.jpg"), load("res://Concrete034_1K-JPG_NormalGL.jpg"), Vector3(0.55, 0.51, 0.48))
	var rust = lining(load("res://MetalPlates004_1K-JPG_Color.jpg"), load("res://MetalPlates004_1K-JPG_NormalGL.jpg"), Vector3(0.62, 0.46, 0.43))
	block(self, Vector3(0, 6.26, 69), Vector3(24, 0.62, 84), STEEL).material_override = stone
	block(self, Vector3(0, 3, 110), Vector3(24, 6, 0.62), STEEL).material_override = stone
	for side in [-1, 1]:
		extension22(side, tile, stone, rust)
		for x in [2.55, 4.01, 8.78]:
			block(self, Vector3(x * side, 0.034, 69), Vector3(0.12, 0.064, 83), STEEL)
			cone(self, Vector3(x * side, 5.61, 69), 0.118, 0.118, 83, STEEL).rotation.x = PI / 2
		for j in range(30, 109, 7):
			var p = Vector3(6.46 * side, 0, j)
			block(self, p + Vector3.UP * 3, Vector3(0.91, 6, 0.94), STEEL, true).material_override = stone
			beam(p + Vector3(0, 3.4, 0), p + Vector3(-side * 2.33, 5.89, 0), 0.44, "4f5964")
			for h in [0.32, 2.45, 2.82]: block(self, p + Vector3.UP * h, Vector3(1.01, 0.19, 1.0), "883429" if h > 1 else STEEL)
			if (j + side) % 3 == 0: continue
			var c = "ff5322" if j % 2 else "8fffee"
			tubes(p + Vector3(-side * 0.84, 4.84, 0), 2.13, c)
			light_at(p + Vector3(-side * 1.32, 3.39, 0), "ff492a" if j % 2 else "6eefff", 3.4, 8.3)
			flicker.append(get_child(-1))
		for j in range(29, 109, 2):
			block(self, Vector3(3.3 * side, 0.01, j), Vector3(2.52, 0.02, 0.35), "101d26")
			block(self, Vector3(7.37 * side, 0.044, j), Vector3(0.14, 0.03, 1.87), GOLD)
		for j in range(33, 105, 8):
			for k in 4:
				var a = Vector3(side * 9.6, 5.44, 0)
				beam(a + Vector3(0, -1.25 * absf(sin(k * PI / 4)), j + k * 2), a + Vector3(0, -1.25 * absf(sin((k + 1) * PI / 4)), j + 2 + k * 2), 0.046, "101d26")
	carriage(90, 1)
	carriage(55, -1)
	guide("ANDÉN 04    /    CUARENTENA", Vector3(-1.0, 4.71, 98))
	guide("01    ←    CONTROL OESTE", Vector3(-6.45, 3.67, 79))
	guide("02    →    GENERADOR", Vector3(6.45, 3.67, 40))
	guide("HOSPITAL DE CAMPAÑA", Vector3(8.95, 3.23, 65), 0.0036)
	for z in [48, 52, 56, 66]:
		var at = Vector3(9.73, 0.74, z)
		block(self, at, Vector3(3.08, 0.27, 1.31), "68757b", true)
		block(self, at + Vector3(0, 0.24, 0), Vector3(2.91, 0.21, 1.26), "a6a190")
		block(self, at + Vector3(0.91, 0.47, 0), Vector3(0.84, 0.25, 0.96), "bda88f")
		cone(self, at + Vector3(1.35, 0.54, 0.66), 0.039, 0.04, 2.54, STEEL)
		block(self, at + Vector3(1.28, 1.42, 0.66), Vector3(0.27, 0.44, 0.1), "973b22")
		for s in [-1, 1]:
			block(self, at + Vector3(s * 1.42, -.33, 0), Vector3(0.18, 0.71, 1.16), STEEL)
	for q in [Vector3(-9, 0, 94), Vector3(4, 0, 70), Vector3(-9, 0, 61), Vector3(2, 0, 51), Vector3(-7, 0, 36)]:
		kit(load("res://cargo_A_stacked.gltf"), q, 1.67, 0.0)
		wall(q + Vector3.UP * 0.8, Vector3(1.65, 1.6, 1.65))
	for z in [28.0, 72.0]:
		for k in [-1, 1]:
			block(self, Vector3(7.51 * k, 3, z), Vector3(9, 6, 0.56), STEEL, true).material_override = rust
			block(self, Vector3(3.02 * k, 2, z + 0.34), Vector3(0.13, 4, 0.16), "ff5322")
		block(self, Vector3(0, 5, z), Vector3(6, 2, 0.67), STEEL)
		var door = Node3D.new()
		add_child(door)
		door.position.z = z
		block(door, Vector3(0, 2, 0), Vector3(6.0, 4.0, 0.35), STEEL, true).material_override = rust
		for h in [0.53, 2.84]: block(door, Vector3(0, h, 0.22), Vector3(6.0, 0.07, 0.06), "ff5322")
		guide("SECTOR  02" if z > 50 else "CÁMARA CENTRAL", Vector3(0, 4.64, z + 0.4))
		if z > 50: turnstile = door
		else: gate = door
	for side in [-1, 1]:
		var pos = Vector3(side * 8.0, 0, -12.0)
		var col = AZ if side < 0 else OR
		block(self, pos + Vector3.UP * 0.04, Vector3(4.4, 0.07, 5.7), STEEL)
		for dx in [-2.0, 2.0]:
			block(self, pos + Vector3(dx, 0.11, 0), Vector3(0.073, 0.12, 5.72), col)
			block(self, pos + Vector3(dx, 2.0, -2.8), Vector3(0.12, 4.0, 0.15), col)
		sign3("ARCA" if side < 0 else "RUPTURA", pos + Vector3(0, 3.36, -2.71), 0, 0.009, col)
		sign3("CONSERVAR EL ESCUDO" if side < 0 else "ABRIR LAS CÁPSULAS", pos + Vector3(0, 2.78, -2.71), 0, 0.0033, col)
		light_at(pos + Vector3.UP * 3, col, 2.9, 6.0)
func slide_doors(mask, dt, time):
	if mask & 8 and open20 == 0.0: sello20.material_override = mat(AZ)
	open20 = move_toward(open20, 1.0 if mask & 8 else 0.0, dt * 0.66)
	porton20.position.y = 3.63 * smoothstep(0.0, 1.0, open20)
	turnstile.position.y = move_toward(turnstile.position.y, 4.4 if mask & 1 else 0.0, dt * 3.0)
	gate.position.y = move_toward(gate.position.y, 4.4 if mask & 2 else 0.0, dt * 3.0)
	for j in flicker.size():
		var u = time * 1.1 + j * 3.3
		flicker[j].light_energy = 3.12 + 0.25 * sin(u) + (0.0 if sin(u * 0.57) < 0.84 else -1.73 * absf(sin(6.0 * u)))
func districts():
	for signum in [-1, 1]:
		var paint = AZ if signum > 0 else OR
		var rock = "343447" if signum > 0 else "64585a"
		var x = signum * 94
		core(Vector3(x, 0, 0))
		for j in range(-138, 139, 23):
			var tower_h = 14.0 + (j + 140) % 19
			block(self, Vector3(signum * 151, tower_h * 0.5, j), Vector3(4, tower_h, 21), rock)
			for h in range(4, int(tower_h), 4): block(self, Vector3(signum * 148.9, h, j), Vector3(0.21, 0.26, 14), paint)
		for side in [-1, 1]:
			for j in range(5):
				var z = side * (15 + 27 * j)
				var px = signum * (68 + j % 2 * 13)
				gallery(px, z, 2.0, 16.0, 4.6)
				gallery(signum * 115, z, 15.0, 2.0, 3.9)
				gallery(signum * 135, z + side * 9, 2.0, 13.0, 3.0)
				gallery(signum * 99, z + side * 9, 9.0, 1.5, 1.22)
				crate(Vector3(signum * 87, 0, z))
				var block_x = signum * (17 + 24 * j)
				gallery(block_x, side * 77, 15.0, 1.5, 3.75)
				gallery(block_x + signum * 5, side * 93, 1.5, 15.0, 3.3)
				gallery(block_x, side * 116, 14.0, 1.5, 1.23)
				gallery(block_x - signum * 6, side * 134, 2.0, 14.0, 5.0)
				for d in [-1, 1]:
					column(Vector3(block_x + 5 * d, 0, side * 103), 6, rock, true)
				block(self, Vector3(block_x, 6.4, side * 103), Vector3(12, 0.8, 11), rock)
				block(self, Vector3(block_x, 5.9, side * 98), Vector3(12, 0.1, 0.12), paint)
			for z in [12, 39, 65]:
				for u in [62, 85, 122]:
					var q = Vector3(signum * u, 0, z * side)
					for d in [-1, 1]: column(q + Vector3(0, 0, d * 4), 6, rock, true)
					block(self, q + Vector3.UP * 6.5, Vector3(14, 0.9, 9), rock)
					block(self, q + Vector3.UP * 5.99, Vector3(14, 0.098, 0.17), paint)
			for u in [28, 54, 89, 126]:
				var q = Vector3(signum * u, 0, side * 61)
				for d in [-1, 1]: gallery(q.x, q.z + d * 5, 14, 0.7, 3.86)
				block(self, q + Vector3.UP * 4, Vector3(14, 0.53, 10), rock)
				tubes(q + Vector3.UP * 3.53, 6, paint)
			gallery(110 * signum, side * 6, 2, 8, 1.19)
			gallery(78 * signum, side * 5, 2, 6, 1.19)
		light_at(Vector3(x, 4, 0), paint, 3.8, 13)
		for j in 15:
			block(self, Vector3(signum * (58 + j * 5.9), 0.03, -2), Vector3(4.74, 0.028, 0.091), paint)
	shield = Node3D.new()
	add_child(shield)
	wall_field()
func wall_field():
	var veil = MeshInstance3D.new()
	veil.mesh = QuadMesh.new()
	veil.mesh.size = Vector2(300, 18)
	veil.position = Vector3(0, 9, 0)
	veil.rotation.y = PI / 2
	veil.material_override = ShaderMaterial.new()
	veil.material_override.shader = preload("res://Campo.gdshader")
	shield.add_child(veil)
func settlement(p, f, c):
	for s in [-1, 1]:
		var pos = p + Vector3(s * 21.4, 0, 4.0)
		guide("ENFERMERÍA" if s < 0 else "INTENDENCIA", pos + Vector3(0, 3.25, -1.9), 0.0034)
		for j in 2:
			var q = pos + Vector3(0, 0, -3.5 - j * 2.0)
			var fig = preload("res://Figura.gd").new()
			add_child(fig)
			fig.position = q
			fig.rotation.y = PI + (0.29 if j == 1 else -.34)
			fig.dress(rigs, j, f, c)
			fig.set_process(false)
			fig.weapon.hide()
			fig.left.hide()
			fig.anim.play("Idle_Talking" if j == 0 else ("Idle_No" if f == 0 else "Idle_Lantern"))
			if j == 0:
				sign3("INÉS" if s < 0 else "RUIZ", q + Vector3(0, 2.37, 0.12), 0, 0.0038)
			else: features.append([fig, 4])
		light_at(pos + Vector3.UP * 2.57, c, 2.4, 7.0)
var drop_shadow
var motes = []
func footprint(parent):
	if not drop_shadow:
		drop_shadow = PlaneMesh.new()
		drop_shadow.size = Vector2(1.47, 1.1)
		drop_shadow.material = ShaderMaterial.new()
		drop_shadow.material.shader = preload("res://Huella.gdshader")
	var spot = MeshInstance3D.new()
	spot.mesh = drop_shadow
	spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spot.visibility_range_end = 25.0
	parent.add_child(spot)
	spot.position.y = -1.025
func poster(pos, id, width, heading = 0.0):
	var quad = QuadMesh.new()
	quad.size = Vector2.ONE * width
	var mat09 = StandardMaterial3D.new()
	mat09.albedo_texture = load("res://Senales09.png")
	mat09.uv1_scale = Vector3(0.483, 0.483, 1)
	mat09.uv1_offset = Vector3(0.009 + 0.5 * float(id % 2), 0.009 + 0.5 * floorf(id / 2.0), 0)
	mat09.roughness = 0.75
	mat09.emission_enabled = true
	mat09.emission_texture = mat09.albedo_texture
	mat09.emission_energy_multiplier = 0.17 if stage == 2 else 0.035
	mat09.emission = Color.WHITE
	quad.material = mat09
	var m = MeshInstance3D.new()
	m.position = pos
	m.mesh = quad
	m.rotation.y = heading
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = 47.0
	add_child(m)
func particles09(pos, width, c):
	var mote = GPUParticles3D.new()
	var spark = QuadMesh.new()
	spark.size = Vector2.ONE * 0.023
	var skin = StandardMaterial3D.new()
	skin.albedo_color = Color(c)
	skin.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	skin.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	spark.material = skin
	var air = ParticleProcessMaterial.new()
	air.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	air.emission_box_extents = Vector3(width, 2.2, width)
	air.gravity = Vector3(0.012, -.031, 0.017)
	air.direction = Vector3(0.42, -.17, 0.13)
	air.initial_velocity_min = 0.08
	air.initial_velocity_max = 0.32
	air.scale_min = 0.28
	air.scale_max = 1.0
	var curve = CurveTexture.new()
	curve.curve = Curve.new()
	curve.curve.add_point(Vector2.ZERO)
	curve.curve.add_point(Vector2(0.38, 1.0))
	curve.curve.add_point(Vector2(1.0, 0.0))
	air.scale_curve = curve
	mote.amount = 84
	mote.lifetime = 7.0
	mote.preprocess = 2.0
	mote.draw_pass_1 = spark
	mote.process_material = air
	mote.visibility_aabb = AABB(Vector3(-width - 2, -4, -width - 2), Vector3(2 * width + 4, 9, 2 * width + 4))
	mote.visibility_range_end = 27
	mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mote)
	mote.position = pos
	motes.append(mote)
func details09():
	if stage == 1:
		for q in REFUGIOS:
			poster(q + Vector3(-2.46, 1.48, 3.86), 2 if q.z > 10 else 3, 1.29)
			poster(q + Vector3(3.14, 1.51, -3.112), 3, 0.91)

			var pt = q + Vector3(1.56, 2.33, 3.86)
			cone(self, pt, 0.088, 0.088, 0.25, "ffce65", 8)
			for sn in [-1.0, 1.0]: cone(self, pt + Vector3.UP * sn * 0.145, 0.156, 0.115, 0.061, STEEL, 8)
			light_at(pt + Vector3(0, 0.04, 0.27), "ffb964", 1.74, 3.55)
		for x in [-1, 1]:
			var at = tierra(Vector3(2.85 * x, 0, 70 if x > 0 else 64))
			block(self, at + Vector3.UP * 0.94, Vector3(0.119, 1.85, 0.119), "62584a")
			block(self, at + Vector3.UP * 1.74, Vector3(1.26, 1.26, 0.08), "5d4333")
			poster(at + Vector3(0, 1.74, 0.048), 2 if x > 0 else 3, 1.177)
	if stage == 2:
		for side in [-1.0, 1.0]:
			for j in range(30, 109, 14):
				poster(Vector3(side * 6.46, 1.85, j + 0.51), 0 if j % 3 else 1, 0.821)
				if not opening22(side, j + 1, 1.2): poster(Vector3(side * 11.64, 2.1, j + 1), 1 if j < 70 else 3, 1.93, -side * PI / 2)
			for i in 13:
				var p = Vector3(side * (8.1 + 0.51 * cos(i * 1.51)), 0, 34 + 5.8 * i)
				var sz = 0.73 + sin(i) * 0.19

				block(self, p + Vector3.UP * 0.21, Vector3(sz, 0.428, 0.42), ["62584a", "343e47", "883429"][i % 3])
				for s in [-1, 1]: block(self, p + Vector3(s * sz * 0.31, 0.216, 0), Vector3(0.046, 0.441, 0.433), "171f25")
				block(self, p + Vector3.UP * 0.464, Vector3(0.18, 0.075, 0.083), STEEL)
		poster(Vector3(2.086, 1.49, 99.815), 1, 0.81)
		poster(Vector3(-2.08, 1.49, 64.815), 3, 0.81)
		for side in [-1, 1]:
			for j in range(37, 108, 4):
				for d in [-1, 1]:
					block(self, Vector3(side * 1.05 + d * 0.117, 0.041, j), Vector3(0.091, 0.018, 0.398), "8fffee" if j % 3 else "ffce65").rotation.y = -d * 0.72

var local_lights = []
var ornaments = []
func cloth(at, side, angle):
	var key = "cloth" + str(side)
	if not groups.has(key):
		var mesh = PlaneMesh.new()
		mesh.orientation = PlaneMesh.FACE_Z
		mesh.size = Vector2(1.49, 4.6)
		mesh.subdivide_width = 12
		mesh.subdivide_depth = 12
		mesh.material = ShaderMaterial.new()
		mesh.material.shader = preload("res://Tela.gdshader")
		mesh.material.set_shader_parameter("tint", Color("147d87" if side == 0 else "ad3621"))
		groups[key] = [mesh, []]
	grow(key, null, Transform3D(Basis(Vector3.UP, angle), at))
func landmarks():
	if stage == 1:
		for q in REFUGIOS:
			for side in [-1, 1]:
				for j in 5:
					var t = tierra(q + Vector3(side * (4.9 + 0.34 * sin(j)), 0, 4.9 + j * 0.72))
					leaves(t + Vector3.UP * 0.26, 2, 0.97, 0.62, j * 2.31)

		for s in [-1, 1]:
			for i in 3:
				var at = Vector3(s * (5 + i * 6), 7.3, -82.76)
				cloth(at, 0, 0.0)
				block(self, at + Vector3.UP * 2.28, Vector3(2, 0.11, 0.16), GOLD)
		for j in 7:
			block(self, Vector3(0.27 * sin(j), 10 + j * 2.7, -96.23), Vector3(0.3, 3.1, 0.22), "ff5322").rotation.z = 0.18 * cos(j)
	if stage == 2:
		for side in [-1, 1]:
			for j in range(30, 109, 7):
				if (j + side) % 3 == 0: continue
				var key = "mist" + str(j % 2)
				if not groups.has(key):
					var quad = QuadMesh.new()
					quad.size = Vector2(4.85, 6.4)
					quad.material = ShaderMaterial.new()
					quad.material.shader = preload("res://Halo.gdshader")
					quad.material.set_shader_parameter("tint", Color("ff4b1a" if j % 2 else "55eafa"))
					groups[key] = [quad, []]
				grow(key, null, Transform3D(Basis(Vector3.UP, -side * 0.79), Vector3(side * 5.27, 2.9, j)))
				block(self, Vector3(side * 5.55, 4.78, j), Vector3(0.27, 0.056, 2.24), "ff5322" if j % 2 else "8fffee")

		for s in [-1, 1]:
			for z in range(35, 109, 14):
				if opening22(s, z, 2.1): continue
				var q = Vector3(s * 11.62, 1.89, z)
				block(self, q, Vector3(0.14, 3.77, 3.94), "101d26")
				for k in 2:
					var l = q + Vector3(-s * 0.1, 0.45, 1.75 * k - .875)
					block(self, l, Vector3(0.15, 1.25, 1.65), "274454")
					for i in range(-4, 5):
						block(self, l + Vector3(-s * 0.109, 0.136 * i, 0), Vector3(0.06, 0.065, 1.64), "4f5964")
	if stage == 4:
		for j in range(-24, 27, 12):
			for s in [-1, 1]: cloth(Vector3(side_id * 180 + s * 18.25, 4.11, j), side_id, -s * PI / 2.0)
	if stage == 5:
		for s in [-1, 1]:
			for z in range(-40, 41, 16):
				var pos = Vector3(s * 19.86, 5.11, z)
				cloth(pos, 0 if s > 0 else 1, -s * PI / 2.0)
				block(self, pos + Vector3.UP * 2.3, Vector3(0.2, 0.13, 2.1), GOLD)
			for z in [-42, -30, -19, -9, 9, 19, 30, 42]:
				var p = Vector3(s * 7, 6.18, z)
				block(self, p, Vector3(2.1, 0.41, 2.33), "756f71")
				block(self, p + Vector3.UP * 0.35, Vector3(1.8, 0.27, 1.97), "878276")
				for y in [0.67, 5.58]: cone(self, Vector3(p.x, y, z), 0.89, 0.86, 0.17, "675855", 10)
			for k in range(-120, 121, 32):
				for h in range(3, 13, 4):
					for i in 4:
						block(self, Vector3(148.79 * s, h + 1.0, k + 2.65 * i), Vector3(0.12, 1.13, 1.43), ("8fffee" if s > 0 else "ffce65") if (i + h + k) % 4 == 0 else "101d26")
func cache_site(q):
	set_meta("radio10", q)
	block(self, q + Vector3.UP * 0.24, Vector3(0.82, 0.48, 0.59), "62584a")
	block(self, q + Vector3.UP * 0.65, Vector3(0.57, 0.34, 0.3), "38414a")
	for s in [-1, 1]:
		block(self, q + Vector3(0.26 * s, 0.245, 0), Vector3(0.056, 0.51, 0.606), STEEL)
		cone(self, q + Vector3(0.19 * s, 0.64, 0.15), 0.052, 0.052, 0.06, GOLD, 9).rotation.x = PI / 2
	block(self, q + Vector3(0.17, 1.14, 0), Vector3(0.019, 0.89, 0.017), STEEL)
	block(self, q + Vector3(0, 0.72, 0.155), Vector3(0.214, 0.075, 0.01), "8fffee")
	sign3("RADIO  04", q + Vector3.UP * 1.71, 0, 0.0036)

var puente
var duel = false
var faces20 = { }
var ocaso08 = false
var center20
var corona20
var red20 = false
var porton20
var sello20
var signal20
var open20 = 0.0
func mosaico(n, tiles = 1):
	var id = 10 * n + tiles
	if ocaso08:
		if not faces20.has(id): faces20[id] = preload("res://Ocaso08.gd").material_suelto(n)
		return faces20[id]
	if not faces20.has(id):
		var m = ShaderMaterial.new()
		m.shader = preload("res://Estratos.gdshader")
		m.set_shader_parameter("fichas", load("res://Piedra.png"))
		m.set_shader_parameter("cell", Vector2(n % 2, n / 2))
		m.set_shader_parameter("repeat_u", float(tiles))
		m.set_shader_parameter("lift", [0.27, 0.27, 0.08, 0.15][n])
		m.set_shader_parameter("pigment", [Vector3(0.92, 1.04, 1.08), Vector3(1.12, 1.0, 0.97), Vector3(1.08, 0.96, 0.83), Vector3(0.94, 0.96, 1.0)][n])
		faces20[id] = m
	return faces20[id]
func fachada(q, size, angle, n, tiles = 1):
	var mesh = QuadMesh.new()
	mesh.material = mosaico(n, tiles)
	grow("frente" + str(n) + "_" + str(tiles), mesh, Transform3D(Basis(Vector3.UP, angle).scaled_local(Vector3(size.x, size.y, 1)), q))
func balaustre(pos, h, r, solid):
	var base_col = "e4d5b8"
	cone(self, pos + Vector3.UP * h * 0.5, r, r * 0.88, h, base_col, 14)
	if solid: wall(pos + Vector3.UP * h * 0.5, Vector3(r * 2, h, r * 2))
	for j in 8:
		var q = Vector3(cos(j * PI / 4), 0, sin(j * PI / 4))
		cone(self, pos + q * r * 0.92 + Vector3.UP * h * 0.5, r * 0.11, r * 0.1, h - .43, "d7c7b1", 5)
	for lev in [0.14, h - .14]:
		block(self, pos + Vector3.UP * lev, Vector3(r * 2.63, 0.27, r * 2.63), base_col)
		cone(self, pos + Vector3.UP * lev, r * 1.34, r * 1.34, 0.35, "b39064", 10)
	for lev in [0.4, h - .4]:
		cone(self, pos + Vector3.UP * lev, r * 1.23, r * 1.23, 0.13, "bda88f", 12)
func arco20(c, r, ang):
	var xaxis = Vector3.RIGHT.rotated(Vector3.UP, ang)
	for i in 13:
		var a = PI * (i + 0.5) / 13
		var block20 = block(self, c + xaxis * r * cos(a) + Vector3.UP * r * sin(a), Vector3(0.54, r * 0.264, 1.1), "bda88f" if i != 6 else "b39064")
		block20.rotation = Vector3(0, ang, a)
func baluarte():
	floor_map(Vector3.ZERO, 58, 40)
	atmosphere.fog_density = 0.009
	atmosphere.fog_light_color = Color("938397")
	atmosphere.ambient_light_color = Color("a5b4d2")
	atmosphere.ambient_light_energy = 0.67
	sun.light_energy = 1.23
	sun.light_color = Color("ffd993")
	sun.rotation_degrees = Vector3(-41, -116, 0)
	for s in [-1, 1]:
		var c = AZ if s == 1 else OR
		var x = 29 * s
		for j in range(-2, 3):
			var t = 10.8 if abs(j) == 1 else 15.2
			block(self, Vector3(x + s * 0.41, t * 0.5, j * 8), Vector3(1, t, 8), "635658")
			for u in (2 if t > 12 else 1):
				fachada(Vector3(x - s * 0.14, 3.5 + u * 7, j * 8), Vector2(8, 7), -s * PI / 2, 3)
			block(self, Vector3(x, t, j * 8), Vector3(2, 0.45, 8), "e4d5b8")
			block(self, Vector3(x - .54 * s, t - .32, j * 8), Vector3(0.29, 0.16, 8), c)
			if abs(j) == 1:
				cone(self, Vector3(x + s * 3, 10, j * 8), 4.0, 3.6, 15.0, "635658", 12)
				cone(self, Vector3(x + s * 3, 19.6, j * 8), 4.0, 0.095, 5.2, STEEL, 12)
		for z in [-18, -9, 0, 9, 18]:
			balaustre(Vector3(27 * s, 0, z), 7.4, 0.62, true)
			cloth(Vector3(26.8 * s, 4.2, z), 0 if s == 1 else 1, -s * PI / 2)
		for z in [-1, 1]:
			var q = Vector3(17 * s, 0, 6 * z)
			block(self, q + Vector3.UP * 2.22, Vector3(2.45, 4.44, 6.4), "615759", true)
			for d in [-1, 1]: fachada(q + Vector3(1.24 * d, 2.24, 0), Vector2(6.42, 4.4), d * PI / 2, 3)
			block(self, q + Vector3.UP * 4.62, Vector3(2.94, 0.42, 6.97), "d7c7b1")
			block(self, q + Vector3.UP * 4.35, Vector3(2.6, 0.11, 6.55), c)

			var ramp = block(self, Vector3(11.5 * s, 1.39, 15 * z), Vector3(9.55, 0.27, 5.9), "675855", true)
			ramp.rotation.z = -s * 0.337
			get_child(-1).rotation.z = ramp.rotation.z
			get_child(-1).set_meta("roof", true)
			for j in 17:
				block(self, Vector3((15.78 - j * 0.524) * s, 0.09 + j * 0.183, 15 * z), Vector3(0.089, 0.036, 5.89), "b39064")
			block(self, Vector3(5.52 * s, 3.0, 15 * z), Vector3(3.15, 0.27, 5.9), "615759", true)
			block(self, Vector3(5.52 * s, 3.53, 12 * z), Vector3(3.0, 0.87, 0.29), "756f71", true)
			block(self, Vector3(5.52 * s, 3.96, 12 * z), Vector3(3.0, 0.052, 0.31), c)
			for j in [4, 11]:
				var a = Vector3(j * s, 0, 8 * z)
				balaustre(a, 5.7, 0.61, true)
				block(self, a + Vector3.UP * 1.61, Vector3(1.41, 0.066, 1.41), c)
			arco20(Vector3(s * 7.5, 2.68, 8 * z), 3.22, 0)
			block(self, Vector3(s * 7.5, 6.11, 8 * z), Vector3(9, 0.66, 1.8), "e4d5b8")
			block(self, Vector3(s * 7.5, 6.5, 8 * z), Vector3(9.27, 0.16, 1.96), "b39064")
			block(self, Vector3(8 * s, 1.23, 4 * z), Vector3(1.44, 2.46, 3.17), "635658", true)
			block(self, Vector3(8 * s, 2.46, 4 * z), Vector3(1.6, 0.17, 3.34), "d7c7b1")
			block(self, Vector3(12 * s, 0.57, 2.7 * z), Vector3(2.1, 1.14, 1.6), "92694a", true).material_override = mosaico(2)
			for h in [0.21, 1.02]: block(self, Vector3(12 * s, h, 2.7 * z), Vector3(2.13, 0.054, 1.63), STEEL)
			light_at(Vector3(9 * s, 3.54, 7.87 * z), c, 3.0, 5.0)
			for j in 5:
				var a = Vector3((11.1 + j * 1.45) * s, 0.019, z * 1.2)
				block(self, a, Vector3(1.2, 0.022, 0.035), c)
			sign3("NORTE" if z < 0 else "SUR", Vector3(17 * s, 3.12, 9.25 * z), PI if z < 0 else 0.0, 0.0032, c)
		block(self, Vector3(s * 19.4, 1.24, 0), Vector3(2.1, 2.48, 3.2), "635658", true)
		block(self, Vector3(s * 19.4, 2.53, 0), Vector3(2.4, 0.19, 3.5), "e4d5b8")

		block(self, Vector3(0, 3.0, s * 15), Vector3(8, 0.27, 5.9), "615759", true)
		for j in [-1, 1]: balaustre(Vector3(2.8 * j, 0, s * 15), 2.88, 0.47, true)
		block(self, Vector3(0, 3.55, s * 12.2), Vector3(2.56, 0.95, 0.42), "635658", true)
		for j in range(-3, 4):
			var q = Vector3(j * 8.3, 0, s * 20.3)
			var h = 8.2 + float((j + 3) % 3) * 1.6
			block(self, q + Vector3.UP * h * 0.5, Vector3(8.3, h, 0.76), "635658")
			fachada(q + Vector3(0, h * 0.5, -s * 0.42), Vector2(8.28, h), 0 if s == -1 else PI, 3)
			block(self, q + Vector3.UP * h, Vector3(8.43, 0.41, 1.4), "d7c7b1")
			block(self, q + Vector3.UP * (h - .42), Vector3(8.42, 0.082, 0.93), c)
			if j % 2 == 0:
				for a in range(3):
					var h2 = 17 + 2.6 * a
					block(self, Vector3(j * 9 + a * 3.1, h2 * 0.5, s * (35.0 + a * 3)), Vector3(5.2, h2, 6.0), "343447")
					for k in range(3):
						block(self, Vector3(j * 9 + a * 3.1 + 1.3 * k, h2 - 3, s * (31.95 + a * 3)), Vector3(0.13, 5, 0.13), c)
		for z in [-1, 1]:
			beam(Vector3(27 * s, 10, z * 10), Vector3(0, 8, z * 9), 0.062, STEEL)
			beam(Vector3(27 * s, 8.9, z * 10), Vector3(0, 7.3, z * 8), 0.034, STEEL)
		for j in 4:
			var pt = Vector3(s * (2.3 + 0.32 * j), 0.2, 5.3 * s)
			block(self, pt, Vector3(0.44, 0.4, 0.51), "878276").rotation.z = j * 0.51
		block(self, Vector3(2 * s, 0.65, 4.7 * s), Vector3(3.5, 1.3, 0.94), "675855", true)
		block(self, Vector3(2 * s, 1.3, 4.7 * s), Vector3(3.76, 0.14, 1.08), "d7c7b1")
	for j in 40:
		var ang = TAU * j / 40.0
		block(self, Vector3(3.4 * sin(ang), 0.029, 3.4 * cos(ang)), Vector3(0.45, 0.024, 0.082), "ffce65").rotation.y = ang
	center20 = Node3D.new()
	add_child(center20)
	corona20 = StandardMaterial3D.new()
	corona20.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	corona20.albedo_color = Color(AZ)
	for j in 2:
		var gem = cone(center20, Vector3.UP * (1.5 + 0.63 * j), 0.024 if j == 0 else 0.44, 0.44 if j == 0 else 0.024, 0.63, AZ, 5)
		gem.material_override = corona20
		var ring = MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.inner_radius = 0.89
		ring.mesh.outer_radius = 0.95
		ring.mesh.rings = 25
		ring.mesh.ring_segments = 5
		ring.material_override = corona20
		ring.position = Vector3.UP * 1.81
		ring.rotation = Vector3(0.84 + j * 1.24, j * 1.98, 0)
		center20.add_child(ring)
	waves.append(center20)
	for i in 4:
		cone(self, Vector3.UP * (0.11 + 0.18 * i), 1.15 - i * 0.18, 1.13 - i * 0.18, 0.19, "615759" if i != 2 else AZ, 12)
	wall(Vector3.UP * 0.39, Vector3(1.56, 0.78, 1.56))
	light_at(Vector3.UP * 1.78, AZ, 3.6, 6.5)
	signal20 = local_lights.back()
func nucleo20(on):
	if red20 == on: return
	red20 = on
	corona20.albedo_color = Color("ff562c" if on else AZ)
	signal20.light_color = corona20.albedo_color

const CABINA = Vector3(1.78, 0.0, -2.84)
func estacion20():
	for side in [-1, 1]:
		for j in 10:
			var z = -20.4 + 13.2 * j
			if opening22(side, z, 6.61): continue
			fachada(Vector3(side * 11.693, 2.54, z), Vector2(13.18, 5.04), -side * PI / 2, 0, 3)
		for z in [34, 56, 82, 101]:
			if opening22(side, z, 2.3): continue
			var q = Vector3(side * 10.58, 0, z)
			for i in 4:
				var p = q + Vector3(0, 0, (i - 1.5) * 1.1)
				block(self, p + Vector3.UP * 0.5, Vector3(0.87, 0.17, 1.02), "526679")
				block(self, p + Vector3(side * 0.4, 0.91, 0), Vector3(0.11, 0.87, 1.06), "526679").rotation.z = -side * 0.145
				block(self, p + Vector3(0, 0.23, 0.22), Vector3(0.48, 0.43, 0.09), STEEL)
			block(self, q + Vector3(side * 0.84, 2.32, 0), Vector3(0.24, 0.72, 3.87), "101d26")
			sign3("VALLE GRIS", q + Vector3(side * 0.7, 2.32, 0), -side * PI / 2, 0.005, "ffce65")

		for j in 3:
			var a = 0.3 * (j + 1)
			var q = Vector3(side * (9.61 + 2.32 * sin(a)), 3.65 + 2.32 * cos(a), 41.5)
			block(self, q, Vector3(0.79, 0.21, 137), STEEL).rotation.z = -a * side
		for j in 8:
			var z = 33 + j * 10
			var from = Vector3(side * 2.4, 5.98, z)
			for i in 7:
				var to = Vector3(side * 2.4 + 0.17 * sin(z + i * 0.54), 5.98 - (0.8 + 0.61 * sin(j)) * sin((i + 1) * PI / 7), z + i + 1)
				beam(from, to, 0.046, "101d26")
				from = to

		block(self, Vector3(side * 7.6, 3, -5), Vector3(8.8, 6, 0.37), STEEL, true)
		fachada(Vector3(side * 7.6, 2.87, -4.803), Vector2(8.77, 5.74), 0, 0, 2)
		block(self, Vector3(side * 2.48, 2.88, -5), Vector3(1.63, 5.76, 0.48), "343e47", true)
		block(self, Vector3(side * 3.29, 2.03, -1.94), Vector3(0.24, 4.06, 6.1), STEEL, true)
		for j in [-1, 1]:
			fachada(Vector3(side * 3.29 + j * 0.135, 2.0, -1.94), Vector2(6.08, 4.0), j * PI / 2, 0, 2)
		block(self, Vector3(side * 2.34, 0.62, 1.11), Vector3(2.11, 1.24, 0.23), STEEL, true)
		block(self, Vector3(side * 2.34, 1.24, 1.11), Vector3(2.15, 0.088, 0.66), "75543b")
		for j in [-1, 0, 1]: block(self, Vector3(side * 2.34 + j, 2.06, 1.11), Vector3(0.083, 1.74, 0.13), STEEL)
		block(self, Vector3(side * 2.36, 3.16, 1.11), Vector3(2.09, 0.63, 0.21), STEEL)
		block(self, Vector3(side * 1.6, 1.66, -4.71), Vector3(0.067, 3.42, 0.105), "ff5322")
	block(self, Vector3(0, 4.85, -5), Vector3(3.34, 3.0, 0.44), STEEL, true)
	block(self, Vector3(0, 3.76, 1.13), Vector3(7, 1.14, 0.24), STEEL)
	block(self, Vector3(0, 4.26, -1.83), Vector3(7, 0.22, 6.31), STEEL)
	guide("04     /     JEFE DE ESTACIÓN", Vector3(0, 3.66, 1.32), 0.00396)
	tubes(Vector3(-.4, 4.0, -1.74), 2.4, "c9ffff")
	light_at(Vector3(0.1, 3.62, -1.83), "ffd18a", 3.0, 5.2)
	light_at(Vector3(-.29, 3.0, 4.76), "ff4c25", 3.1, 7.1)
	block(self, Vector3(2.4, 0.53, -3.62), Vector3(1.5, 1.06, 1.58), "526679", true)
	block(self, Vector3(2.39, 1.48, -3.93), Vector3(1.46, 0.96, 0.13), "101d26")
	block(self, Vector3(2.39, 1.48, -3.85), Vector3(1.32, 0.84, 0.052), "214d53")
	sign3("S-312", Vector3(2.39, 1.62, -3.817), 0, 0.0034, AZ)
	sign3("ACCESO   /   E", Vector3(2.39, 1.3, -3.817), 0, 0.00157, "ffce65")
	for i in 12:
		block(self, Vector3(2.06 + 0.184 * (i % 6), 1.1, -3.14 - .16 * (i / 6)), Vector3(0.11, 0.075, 0.11), AZ if i % 4 == 1 else "101d26")
	for i in 3:
		var r = Vector3(-2.63, 1.42, -4.11 + 1.37 * i)
		block(self, r, Vector3(1.0, 2.84, 1.32), STEEL, true)
		for j in 7:
			block(self, r + Vector3(0.5, j * 0.34 - 1.01, 0), Vector3(0.14, 0.28, 1.17), "101d26")
			block(self, r + Vector3(0.58, j * 0.34 - 1.01, 0.44), Vector3(0.025, 0.037, 0.18), "ff5322" if j == 2 else AZ)
	porton20 = Node3D.new()
	add_child(porton20)
	porton20.position.z = -5
	block(porton20, Vector3(0, 1.71, 0), Vector3(3.29, 3.42, 0.33), STEEL, true)
	var front = MeshInstance3D.new()
	front.mesh = QuadMesh.new()
	front.mesh.size = Vector2(3.28, 3.41)
	front.position = Vector3(0, 1.71, 0.175)
	front.material_override = mosaico(1)
	porton20.add_child(front)
	for s in [-1, 1]:
		block(porton20, Vector3(1.42 * s, 1.71, 0.186), Vector3(0.083, 3.42, 0.065), "ffce65")
	sello20 = block(porton20, Vector3(0, 1.88, 0.21), Vector3(1.05, 0.16, 0.079), "ff5322")

	for i in (55 if active_detail == 0 else 118):
		var m = 1 if i % 2 == 0 else -1
		var z = 29.0 + fmod(i * 4.17, 77.0)
		var x = m * (7.5 + 3.78 * abs(sin(19.3 * i)))
		block(self, Vector3(x, 0.052, z), Vector3(0.165 + 0.125 * cos(i), 0.06, 0.27 + 0.14 * sin(i)), "a6a190" if i % 4 else "d4bf92").rotation = Vector3(0.18 * sin(i), i * 3.15, 0.15 * cos(i))
	for i in 7:
		var p = Vector3(0, 3.53, 103 - i * 10.0)
		if i == 0 or i == 3 or i == 6:
			guide(["ANDÉN   04     |     VALLE GRIS", "↑    SALIDA     /     ENLACE", "CONTROL    /    VÍA  02"][i / 3], p, 0.004)
			for side in [-1, 1]: block(self, p + Vector3(2.31 * side, 1.21, 0), Vector3(0.072, 2.45, 0.071), STEEL)
	for j in 4:
		var p = Vector3(-9.4 + j * 1.37, 0, 96)
		block(self, p + Vector3.UP * 0.54, Vector3(0.54, 1.08, 1.69), "526679", true)
		block(self, p + Vector3(0, 1.112, 0.37), Vector3(0.32, 0.036, 0.32), "ff5322")
		for a in 3:
			var r = a * TAU / 3.0
			block(self, p + Vector3(0.51, 0.76 + 0.2 * cos(r), 0.2 * sin(r)), Vector3(0.61, 0.044, 0.063), STEEL).rotation.x = r
func caseta20(q):
	for s in [-1, 1]:
		for j in range(3):
			var base = q + Vector3(2.64 * s, 3.41 + j * 0.2, 3.547 - j * 0.003)
			block(self, base, Vector3(2.49 - j * 0.99, 0.19, 0.18), "654936").material_override = mosaico(2)
		block(self, q + Vector3(s * 3.86, 1.67, 3.84), Vector3(0.31, 3.34, 0.32), "503628")
		block(self, q + Vector3(1.49 * s, 1.68, 3.87), Vector3(0.25, 3.36, 0.32), "503628")
		for h in [0.81, 2.56]:
			block(self, q + Vector3(2.65 * s, h, 3.74), Vector3(1.65, 0.13, 0.31), "503628")
		block(self, q + Vector3(2.65 * s, 1.8, 3.77), Vector3(1.24, 0.072, 0.088), "242d36")
		for j in [0, 1]:
			var x = s * (2.64 + (-1 if j == 0 else 1) * 0.77)
			block(self, q + Vector3(x, 1.68, 3.71), Vector3(0.25, 1.62, 0.1), "5d4333")
		for j in range(3):
			block(self, q + Vector3(2.79 * s, 3.93, -3.68 + j * 3.52), Vector3(4.3, 0.23, 0.2), "503628").rotation.z = -.38 * s
		var post = q + Vector3(1.51 * s, 3.18, 5.2)
		block(self, post - Vector3.UP * 1.57, Vector3(0.18, 3.14, 0.19), "503628")
		beam(post - Vector3.UP * 0.72, post + Vector3(0, 0, -.75), 0.135, "503628")
	for j in range(9):
		block(self, q + Vector3(0, 0.065, 3.83 + 0.187 * j), Vector3(4.22, 0.083, 0.177), "75543b")
	block(self, q + Vector3(0, 3.38, 4.57), Vector3(4.62, 0.17, 2.32), "343e47").rotation.x = 0.18
	block(self, q + Vector3(0, 3.24, 5.39), Vector3(4.66, 0.19, 0.17), "503628")
	block(self, q + Vector3(0, 2.89, 5.23), Vector3(2.14, 0.42, 0.076), "242d36")
	sign3("PUESTO    01", q + Vector3(0, 2.9, 5.277), 0, 0.00238, "ffce65")
	light_at(q + Vector3(-1.32, 2.12, 4.42), "ff9b39", 2.3, 4.3)
	for i in 3:
		for j in range(3 - i):
			var p = q + Vector3(-4.45, 0.26 + 0.42 * i, -1.01 + 0.5 * j + i * 0.25)
			cone(self, p, 0.252, 0.249, 2.1, "503628", 9).rotation.z = PI / 2
			cone(self, p - Vector3.RIGHT * 1.06, 0.201, 0.201, 0.04, "927954", 10).rotation.z = PI / 2
	for j in 31:
		var s = -1 if j % 2 else 1
		var p = tierra(q + Vector3(s * (2.23 + 4.0 * abs(sin(j * 2.6))), 0, 4.51 + 3.32 * abs(cos(j * 1.74))))
		leaves(p + Vector3.UP * 0.32, 2, 1.55, 0.73, j * 0.79, -.27)
		if j % 2: leaves(p + Vector3.UP * 0.49, 2, 0.84, 1.38, j * 3.43)
func fachada_guerra():
	for direction02 in [-1, 1]: preload("res://Obra02.gd").new().high(self, direction02)
	for s in [-1, 1]:
		for z in [-1, 1]:
			for k in 3:
				var q = Vector3((10.0 + 10 * k) * s, 6.2, 52 * z)
				block(self, q, Vector3(10.0, 6.9, 1.3), "635658", true)
				fachada(q - Vector3(0, 0, 0.67 * z), Vector2(9.96, 6.9), 0 if z < 0 else PI, 3)
				block(self, q + Vector3.UP * 3.51, Vector3(10, 0.34, 1.65), "d7c7b1")
			arco20(Vector3(21 * s, 3.38, z * 4), 3.65, PI / 2)
			var ramp = block(self, Vector3(s * 13.0, 1.47, z * 33), Vector3(10.63, 0.27, 4.55), "635658", true)
			ramp.rotation.z = -s * 0.321
			get_child(-1).rotation.z = ramp.rotation.z
			get_child(-1).set_meta("roof", true)
			block(self, Vector3(s * 5.5, 3.13, z * 33), Vector3(5.1, 0.28, 4.55), "675855", true)
			block(self, Vector3(s * 4.6, 3.69, z * 30.76), Vector3(3.25, 0.94, 0.25), "635658", true)

const CACHE22 = [Vector3(-32, 0.66, 90), Vector3(32, 0.66, 52)]
func opening22(side, z, extent):
	return absf(absf(z - (90 if side < 0 else 52)) - 9.0) < extent + 2.35
func extension22(side, tile, stone, rust):
	var cold = side < 0
	var z = 90.0 if cold else 52.0
	var ink = "8fffee" if cold else "ffce65"
	var label = "01   /   TALLER" if cold else "02   /   FARMACIA"
	for segment in [[27.0, z - 11.35], [z - 6.65, z + 6.65], [z + 11.35, 110.8]]:
		var mid = (segment[0] + segment[1]) * 0.5
		var span = segment[1] - segment[0]
		block(self, Vector3(side * 12, 3, mid), Vector3(0.44, 6, span), STEEL, true).material_override = tile
		for h in [1.2, 1.56, 4.25]: block(self, Vector3(side * 11.69, h, mid), Vector3(0.11, 0.18, span), "6d2a21" if h < 2 else STEEL)
	var c = Vector3(side * 23.5, 0, z)
	var back = c + Vector3(side * 11.5, 0, 0)
	block(self, c - Vector3.UP * 0.15, Vector3(23.2, 0.3, 30), STEEL, true).material_override = stone
	block(self, c + Vector3.UP * 5.43, Vector3(23.2, 0.34, 30), STEEL).material_override = stone
	for span02 in [[-13.0, 4.0], [0.0, 14.0], [13.0, 4.0]]:
		block(self, back + Vector3(0, 2.65, span02[0]), Vector3(0.44, 5.3, span02[1]), STEEL, true).material_override = tile
	for k02 in [-1, 1]:
		block(self, back + Vector3(0, 4.76, k02 * 9.0), Vector3(0.49, 1.08, 4.0), STEEL, true).material_override = tile
		sign3("DÁRSENA   /   312" if cold else "ARCHIVO   /   312", back + Vector3(-.27 * side, 4.72, k02 * 9.0), -side * PI * 0.5, 0.0049, ink)
		get_child(-1).visibility_range_end = 28.0
	preload("res://Obra02.gd").new().room(self, side, z)
	block(self, c + Vector3(-side * 4, 2.65, 0), Vector3(15, 5.3, 9.5), STEEL, true).material_override = rust
	block(self, c + Vector3(side * 7, 0.285, 0), Vector3(9.05, 0.75, 29.86), STEEL, true).material_override = rust
	get_child(-1).set_meta("roof", true)

	var ramp = Vector3(side * 24.5, 0.33, z)
	var a = atan2(0.66, 3.0) * side
	wall(ramp - Vector3.UP * 0.08, Vector3(3.1, 0.16, 29.9))
	get_child(-1).rotation.z = a
	get_child(-1).set_meta("roof", true)
	for j in 8:
		var step = Vector3(side * (23.19 + j * 0.375), 0.0825 * (j + 1), z)
		block(self, step - Vector3.UP * 0.049, Vector3(0.38, 0.098, 29.8), "48575c").material_override = stone
		block(self, step + Vector3(-side * 0.18, 0, 0), Vector3(0.029, 0.02, 29.8), "b48348")
	for t in [-1, 1]:
		var door = Vector3(12 * side, 0, z + t * 9)
		block(self, door + Vector3.UP * 4.85, Vector3(0.6, 2.3, 4.74), STEEL, true).material_override = rust
		block(self, door + Vector3(-side * 0.44, 3.56, 0), Vector3(0.25, 0.1, 4.74), ink)
		sign3(label, door + Vector3(-side * 0.47, 4.07, 0), -side * PI / 2, 0.0056, ink)
		for edge in [-1, 1]: block(self, door + Vector3(0, 1.75, 2.34 * edge), Vector3(1.1, 3.5, 0.16), STEEL)
		var end = c + Vector3(0, 0, t * 15)
		block(self, end + Vector3.UP * 2.65, Vector3(23.2, 5.3, 0.36), STEEL, true).material_override = tile
		for h in [1.14, 1.48, 4.1]: block(self, end + Vector3(0, h, -.19 * t), Vector3(23.1, 0.16, 0.1), "264853" if cold else "7d3225")
		var crossing = c + Vector3(-side * 3, 0, t * 9)
		for j in 3:
			cone(self, crossing + Vector3(0, 4.91, j * 0.43), 0.14, 0.14, 22.6, STEEL).rotation.z = PI / 2
		for j in 4:
			var rail = crossing + Vector3(side * (j * 4.0 - 4.0), 4.57, 0)
			block(self, rail, Vector3(0.21, 0.24, 10.22), STEEL)
			block(self, rail - Vector3.UP * 0.18, Vector3(0.12, 0.09, 2.38), ink if j != 2 else "49545a")
		light_at(crossing + Vector3.UP * 3.1, ink, 3.9, 9.0)
		light_at(crossing + Vector3(side * 10, 3.9, 0), "ff583b" if t < 0 else ink, 4.0, 8.0)
		for j in 5:
			var piece = crossing + Vector3(side * (j * 1.22 - 5.2), 0, t * 4.65)
			if cold:
				block(self, piece + Vector3.UP * 1.14, Vector3(1.17, 2.28, 1.08), STEEL, true).material_override = rust
				for i in 5: block(self, piece + Vector3(0, 1.8 + i * 0.064, -t * 0.55), Vector3(0.72, 0.024, 0.04), "101d26")
				block(self, piece + Vector3(0.39, 1.04, -t * 0.56), Vector3(0.085, 0.19, 0.07), ink)
			else:
				block(self, piece + Vector3.UP * 0.69, Vector3(1.21, 1.38, 1.2), "9baaa4", true)
				for i in 3:
					block(self, piece + Vector3(0, 0.33 + i * 0.36, -t * 0.62), Vector3(1.03, 0.32, 0.08), "68757b")
					block(self, piece + Vector3(0, 0.36 + i * 0.36, -t * 0.68), Vector3(0.26, 0.048, 0.04), STEEL)
				for i in 2: cone(self, piece + Vector3(0.26 * i, 1.51, 0.14), 0.08, 0.07, 0.26, "a7d3c6")
		var pillar = c + Vector3(side * 6, 2.92, t * 6.75)
		block(self, pillar, Vector3(1.08, 4.74, 0.92), STEEL, true).material_override = stone
		for h in [-.4, -.14]: block(self, pillar + Vector3.UP * h, Vector3(1.11, 0.12, 0.95), ink)
		var hanging = crossing + Vector3(side * 5.0, 3.58, 0)
		block(self, hanging, Vector3(0.19, 0.82, 4.85), "101d26")
		sign3("ANDÉN   04", hanging + Vector3(side * 0.112, 0, 0), side * PI / 2, 0.005, ink)
		sign3("ARMERÍA" if cold else "ENFERMERÍA", hanging - Vector3(side * 0.112, 0, 0), -side * PI / 2, 0.005, ink)
		for s in [-1, 1]:
			block(self, hanging + Vector3(0, 0.92, s * 2.06), Vector3(0.054, 1.9, 0.075), STEEL)
			block(self, crossing + Vector3(-side * 2.8, 0.012, s * 1.85), Vector3(10.4, 0.022, 0.082), "765c37")
		for j in 4:
			var vent = crossing + Vector3((j * 2.47 - 6.4) * side, 2.0, -t * 4.21)
			block(self, vent, Vector3(2.12, 2.56, 0.15), STEEL).material_override = stone
			for k in 4: block(self, vent + Vector3(0.0, 0.21 * k + 0.18, 0.113 * t), Vector3(1.54, 0.09, 0.09), "233538")
			block(self, vent + Vector3(0, -.49, t * 0.12), Vector3(0.7, 0.055, 0.091), ink if j == 2 else "73382c")
			beam(vent + Vector3(-.21, -.82, t * 0.16), vent + Vector3(0.31, -.82, t * 0.16), 0.05, "101d26")
		for j in 3:
			var q = crossing + Vector3((j * 3.22 - 6.21) * side, 0.018, 1.4 * t)
			block(self, q, Vector3(0.23, 0.01, 0.33), "87827a").rotation.y = j * 1.3
			block(self, q + Vector3(0.24, 0.004, 0.15), Vector3(0.21, 0.014, 0.3), "636158").rotation.y = -.42

	var stock = CACHE22[0 if cold else 1]
	block(self, stock + Vector3.UP * 0.49, Vector3(1.1, 0.98, 2.06), STEEL, true).material_override = rust
	for h in [0.18, 0.83]: block(self, stock + Vector3.UP * h, Vector3(1.14, 0.052, 2.09), ink)
	block(self, stock + Vector3.UP * 1.15, Vector3(0.56, 0.34, 0.85), "795c32" if cold else "913731")
	sign3("MUNICIÓN" if cold else "BOTIQUÍN", stock + Vector3(-side * 0.51, 1.76, 0), -side * PI / 2, 0.0046, ink)
	light_at(stock + Vector3(-side, 2.51, 0), ink, 3.6, 8.7)
	for i in range(-5, 6):
		var point = back + Vector3(-side * 0.24, 3.0, 2.42 * i)
		block(self, point, Vector3(0.17, 2.24, 2.31), "142838")
		for h in range(4): block(self, point + Vector3(-side * 0.12, 0.4 * h - .62, 0), Vector3(0.1, 0.044, 2.35), STEEL)
