extends Node3D


const DIR = "res://huellas/"
const CITY = "res://huellas/manzanas.json"
const ATLAS = preload("res://Horizonte293.gd")
const CLOSE = [34.0, 45.0, 64.0, 85.0, 107.0]
const FAR = [109.0, 138.0, 164.0, 184.0, 211.0]
const SMOKE = preload("res://huellas/Vapor.gdshader")
var atlas = { }
var distant = { }
var houses = []
var glows = []
var traffic = []
var stacks = []
var rings = []
var details = []
var sector = -1
var skin
var simple
var time = 0.0
var pulse = 0.0
var houses_added = 0
var flash
var scout
var aura
var level = -1
var source
var town = false
var plant
var home
var samples = 0
static func resources(n, modern):
	var paths = ["atmosfera/patina.png", "atmosfera/horizonte.png", "Concrete034_1K-JPG_Color.jpg", "pine_bark_Diffuse.jpg", "castle_brick_01_Diffuse.jpg", "huellas/movil.glb"]
	if n == 7:
		paths.append_array(["huellas/casas.glb", "huellas/lejos.glb", "huellas/valle.glb", "huellas/piso%d.png" % (7 if modern else 6)])
		if modern: paths.append("huellas/centro.glb")
	else: paths.append_array(["huellas/zona%d.glb" % n, "huellas/piso%d.png" % n])
	if n in [3, 5]: paths.append("atmosfera/" + ("agora" if n == 3 else "risco") + ".glb")
	for i in paths.size(): paths[i] = "res://" + paths[i]
	return paths
static func layouts(): return JSON.parse_string(FileAccess.get_file_as_string(CITY))
static func occupied(x, z):
	var u = absf(x)
	if u < 16.0 and ((z >= 15.0 and z <= 40.0) or (z >= 60.0 and z <= 96.0)): return true
	return absf(z) <= 16.0 and u > 24.0 and u < 74.0
func store_assets(fname):
	var object = load(DIR + fname + ".glb").instantiate()
	var out = { }
	for part in object.get_children():
		if part is MeshInstance3D: out[String(part.name)] = part.mesh
	object.free()
	return out
func mesh_node(mesh, material, where = Vector3.ZERO, angle = 0.0):
	var item = MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = material
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.position = where
	item.rotation.y = angle
	add_child(item)
	return item
func add_map(key):
	var n = load(DIR + key + ".glb").instantiate()
	add_child(n)
	for part in n.get_children():
		if not part is MeshInstance3D: continue
		part.material_override = skin
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if sector == 7 and key in ["valle", "centro"]: details.append(part)
func install(world, which, modern = false):
	world.add_child(self)
	home = world
	name = "Renacimiento"
	sector = which
	town = modern
	if sector != 7:
		if sector == 3: core()
		apply(world.active_detail)
		set_process(sector == 3)
		return
	skin = ShaderMaterial.new()
	skin.shader = preload("res://huellas/Fachada.gdshader")
	skin.set_shader_parameter("estuco", load("res://Concrete034_1K-JPG_Color.jpg"))
	skin.set_shader_parameter("madera", load("res://pine_bark_Diffuse.jpg"))
	skin.set_shader_parameter("ladrillo", load("res://castle_brick_01_Diffuse.jpg"))
	skin.set_shader_parameter("manchas", ATLAS.clouds())
	simple = ShaderMaterial.new()
	simple.shader = preload("res://atmosfera/Distancia.gdshader")
	simple.set_shader_parameter("atlas", load("res://atmosfera/patina.png"))
	skin.set_shader_parameter("patina", load("res://atmosfera/patina.png"))
	preload("res://Abandono07.gd").muro(skin)
	preload("res://Abandono07.gd").muro(simple)
	atlas = store_assets("casas")
	distant = store_assets("lejos")
	add_map("valle")
	if modern: add_map("centro")
	for pt in [Vector3(3, 8.3, 111), Vector3(-14, 8.3, 96), Vector3(121, 8.3, 85), Vector3(-112, 8.3, 83)]: smoke(pt, 4.5, 10.0)
	apply(world.active_detail)
func shop(pos, index, angle):
	var near = mesh_node(atlas["Casa%02d" % index], skin, pos, angle)
	var far = mesh_node(distant["Lejos%02d" % index], simple, pos, angle)
	far.custom_aabb = near.mesh.get_aabb()
	houses.append([near, far])
	reach(near, far)
