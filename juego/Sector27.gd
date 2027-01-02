extends Node3D


var g
var cells = { }
var loaded = { }
var occluders = []
var stamp = 0.0
var grass
var dust
var previous = -1
var where = Vector2i(-99, -99)
func create(game):
	g = game
	var a = g.arena
	if (g.duel.enabled or g.phase in [8, 9]) and g.maps25.propio:
		var candidates = []
		for t in g.maps25.map.get("tapas", []):
			var tapa = OccluderInstance3D.new()
			tapa.occluder = BoxOccluder3D.new()
			tapa.occluder.size = Vector3(t[3], t[4], t[5])
			tapa.position = Vector3(t[0], t[1], t[2])
			add_child(tapa)
			occluders.append(tapa)
		for row in (g.maps25.map.grid if occluders.is_empty() else []):
			if row[7] != 0 or absf(row[6]) > 0.005 or row[4] < 2.8 or maxf(row[3], row[5]) < 5 or minf(row[3], row[5]) < 0.45: continue
			candidates.append(row)
		candidates.sort_custom(func(x, y): return x[4] * maxf(x[3], x[5]) > y[4] * maxf(y[3], y[5]))
		for j in mini(candidates.size(), 28):
			var row = candidates[j]
			var occ = OccluderInstance3D.new()
			occ.occluder = BoxOccluder3D.new()
			occ.occluder.size = Vector3(row[3], row[4], row[5]) * 0.78
			occ.position = Vector3(row[0], row[1], row[2])
			add_child(occ)
			occluders.append(occ)
	if g.phase == 1 or g.phase == 7 or ((g.duel.enabled or g.phase in [8, 9]) and g.maps25.current == 5):
		var rng = RandomNumberGenerator.new()
		rng.seed = 2712 + g.phase
		grass = make_blades()
		var radius = 144 if g.phase == 7 else (75 if g.phase == 1 else (108 if g.maps25.grande else 65))
		for i in (4500 if g.phase == 7 else (5200 if g.maps25.grande else 2300)):
			var q = Vector3(rng.randf_range(-radius, radius), 0, rng.randf_range(-radius, radius))
			if g.sala.active and absf(absf(q.x) - 28.0) < 6.0 and absf(q.z - 9.0) < 3.0: continue
			if g.phase == 1 and (absf(q.x) > 49 or absf(q.x) < 3.0): continue
			if g.phase == 5 and (absf(q.z) < 5 or absf(q.z - 34.0) < 5.5): continue
			var key = Vector2i(roundi(q.x), roundi(q.z))
			if not a.red.is_in_boundsv(key) or a.red.is_point_solid(key): continue
			if g.phase in [1, 7]: q = a.tierra(q)
			var cell = sector(q)
			if not cells.has(cell): cells[cell] = []
			var size = rng.randf_range(0.38, 1.2)
			cells[cell].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * size), q))
func sector(q): return Vector2i(floori(q.x / 16.0), floori(q.z / 16.0))
func make_blades():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in 9:
		var dir = Vector3.RIGHT.rotated(Vector3.UP, n * 2.4)
		var across = dir.cross(Vector3.UP) * 0.042
		var root = dir * 0.084
		var tip = dir * (0.19 + 0.046 * (n % 3)) + Vector3.UP * (0.23 + 0.077 * (n % 4))
		st.set_normal(Vector3.UP)
		st.set_color(Color("303f2d"))
		st.add_vertex(root + across)
		st.add_vertex(root - across)
		st.set_color(Color("bec375" if n % 2 else "92af65"))
		st.add_vertex(tip)
	var material = ShaderMaterial.new()
	material.shader = preload("res://Brote27.gdshader")
	st.set_material(material)
	return st.commit()
func show_cell(key):
	var mesh = MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = grass
	mesh.instance_count = cells[key].size()
	for i in mesh.instance_count: mesh.set_instance_transform(i, cells[key][i])
	var node = MultiMeshInstance3D.new()
	node.multimesh = mesh
	node.visibility_range_end = 52
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	loaded[key] = node
func _process(dt):
	stamp -= dt
	if stamp > 0 or not is_instance_valid(g.cam): return
	stamp = 0.28
	var q = g.cam.position
	var v = g.quality.active
	if where == sector(q) and v == previous: return
	previous = v
	where = sector(q)
	if not occluders.is_empty(): get_viewport().use_occlusion_culling = v >= 1 or g.maps25.grande
	var radius = [-1, 1, 2, 2, 3][v]
	for key in loaded.keys():
		var gap = maxi(abs(key.x - where.x), abs(key.y - where.y))
		loaded[key].visible = gap <= radius
		if radius < 0 or gap > radius + 1:
			loaded[key].queue_free()
			loaded.erase(key)
	for x in range(-radius, radius + 1):
		for z in range(-radius, radius + 1):
			var key = where + Vector2i(x, z)
			if cells.has(key) and not loaded.has(key): show_cell(key)
func _exit_tree():
	if not occluders.is_empty() and get_viewport(): get_viewport().use_occlusion_culling = false
