extends RefCounted
const SITIOS = [Vector3(0, 0, -20), Vector3(0, 0, 20)]
var gates = []
var colors = []
var pillars = []
var layers = []
var trim = []
var scenery = []
var material
var ornamento04
var floor299
var far_mat
var grid = []
var gate_y = -1.0
var activated = -1
func build(a):
	var env = a.atmosphere
	env.fog_density = 0.0022
	env.fog_light_color = Color("bea2a5")
	env.fog_sky_affect = 0.02
	env.ambient_light_color = Color("bac1d5")
	env.ambient_light_energy = 0.68
	env.adjustment_contrast = 1.023
	a.sun.light_energy = 1.08
	a.sun.light_color = Color("ffddaf")
	a.sun.rotation_degrees = Vector3(-35, -141, 0)
	preload("res://Arenas296.gd").crear(a, self, 0)
	var start = a.get_child_count()
	miradores(a)
	preload("res://Arenas296.gd").fundir(a, start, far_mat)
	grid = JSON.parse_string(FileAccess.get_file_as_string("res://fisica21.json"))
	for row in grid:
		var q = Vector3(row[0], row[1], row[2])
		a.wall(q, Vector3(row[3], row[4], row[5]))
		var body = a.get_child(-1)
		body.rotation.z = row[6]
		if row[7] == 1: body.set_meta("roof", true)
		if row[7] == 2: body.collision_layer = 1
	for idx in 2:
		var at = SITIOS[idx]
		var c = "ffb349" if idx == 0 else "46eeff"
		var spin = Node3D.new()
		a.add_child(spin)
		spin.position = at + Vector3.UP * 2
		pillars.append(spin)
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(c)
		colors.append(mat)
		for j in 2:
			var gem = a.cone(spin, Vector3.UP * (-.45 + 0.9 * j), 0.01 if not j else 0.59, 0.59 if not j else 0.01, 0.9, c, 6)
			gem.material_override = mat
		for j in 3:
			var ring = MeshInstance3D.new()
			ring.mesh = TorusMesh.new()
			ring.mesh.inner_radius = 1.03 + 0.18 * j
			ring.mesh.outer_radius = 1.1 + 0.18 * j
			ring.mesh.rings = 26
			ring.mesh.ring_segments = 5
			ring.material_override = mat
			ring.rotation = Vector3(0.87 + j * 1.21, j * 1.88, 0)
			ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			spin.add_child(ring)
		for s in [-1, 1]:
			var text = "A    /    TEMPLO" if idx == 0 else "B    /    CENTRAL"
			var label = Label3D.new()
			label.text = text
			label.font_size = 74
			label.pixel_size = 0.018
			label.modulate = Color(c)
			label.position = at + Vector3(13.29 * s, 10.75 if idx == 0 else 8.39, 0)
			label.rotation.y = PI * 0.5 * s
			label.outline_size = 8
			a.add_child(label)
			a.sign3(("A    TEMPLO" if idx == 0 else "B    CENTRAL"), Vector3(s * 64.15, 2.68 if idx == 0 else 1.31, 0), PI * 0.5 * s, 0.01, c)
		a.light_at(at + Vector3.UP * 2.15, c, 3.0, 6.0)
	for side in [-1, 1]:
		a.sign3("MERCADO", Vector3(1.89 * side, 3.2, 0), side * PI * 0.5, 0.0063, "fff1b9")
		a.sign3("ARCA" if side < 0 else "RUPTURA", Vector3(75.49 * side, 6.94, 0), -side * PI * 0.5, 0.012, "55f3ff" if side < 0 else "ff9f65")
		var label = Label3D.new()
		label.text = "A  ←     TEMPLO         /         CENTRAL     →  B" if side < 0 else "B  ←     CENTRAL         /         TEMPLO     →  A"
		label.font_size = 56
		label.pixel_size = 0.0047
		label.position = Vector3(side * 77.44, 3.71, 0)
		label.rotation.y = side * PI * 0.5
		label.outline_size = 8
		label.visibility_range_end = 16.0
		a.add_child(label)
		for door in gates:
			if String(door.name) == ("Rastrillo1" if side < 0 else "Rastrillo3"):
				label.reparent(door, false)
				var id = label.duplicate()
				id.position.y = 1.34
				id.text = "A R C A     /     0 4" if side < 0 else "R U P T U R A     /     0 4"
				id.pixel_size = 0.0084
				id.modulate = Color("73ffff" if side < 0 else "ffc670")
				door.add_child(id)
	var falls = ShaderMaterial.new()
	falls.shader = preload("res://Cascada.gdshader")
	falls.set_shader_parameter("water", load("res://cobblestone_floor_03_Diffuse.jpg"))
	for x in [-1, 1]:
		for z in [-1, 1]:
			for i in 2:
				var sheet = MeshInstance3D.new()
				sheet.mesh = QuadMesh.new()
				sheet.mesh.size = Vector2(12.0 + i * 5.0, 92.0)
				sheet.material_override = falls
				sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				sheet.rotation.y = -x * PI * 0.5
				sheet.position = Vector3(89 * x, -46.3, z * (31.0 + i * 11.0))
				a.add_child(sheet)
				trim.append(sheet)
	for side in [-1, 1]:
		for z in [33, 43]:
			a.light_at(Vector3(side * 36, 1, z), "ffb669", 3.0, 9.0)
			for x in [28, 43]:
				var q = Vector3(x * side, -3.6, z)
				var fern = a.kit(load("res://fern_02.glb"), q, 0.94, side * 1.0)
				trim.append(fern)
				for node in fern.find_children("*", "MeshInstance3D", true, false):
					node.visibility_range_end = 24.0
					node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for node in a.get_children():
		if node is Label3D:
			node.visibility_range_end = 52.0
			node.visibility_range_end_margin = 4.0
