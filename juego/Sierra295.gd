extends RefCounted
const H = preload("res://Altura295.gd")
var mats = []
var props = []
func build(a, s):
	if not s.ridge295: return
	ciudad(a, s)
	for i in 2:
		var c = H.MINAS[i]
		var center = Vector3(c.x, 0, c.y)
		var hill = load("res://atmosfera/mina%d.glb" % i).instantiate()
		hill.position = center
		a.add_child(hill)
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://atmosfera/Mina.gdshader")
		mat.set_shader_parameter("roca", load("res://Ground024_1K-JPG_Color.jpg"))
		mat.set_shader_parameter("patina", load("res://atmosfera/patina.png"))
		mat.set_shader_parameter("hielo", i == 1)
		mats.append(mat)
		for m in hill.get_children():
			if not m is MeshInstance3D: continue
			m.material_override = mat
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if m.name == "Roca":
				var body = StaticBody3D.new()
				body.collision_layer = 5
				body.set_meta("roof", true)
				var col = CollisionShape3D.new()
				col.shape = m.mesh.create_trimesh_shape()
				col.shape.backface_collision = true
				body.add_child(col)
				m.add_child(body)
			else: props.append(m)
		for d in [-1, 1]:
			a.sign3("C%d   /   " % (i + 1) + H.NOMBRES[i].to_upper(), center + Vector3(0, 4.75, d * 23.32), 0.0 if d == 1 else PI, 0.0055, "d3fbff" if i else "ffdd91")
			var label = a.get_child(-1)
			label.double_sided = false
			label.visibility_range_end = 64.0
			for z in range(-21, 22, 7): a.wall(center + Vector3(d * 4.12, 2.0, z), Vector3(0.4, 4.3, 0.42))
func time(n, amber):
	for mat in mats:
		mat.set_shader_parameter("night", n)
		mat.set_shader_parameter("ocaso", amber)
func quality(v):
	for m in tiendas:
		m.visibility_range_end = [10.0, 15.0, 22.0, 29.0, 34.0][v]
		m.material_override = barrio.simple if v < 2 else barrio.skin
	for m in adornos: m.material_override = barrio.simple if v < 2 else barrio.skin
	for m in props: m.visibility_range_end = [75.0, 92.0, 132.0, 165.0, 192.0][v]

var adornos = []
var tiendas = []
var barrio
func ciudad(a, s):
	barrio = a.district294
	var t = s.t
	var distr = load("res://atmosfera/abandono.glb").instantiate()
	a.add_child(distr)
	for m in distr.get_children():
		if not m is MeshInstance3D: continue
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.material_override = barrio.skin
		m.visibility_range_end = 88.0
		adornos.append(m)
	var locales = load("res://atmosfera/interiores.glb").instantiate()
	a.add_child(locales)
	var lotes = barrio.layouts()
	for local in locales.get_children():
		if not local is MeshInstance3D: continue
		var row = lotes[int(local.name.right(2))]
		local.position = Vector3(row[0], 0, row[1])
		local.rotation.y = row[2] * PI * 0.5
		local.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		local.material_override = barrio.skin
		tiendas.append(local)
	for v in [[4, -51.8, -2.12, -1.46], [5, -47.14, -1.92, 1.76]]:
		var q = Vector3(v[1], 0, v[2])
		var car = t.map.art.create(a, "auto_" + str(v[0]), q, v[3])
		car.visibility_range_end = 115.0
		a.wall(q + Vector3.UP * 0.85, Vector3(4.57, 1.7, 2.11))
	a.wall(Vector3(-40.54, 0.4, -4.64), Vector3(2.24, 0.84, 1.13))
	barrio.smoke(Vector3(-49.43, 1.23, -2.0), 4.18, 12.3, true)
	for z in [-30.94, -37.06]: a.wall(Vector3(11.22, 1.37, z), Vector3(6.09, 2.74, 0.15))
	a.wall(Vector3(14.24, 1.37, -34.0), Vector3(0.15, 2.74, 6.16))
	a.wall(Vector3(11.21, 3.04, -34.0), Vector3(6.3, 0.17, 6.27))
	for x in [10.0, 12.55]: a.wall(Vector3(x, 0.29, -36.0), Vector3(1.76, 0.58, 1.23))
	t.map.spot(5, Vector3(13.18, 0.03, -32.76), "Bolso del campamento")
	t.map.spot(10, Vector3(-52.83, 0.03, -.64), "Restos del choque")
	a.sign3("LOS DEL VALLE", Vector3(11.21, 0.79, -30.78), 0.0, 0.0028, "fbe3b4")
	a.get_child(-1).visibility_range_end = 25.0
