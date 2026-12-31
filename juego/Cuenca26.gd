extends RefCounted
var g
var data
var nodes = []
var sky
var old = -1.0
var rods = []
var a
var terrain
var biome = preload("res://Horizonte293.gd").new()
const ROOT = "res://valle/"
const AB = preload("res://Abandono07.gd")
var abandono = AB.new()
const GROUND = ["forest_ground_04_Diffuse.jpg", "forest_Diffuse.jpg", "Concrete034_1K-JPG_Color.jpg"]
const WALLS = ["pine_bark_Diffuse.jpg", "MetalPlates004_1K-JPG_Color.jpg", "Concrete034_1K-JPG_Color.jpg"]
const COLOR = ["53dfed", "e4ae5f", "9abbbb", "fb7a65", "ffbe6e", "ee9366", "8fe4a2", "ffbf55", "ffbf55", "ffbf55", "60ffe3", "ffc269", "90f6e3"]
func assets():
	var list = ["res://era/cielo5.jpg", "res://era/cielo6.jpg", "res://huellas/pino.png", ROOT + "cuenca.glb", ROOT + "sombra.png", "res://Fronda.png", "res://Luz.png", "res://pine_bark_nor_gl.jpg"]
	for f in GROUND + WALLS: list.append("res://" + f)
	list.append_array(AB.recursos())
	return list
static func lane(x):
	return absf(wrapf(x, -50.0, 50.0))
const H = preload("res://Altura295.gd")
static func elev(x, z, urban = false, ridge = false):
	var u = lane(x)
	var v = lane(z)
	var remote = smoothstep(158.0, 211.0, maxf(absf(x), absf(z)))
	var river = absf(z - 50.0 - sin(x * PI / 50.0) * 4.0)
	if river < 7.0: return -.72 * (1.0 - smoothstep(3.0, 7.0, river)) * smoothstep(3.0, 6.0, u)
	var plain = smoothstep(7.0, 16.0, river) * smoothstep(6.0, 25.0, minf(u, v)) * smoothstep(25.0, 37.0, maxf(u, v))
	if urban and maxf(absf(x), absf(z)) < 98.0:
		plain *= smoothstep(15.0, 22.0, minf(u, v))
	if ridge:
		var low = plain * (2.15 + 0.89 * sin(x * 0.096 + z * 0.054) + 0.58 * cos(z * 0.12))
		for c in H.MINAS:
			low *= smoothstep(28.0, 39.0, maxf(absf(x - c.x), absf(z - c.y)))
		return low + H.terreno(x, z, u, v, river)
	return plain * (2.78 + 1.45 * sin(x * 0.096 + z * 0.054) + 1.12 * cos(z * 0.12) + remote * (7.0 + 5.0 * sin(x * 0.046) * cos(z * 0.035)))
func foot(p):
	if p.y < -.12: return "water"
	if absf(p.z - 50.0) < 6.0 and lane(p.x) < 3.0: return "wood"
	return "stone" if minf(lane(p.x), lane(p.z)) < 3.5 else "grass"
static func suelo(s): return "res://atmosfera/suelo%d.scn" % (2 if s.ridge295 else (1 if s.town294 else 0))
var noche07 = 0.0
var ambar07 = 0.0
var tiles = []
var lit
var cheap
var pueblo
var bases = []
var relieve
var piso297: Array[RID] = []
func ground():
	piso297.clear()
	var ground_scene = load(suelo(g.wild)).instantiate()
	a.add_child(ground_scene)
	tiles = []
	terrain = ShaderMaterial.new()
	terrain.shader = preload("res://valle/Camino.gdshader")
	for i in 3: terrain.set_shader_parameter(["earth", "moss", "tarmac"][i], load("res://" + GROUND[i]))
	AB.suelo(terrain)
	terrain.set_shader_parameter("shade", load(ROOT + "sombra.png"))
	terrain.set_shader_parameter("contact", load("res://huellas/piso%d.png" % (7 if g.wild.town294 else 6)))
	terrain.set_shader_parameter("urban", g.wild.town294)
	terrain.set_shader_parameter("sierra", g.wild.ridge295)
	lit = terrain
	cheap = ShaderMaterial.new()
	cheap.shader = preload("res://atmosfera/SueloLigero.gdshader")
	for k in ["earth", "moss", "tarmac", "shade", "contact", "urban", "sierra"]: cheap.set_shader_parameter(k, lit.get_shader_parameter(k))
	if a.active_detail < 2: terrain = cheap
	for tile in ground_scene.get_children():
		if tile is StaticBody3D: piso297.append(tile.get_rid())
		if tile is MeshInstance3D:
			tile.material_override = terrain
			tiles.append(tile)
	var water = a.block(a, Vector3(0, -.259, 50), Vector3(1000, 0.035, 26), "224d51")
	water.material_override = ShaderMaterial.new()
	water.material_override.shader = preload("res://Agua.gdshader")
	biome.grow(a, terrain, water.material_override)