func reach(near, far):
	near.material_override = simple if level < 2 else skin
	near.visibility_range_end = CLOSE[level]
	far.visibility_range_begin = CLOSE[level]
	far.visibility_range_end = FAR[level]
	near.visibility_range_end_margin = 0.0
	far.visibility_range_begin_margin = 0.0
	near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if level >= 3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func smoke(p, w, h, fire = false):
	var material = ShaderMaterial.new()
	material.shader = SMOKE
	material.set_shader_parameter("turbulencia", ATLAS.clouds())
	material.set_shader_parameter("tinta", Color("3d3330" if fire else "b9ced4"))
	material.set_shader_parameter("fuerza", 0.94 if fire else 0.54)
	material.set_shader_parameter("fase", float(stacks.size()) * 0.163)
	var mesh = QuadMesh.new()
	mesh.size = Vector2(w, h)
	var node = mesh_node(mesh, material, p + Vector3.UP * h * 0.49)
	node.extra_cull_margin = 3.0
	stacks.append(node)
func lamp(at, color, radius):
	var l = OmniLight3D.new()
	l.position = at
	l.light_color = Color(color)
	l.omni_range = radius
	l.light_energy = 1.12
	l.distance_fade_enabled = true
	l.distance_fade_begin = 24.0
	l.distance_fade_length = 6.0
	add_child(l)
	glows.append(l)
	return l
func core():
	var stage = StandardMaterial3D.new()
	stage.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stage.albedo_color = Color("a8f7ff")
	var center = Vector3.UP * 4.21
	for j in 3:
		var hoop = TorusMesh.new()
		hoop.inner_radius = 1.89 + j * 0.29
		hoop.outer_radius = hoop.inner_radius + 0.097
		hoop.rings = 36; hoop.ring_segments = 5
		rings.append(mesh_node(hoop, stage, center))
	var spark = SphereMesh.new()
	spark.radius = 1.6; spark.height = 3.2
	spark.radial_segments = 28; spark.rings = 13
	var m = ShaderMaterial.new()
	m.shader = preload("res://huellas/Centro.gdshader")
	m.set_shader_parameter("turbulencia", ATLAS.clouds())
	mesh_node(spark, m, center)
	var quad = QuadMesh.new()
	quad.size = Vector2(10.6, 10.6)
	var haze = ShaderMaterial.new()
	haze.shader = preload("res://huellas/Halo.gdshader")
	aura = mesh_node(quad, haze, center)
	flash = lamp(center, "44cbff", 10.0)
func apply(v):
	if v == level: return
	level = v
	for extra in finos295: extra.visible = v > 0
	for pair in houses: reach(pair[0], pair[1])
	for item in details:
		item.material_override = simple if v < 2 else skin
		item.visibility_range_end = [90, 114, 151, 172, 211][v]
	for f in stacks: f.visibility_range_end = [43.0, 66.0, 112.0, 157.0, 201.0][v]
	for i in glows.size(): glows[i].visible = v > 0
	if skin: skin.set_shader_parameter("corto", v == 0)
	if plant: plant.visible = v > 0
	if aura: aura.visible = v > 0
func _process(dt):
	time += dt
	pulse -= dt
	if sector == 3:
		for i in rings.size():
			rings[i].rotation = Vector3(0.44 + i * 0.89 + time * 0.43, time * (0.29 + 0.24 * i) + i, cos(time * 0.55 + i) * 1.27)
		flash.light_energy = 2.7 + sin(time * 3.0) * 0.46
	if pulse > 0.0: return
	pulse = 0.13
	var cam = get_viewport().get_camera_3d()
	if cam:
		for n in stacks:
			var v = cam.global_position - n.global_position
			n.rotation.y = atan2(v.x, v.z)
	if sector == 7:
		var w = home.get_parent().wild.world
		if w.sky:
			var night = w.sky.get_shader_parameter("night")
			if night == null: night = 0.0
			for material in [skin, simple]:
				material.set_shader_parameter("night", night)
				material.set_shader_parameter("mojado", w.biome.wet)
				material.set_shader_parameter("nieve", w.biome.ice)


var finos295 = []
