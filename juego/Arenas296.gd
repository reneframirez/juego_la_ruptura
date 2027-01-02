extends RefCounted
const DIR = "res://frente296/"
static func archivos(i):
	var keys = [DIR + "zona%d.scn" % i, DIR + "piso%d.png" % i, DIR + "grano%d.jpg" % i, DIR + "cal.jpg", DIR + "forja.jpg"]
	keys.append("res://frentes/zona%ds.png" % i if i else "res://Sol21.png")
	keys.append(DIR + "atlas.jpg")
	if i != 4: keys.append(DIR + "arte%d.glb" % i)
	keys.append_array(preload("res://era/Era04.gd").exteriores(i))
	if i == 5: keys.append_array(["res://huellas/pino.png", "res://pine_bark_Diffuse.jpg", "res://Fronda.png", "res://Luz.png", "res://pine_bark_nor_gl.jpg"])
	return keys
static var shaders02 = { }
static func variant02(template, index):
	var key = template.resource_path + "@" + str(index)
	if not shaders02.has(key):
		var code = template.code
		if not code.contains("uniform int zona;"): return template
		var shader = Shader.new()
		shader.code = code.replace("uniform int zona;", "const int zona=" + str(index) + ";")
		shaders02[key] = shader
	return shaders02[key]
static func crear(a, b, i):
	var m = ShaderMaterial.new()
	m.shader = preload("res://frente296/Ocaso.gdshader") if i == 0 else variant02(preload("res://frente296/Arena.gdshader"), i)
	var files = archivos(i)
	for j in 4: m.set_shader_parameter(["suelo", "trama", "cal", "metal"][j], load(files[j + 1]))
	m.set_shader_parameter("sombra", load(files[5]))
	b.material = m
	var ground = ShaderMaterial.new()
	b.floor299 = ground
	ground.shader = variant02(preload("res://frente296/Piso.gdshader"), i)
	for u in ["suelo", "trama"]: ground.set_shader_parameter(u, load(files[1 if u == "suelo" else 2]))
	b.far_mat = m.duplicate()
	b.far_mat.set_shader_parameter("extra", true)
	b.far_mat.set_shader_parameter("detail", false)
	var scene = load(files[0]).instantiate()
	a.add_child(scene)
	for piece in scene.get_children():
		if not piece is MeshInstance3D: continue
		var kind = piece.get_meta("tipo", 0)
		piece.material_override = ground if kind == 4 else (m if not kind else b.far_mat)
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if piece.name.begins_with("Rastrillo"): b.gates.append(piece)
		if kind == 5: b.trim.append(piece)
		if kind in [1, 2] and a.maps25 and (a.maps25.g.sala.active or a.maps25.g.phase in [8, 9]):

			if piece.get_aabb().size.length_squared() < 4100.0:
				b.scenery.append(piece)
		if kind == 6: b.layers.append(piece)
		if kind == 3:
			piece.visibility_range_end = 52.0
			b.trim.append(piece)
	hitos(a, b, i)
	preload("res://era/Era04.gd").montar(a, b, i)
	if i == 5: bosque(a)
static func bosque(a):
	var art = preload("res://Arte28.gd").new()
	var tree = art.create(a, "pino_0")
	var mesh = tree.mesh
	var cover = ShaderMaterial.new()
	cover.shader = preload("res://frente296/Pinar.gdshader")
	cover.set_shader_parameter("agujas", load("res://huellas/pino.png"))
	cover.set_shader_parameter("corteza", load("res://pine_bark_Diffuse.jpg"))
	mesh.surface_set_material(0, cover)
	tree.free()
	for t in a.maps25.map.trees:
		var p = Vector3(t[0], 0, t[1])
		var w = 1.14 * t[3] + 0.52
		var scale3 = Vector3(w, t[2] * 0.101, w)
		a.grow("abeto296/%d/%d" % [floori(p.x / 46), floori(p.z / 46)], mesh, Transform3D(Basis(Vector3.UP, p.z).scaled_local(scale3), p))
		a.old_oaks.append(p)

static func fundir(a, first, material):
	var build = SurfaceTool.new()
	build.begin(Mesh.PRIMITIVE_TRIANGLES)
	var made = false
	var nodes = a.get_children().slice(first)
	for obj in nodes:
		if not obj is MeshInstance3D or not obj.mesh is BoxMesh: continue
		var col = Color("806953")
		for key in a.materials:
			if a.materials[key] == obj.material_override:
				col = Color(key); break
		col = col.srgb_to_linear()
		col.a = 0.318 if col.r > col.b * 1.22 else 0.716
		var arrays = obj.mesh.surface_get_arrays(0)
		var points = arrays[Mesh.ARRAY_VERTEX]
		var normals = arrays[Mesh.ARRAY_NORMAL]
		for ix in arrays[Mesh.ARRAY_INDEX]:
			build.set_color(col)
			build.set_normal(obj.basis * normals[ix])
			build.add_vertex(obj.transform * points[ix])
		made = true
		obj.free()
	if made:
		build.index()
		var m = MeshInstance3D.new()
		m.mesh = build.commit()
		m.material_override = material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		a.add_child(m)

static func hitos(a, b, i):
	if i == 4:
		senales(a, JSON.parse_string(FileAccess.get_file_as_string(DIR + "placas.json"))[i])
		return
	var art = load(DIR + "arte%d.glb" % i).instantiate()
	a.add_child(art)
	for mesh in art.get_children():
		if not mesh is MeshInstance3D: continue
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.material_override = b.far_mat
	var rows = JSON.parse_string(FileAccess.get_file_as_string(DIR + "placas.json"))
	senales(a, rows[i])
static func senales(a, rows):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rows:
		var tile = Vector2(int(r[0]) % 4, int(r[0]) / 4)
		var pos = Vector3(r[1], r[2], r[3])
		var angle = deg_to_rad(r[6])
		var dir = Vector3(cos(angle), 0, -sin(angle)) * float(r[4])
		for corner in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN]:
			st.set_uv((tile + 0.015 * Vector2.ONE + 0.97 * corner) / Vector2(4.0, 8.0))
			st.set_color(Color(1.0, 1.0, 1.0, r[7] / 1.2))
			st.set_normal(Vector3(sin(angle), 0, cos(angle)))
			st.add_vertex(pos + dir * (corner.x - .5) + Vector3.UP * (0.5 - corner.y) * r[5])
	st.index()
	var m = MeshInstance3D.new()
	m.mesh = st.commit()
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://frente296/Cartel.gdshader")
	mat.set_shader_parameter("atlas", load(DIR + "atlas.jpg"))
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(m)