func build(world):
	a = world
	g = a.get_parent()
	nodes = []
	rods = []
	old = -1.0
	data = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "cuenca.json"))
	sky = ShaderMaterial.new()
	sky.shader = preload("res://valle/Cielo.gdshader")
	sky.set_shader_parameter("montes", load("res://era/cielo5.jpg"))
	sky.set_shader_parameter("ridge", load("res://era/cielo6.jpg"))
	sky.set_shader_parameter("ruinas", load("res://verde/ruinas.png"))
	a.atmosphere.adjustment_saturation = 0.94
	a.atmosphere.adjustment_contrast = 1.15
	a.atmosphere.adjustment_brightness = 1.06
	a.atmosphere.sky.radiance_size = Sky.RADIANCE_SIZE_64
	a.atmosphere.sky.sky_material = sky
	a.district294 = preload("res://Huella294.gd").new()
	a.district294.install(a, 7, g.wild.town294)
	ground()
	var scene = load(ROOT + "cuenca.glb").instantiate()
	var autos07 = data.grid.filter(func(r): return absf(r[3] - 2.32) < 0.01 and absf(r[5] - 4.8) < 0.1)
	var t07 = Time.get_ticks_msec()
	AB.limpiar(scene, autos07)
	if g.in_test: print("CARGA07 limpiar ", Time.get_ticks_msec() - t07, " ms")
	a.add_child(scene)
	var skin = ShaderMaterial.new()
	pueblo = skin
	bases.clear()
	skin.shader = preload("res://valle/Pueblo.gdshader")
	for i in 3: skin.set_shader_parameter(["oak", "iron", "plaster"][i], load("res://" + WALLS[i]))
	AB.muro(skin, 0.95)
	for m in scene.get_children():
		if m is MeshInstance3D:
			bases.append(m)
			m.material_override = skin
			m.visibility_range_end = 215.0 if m.name != "Camino" else 0.0
	for row in data.grid:
		if maxf(row[3], row[5]) > 310: continue
		a.wall(Vector3(row[0], row[1], row[2]), Vector3(row[3], row[4], row[5]))
		if row[7] == 1: a.get_child(-1).set_meta("roof", true)
	for q in data.signs:
		var anchor = Vector3(q[1], q[2], q[3])
		if q[0].begins_with("REFUGIO"): anchor = Vector3(0, 3.49, 118.17)
		a.sign3(q[0], anchor, q[4], q[5], q[6])
		var label = a.get_child(-1)
		label.visibility_range_end = q[7]
		label.double_sided = false
		label.outline_size = 5
	for q in data.glow: a.light_at(Vector3(q[0], 3.9, q[1]), q[3], 1.54, q[2])
	a.grove(true)
	for q in a.cards: q.material.set_shader_parameter("autumn", false)
	for t in data.trees:
		if g.wild.town294 and preload("res://Huella294.gd").occupied(t[0], t[1]): continue
		if g.wild.ridge295 and (H.en_roca(t[0], t[1], 2.0) or H.campamento(t[0], t[1])): continue
		a.oak(Vector3(t[0], elev(t[0], t[1], g.wild.town294, g.wild.ridge295), t[1]), t[2], t[3], true)
	for i in 9500:
		var x = a.rng.randf_range(-157.0, 157.0)
		var z = a.rng.randf_range(-157.0, 157.0)
		if minf(lane(x), lane(z)) < 4.0 or maxf(lane(x), lane(z)) < 17.0: continue
		if g.wild.town294 and preload("res://Huella294.gd").occupied(x, z): continue
		if g.wild.ridge295 and (H.en_roca(x, z) or H.campamento(x, z)): continue
		var y = elev(x, z, g.wild.town294, g.wild.ridge295)
		if y < -.15: continue
		var h = a.rng.randf_range(0.28, 0.91)
		if i % 7 == 0:
			a.instance("rock", a.pebble, "58604f", Vector3(x, y, z), Vector3(h, h * 0.46, h * 0.78), x)
		else:
			for j in 2: a.leaves(Vector3(x, y + h * 0.39, z), 2 + i % 2, h * 1.42, h, i * 3.11 + j * 1.57)
	for row in data.boxes: chest(row)
	for x in [91.0, 100.0, 109.0]: a.light_at(Vector3(x, 4.4, 6.0), "e3c19f", 1.46, 9.0)
	for q in [Vector3(0, 0, -100), Vector3(100, 0, -100)]:
		var light = a.cone(a, q + Vector3.UP * 18.0, 0.12, 0.045, 36.0, "55f3ff", 7)
		light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		light.hide()
		rods.append(light)
	a.batch()
	g.wild.t.map.build(a, g.wild.t)
	t07 = Time.get_ticks_msec()
	abandono.montar(a, g.wild.t, autos07)
	if g.in_test: print("CARGA07 montar ", Time.get_ticks_msec() - t07, " ms  autos ", abandono.chatarra.size(), "  zonas de hiedra ", abandono.cortinas.size())
	relieve = preload("res://Sierra295.gd").new()
	relieve.build(a, g.wild)
	detail295(a.active_detail)
	a.navegar()