func quality(v):
	for t in scenery:
		t.visibility_range_end = [55.0, 80.0, 125.0, 0.0, 0.0][v]
		t.visibility_range_end_margin = 6.0
	if floor299:
		floor299.set_shader_parameter("simple", v == 0)
	material.set_shader_parameter("detail", v >= 1)
	for t in trim: t.visible = v >= 1
	for t in layers: t.visibility_range_end = 127.0 if v == 0 else 295.0
func tick(stage, time, dt, armed):
	var h = 7.8 * (1.0 - smoothstep(0.0, 1.25, time)) if stage == 0 else 7.8
	if h != gate_y:
		for door in gates: door.position.y = h
		gate_y = h
	if armed != activated:
		activated = armed
		for i in 2:
			colors[i].albedo_color = Color("ff4327" if activated == i else ("ffb349" if i == 0 else "46eeff"))
	for i in 2:
		pillars[i].rotation.y += dt * (3.6 if armed == i else 1.1)
		pillars[i].position.y = 2.08 + 0.13 * sin(pillars[i].rotation.y * 1.8)


func miradores(a):
	var stone = a.mosaico(3)
	var cap = a.mosaico(0, 3)
	var timber = a.mosaico(2, 2)
	for s in [-1, 1]:
		var trim23 = "55f3ff" if s < 0 else "ff893b"
		for d in [-1, 1]:
			var p = Vector3(s * 52.0, 3.22, 22.4 * d)
			var slab = a.block(a, p - Vector3.UP * 0.16, Vector3(8.3, 0.32, 5.8), "5c4940", true)
			slab.material_override = timber
			a.get_child(-1).set_meta("roof", true)
			for j in 11:
				a.block(a, p + Vector3(0, 0.015, 0.5 * (j - 5)), Vector3(8.22, 0.025, 0.447), "775744" if j % 2 else "855e45")
			for sx in [-1, 1]:
				for z in [-1, 1]:
					a.block(a, p + Vector3(sx * 3.94, -1.6, z * 2.56), Vector3(0.32, 3.2, 0.32), "34404b", true)

			var front = p - Vector3.RIGHT * s * 3.96
			for z in [-2.59, 0.0, 2.59]:
				a.block(a, front + Vector3(0, 1.58, z), Vector3(0.37, 3.16, 0.39), "52616a", true).material_override = stone
				for y in [0.91, 2.46]:
					a.block(a, front + Vector3(0, y, z), Vector3(0.45, 0.116, 0.49), "29343c")
				a.block(a, front + Vector3(0.196 * s, 1.65, z), Vector3(0.027, 1.35, 0.067), trim23)
			for h in [0.43, 2.85]:
				a.block(a, front + Vector3.UP * h, Vector3(0.37, 0.86 if h < 1 else 0.63, 5.56), "5e6260", true).material_override = cap
				a.block(a, front + Vector3(-s * 0.21, h, 0), Vector3(0.05, 0.08, 5.56), trim23)
			a.block(a, p + Vector3(0, 0.48, -d * 2.79), Vector3(8.28, 0.96, 0.24), "49505a", true).material_override = cap
			for z in [-1, 1]:
				a.block(a, p + Vector3(2.52 * s, 0.47, z * 2.08), Vector3(2.6, 0.94, 0.22), "57473e", true).material_override = timber
			var ramp = Vector3(61.05 * s, 1.61, d * 22.4)
			var slope = -s * atan2(3.22, 9.8)
			var mid = ramp - Vector3.UP.rotated(Vector3.BACK, slope) * 0.135
			a.block(a, mid, Vector3(10.32, 0.27, 3.24), "604738", true).rotation.z = slope
			var collider = a.get_child(-1)
			collider.rotation.z = slope
			collider.set_meta("roof", true)
			for j in 18:
				var point = ramp + Vector3.RIGHT.rotated(Vector3.BACK, slope) * (j - 8.5) * 0.56
				a.block(a, point, Vector3(0.16, 0.04, 3.24), "94714f").rotation.z = slope
			a.sign3("MIRADOR", front + Vector3(-s * 0.22, 2.87, 0), -s * PI / 2, 0.0043, trim23)
			a.block(a, Vector3(s * 58.0, 0.55, d * 18.8), Vector3(2.65, 1.1, 1.2), "595954", true).material_override = stone