func detail295(value):
	if not terrain or not pueblo: return
	var fast = value < 2
	var next = cheap if fast else lit
	if terrain != next:
		terrain = next
		biome.terrain = next
		terrain.set_shader_parameter("wet", biome.wet)
		terrain.set_shader_parameter("frost", biome.ice)
		for tile in tiles: tile.material_override = next
	for b in bases:
		b.material_override = a.district294.simple if fast else pueblo
		if b.name != "Camino": b.visibility_range_end = [123.0, 156.0, 192.0, 215.0, 242.0][value]
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if fast or b.name == "Camino" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	terrain.set_shader_parameter("rapido", fast)
	pueblo.set_shader_parameter("rapido", fast)
	for tile in tiles:
		if is_instance_valid(tile): tile.visibility_range_end = [234.0, 266.0, 324.0, 383.0, 421.0][value]
	if relieve: relieve.quality(value)
	if abandono.hojas: abandono.detalle(value)
func chest(row):
	var i = int(row[2])
	var n = Node3D.new()
	a.add_child(n)
	n.position = Vector3(row[0], 0, row[1])
	var color = COLOR[i]
	var h = 1.12 if i >= 7 else 0.59
	g.wild.t.map.art.create(n, "puesto294_" + str(i))
	var tag = Label3D.new()
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.position.y = h + (0.99 if i >= 10 else 0.52)
	tag.text = "◇   " + g.wild.TYPES[i].to_upper()
	tag.font_size = 35
	tag.modulate = Color(color)
	tag.outline_size = 9
	tag.pixel_size = 0.005
	tag.visibility_range_end = 22 if i >= 7 else 12
	n.add_child(tag)
	for part in n.get_children():
		if part is MeshInstance3D:
			part.visibility_range_end = 56.0
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodes.append(n)
func light(time):
	if absf(old - time) < 0.28: return
	old = time
	var t = fposmod(time, 600.0)
	var n = smoothstep(387.0, 449.0, t) * (1.0 - smoothstep(554.0, 600.0, t))
	var amber = 1.0 - smoothstep(0.0, 62.0, minf(absf(t - 395.0), minf(t, 600.0 - t)))
	noche07 = n; ambar07 = amber
	var noon = clampf(t / 420.0, 0.0, 1.0)
	var theta = lerpf(-1.15, 1.15, noon)
	sky.set_shader_parameter("star", Vector3(sin(theta), 0.145 + 0.66 * sin(noon * PI), -cos(theta)))
	biome.pond.set_shader_parameter("night", n)
	biome.pond.set_shader_parameter("amber", amber)
	sky.set_shader_parameter("night", n)
	lit.set_shader_parameter("night", n)
	cheap.set_shader_parameter("night", n)
	cheap.set_shader_parameter("amber", amber)
	sky.set_shader_parameter("amber", amber)
	a.atmosphere.fog_density = lerpf(0.0072, 0.013, n) + amber * 0.0012
	a.atmosphere.fog_light_energy = 0.86
	a.atmosphere.fog_sun_scatter = 0.22 * (1.0 - n)
	a.atmosphere.fog_light_color = Color("b9c0b0").lerp(Color("f59a55"), amber * 0.7).lerp(Color("132039"), n)
	a.atmosphere.ambient_light_color = Color("d3dcc8").lerp(Color("79a0d9"), n)
	a.atmosphere.ambient_light_energy = 0.55 - .21 * n
	a.sun.light_energy = 1.02 - .8 * n
	if relieve: relieve.time(n, amber)
	a.sun.light_color = Color("ffe9b4").lerp(Color("ff9a54"), amber).lerp(Color("7592dd"), n)
	a.sun.rotation_degrees = Vector3(-19.0 - 40.0 * sin(noon * PI), -180.0 - theta * 42.0, 0.0)
