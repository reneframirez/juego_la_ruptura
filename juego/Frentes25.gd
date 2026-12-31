extends RefCounted
const Mapas08 = preload("res://Mapas08.gd")
const NAMES = ["Puente del Ocaso", "Puerto de Ceniza", "Estación Fantasma", "Acrópolis", "Distrito Neón", "Bosque Rojo", "Valparaíso", "Valle de los Titanes"]
const INFO = ["Murallas y bóvedas  ·  Pasarela inferior", "Contenedores  ·  Miradores portuarios", "Vagones abiertos  ·  Combate cercano", "Templos  ·  Mercado y catacumbas", "Pasarelas elevadas  ·  Garajes", "Cabañas  ·  Aserradero y río", "Ascensor  ·  Paseo y muelle", "Mesetas  ·  Casas cúpula y torneo"]
const BRIDGE = { "w": 90, "h": 45, "z": [-20, 20], "spawn": 84.5, "home": 68, "targets": ["Templo", "Central"], "lanes": ["Galería alta", "Mercado", "Bóvedas"] }
const MODES = ["Duelo táctico", "Captura la bandera", "Bandera · Tres vidas", "Última resistencia"]
const PAVEMENT = ["", "Concrete034_1K-JPG_Color.jpg", "Ground024_1K-JPG_Color.jpg", "cobblestone_floor_03_Diffuse.jpg", "MetalPlates006_1K-JPG_Color.jpg", "forest_ground_04_Diffuse.jpg", "valpo/adoquin.png"]
const WALL = ["", "Concrete034_1K-JPG_Color.jpg", "Concrete034_1K-JPG_Color.jpg", "castle_brick_01_Diffuse.jpg", "MetalPlates004_1K-JPG_Color.jpg", "Concrete034_1K-JPG_Color.jpg", "valpo/hormigon.png"]
var g
var current = 0
var grande = false  # version extendida del mapa: bandera, Golpe y fuga y Sabotaje. Duelo y Carrera de armas usan la corta
var propio = false  # todo menos el puente corto, que tiene ascensores y compuerta aparte
var pick = 0
var map = BRIDGE
var details = [BRIDGE]
var grandes = []
var button
var box
var cards = []
var title
var hover
var back
func setup(game):
	g = game
	for i in [1, 2, 3, 4, 5, 6, 8]: details.append(leer("zona%d" % i))
	for i in 8: grandes.append(leer(["grande0", "grande1", "grande2", "grande3", "grande4", "grande5", "zona7", "grande8"][i]))
func leer(f): return JSON.parse_string(FileAccess.get_file_as_string("res://frentes/%s.json" % f))
func choose(i):
	pick = clampi(i, 0, NAMES.size() - 1)
	if button:
		if g.war.menu: g.war.refresh()
		button.text = "   " + NAMES[pick] + "      ›"
		box.hide()
func nombre(): return NAMES[current] + (" grande" if grande else "")
func codigo(): return current + (10 if grande else 0)  # lo que viaja a los invitados
func ajustar():
	# Al empezar cada partida: el modo decide el tamaño del mapa
	if g.mode != "client": use(current + (10 if toca_grande() else 0))
func toca_grande():
	var d = g.duel
	return d.enabled and not d.story and not g.last24.active and not g.war.measured and (g.rival.on or d.flag.rules > 0 or g.war.rule == 0)
func suelo(p):
	# Altura del piso de los mapas con cerro
	if current != 6: return 0.0
	if not grande: return preload("res://Valpo06.gd").altura(p.z)
	if p.z >= -21.0: return 0.0
	if p.z > -28.0:
		for e in map.escaleras:
			if p.x > e[0] and p.x < e[1]: return map.cerro * (-21.0 - p.z) / 7.0
	return map.cerro
func use(i):
	grande = i >= 10
	current = clampi(i - 10 if grande else i, 0, NAMES.size() - 1)
	propio = grande or current > 0
	map = (grandes if grande else details)[current]
	var d = g.duel
	var alto = map.get("alto", [0, 0])
	d.SITES = [Vector3(0, alto[0], map.z[0]), Vector3(0, alto[1], map.z[1])]
	d.NAMES = ["A · " + map.targets[0], "B · " + map.targets[1]]
	d.flag.HOME = [Vector3(-map.home, 0, 0), Vector3(map.home, 0, 0)]
	d.flag.where = d.flag.HOME.duplicate()
func path():
	return "res://frentes/zona%d" % current
func assets():
	if current == 6: return preload("res://Valpo10.gd").archivos() if grande else preload("res://Valpo06.gd").archivos()
	if not propio: return Array(preload("res://Ocaso08.gd").archivos())
	if Mapas08.hay(current, grande): return Mapas08.archivos(current, grande)
	return preload("res://Arenas296.gd").archivos(current)
func surface(q):
	for i in range(map.surfaces.size() - 1, -1, -1):
		var a = map.surfaces[i]
		if absf(q.x - a[0]) * 2 < a[2] and absf(q.z - a[1]) * 2 < a[3]: return a[4]
	return "grass" if current == 5 else ("steel" if current == 2 else "stone")
func safe_point(q):
	var key = g.arena.cell(q)
	if key == Vector2i(roundi(q.x), roundi(q.z)) and g.arena.red.is_in_boundsv(key): return q
	return Vector3(key.x, 0.0, key.y)
func side_target(side, sign_z):

	var k = 0 if sign_z < 0 else 1
	return safe_point(Vector3(side * map.w * 0.33, 0.0, lerpf(map.z[k], sign_z * (map.h - 5.0), 0.58)))
func build(a, b):
	var i = current
	if i == 6:
		if grande: preload("res://Valpo10.gd").crear(a, b)
		else: preload("res://Valpo06.gd").crear(a, b)
	elif Mapas08.hay(i, grande):
		a.ocaso08 = true
		Mapas08.crear(a, b, i, grande)
		if i == 0: b.balcones(a)
	else:
		var env = a.atmosphere
		var night = i in [2, 4]
		env.fog_density = [0.0, 0.00255, 0.0064, 0.00271, 0.0056, 0.0048][i]
		env.fog_light_color = Color(["", "7294a9", "14323b", "90a5b1", "313659", "9aaea8"][i])
		env.fog_sky_affect = 0.04
		env.ambient_light_color = Color("bacbe1" if night else "d2dced")
		env.ambient_light_energy = 0.68 if night else 0.59
		env.adjustment_brightness = 0.994 if i != 2 else 1.1
		env.adjustment_saturation = (0.89 if i == 3 else 0.96)
		env.adjustment_contrast = 1.038
		a.sun.light_color = Color("a1dcff" if night else "ffdeae")
		a.sun.light_energy = 0.57 if night else 1.05
		a.sun.rotation_degrees = Vector3(-35, -141, 0)
		preload("res://Arenas296.gd").crear(a, b, i)
	b.grid = map.grid
	for row in b.grid:
		a.wall(Vector3(row[0], row[1], row[2]), Vector3(row[3], row[4], row[5]))
		var obj = a.get_child(-1)
		obj.rotation.z = row[6]
		if row.size() > 8: obj.rotation.x = row[8]
		if row[7] in [1.0, 3.0]: obj.set_meta("roof", true)
	for q in map.signs:
		if q[0] in ["C  /  09", "CENIZA   09", "ARC", "N I X", "S O L", "LUX", "O R O", "KAIROS", "CLÍNICA"]: continue
		a.sign3(q[0], Vector3(q[1], q[2], q[3]), q[4], q[5], q[6])
		var label = a.get_child(-1)
		label.visibility_range_end = q[7]
		label.visibility_range_end_margin = 3.0
		label.outline_size = 5
		label.double_sided = false
	for j in 2:
		var x = g.duel.SITES[j]
		var spin = Node3D.new()
		a.add_child(spin)
		spin.position = x + Vector3.UP * 2.0
		b.pillars.append(spin)
		var gem = StandardMaterial3D.new()
		gem.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gem.albedo_color = Color("ffb349" if j == 0 else "46eeff")
		b.colors.append(gem)
		if b.arena08: b.nucleos.append(Mapas08.O.nucleo(spin, gem.albedo_color))
		else:
			for k in 2:
				a.cone(spin, Vector3.UP * (-.34 + 0.68 * k), 0.014 if not k else 0.41, 0.41 if not k else 0.014, 0.68, "ffce65", 6).material_override = gem
				var tor = MeshInstance3D.new()
				tor.mesh = TorusMesh.new()
				tor.mesh.inner_radius = 0.72 + 0.13 * k
				tor.mesh.outer_radius = 0.76 + 0.13 * k
				tor.mesh.rings = 25
				tor.mesh.ring_segments = 5
				tor.material_override = gem
				spin.add_child(tor)
				tor.rotation = Vector3(0.79 + k * 1.3, 1.0 + k * 0.9, 0)
		a.light_at(x + Vector3.UP * 2.8, "ffb349" if not j else "46eeff", 2.0, 7.0)
	if i == 5:
		a.grove(true)
		for j in 1120:
			var x = a.rng.randf_range(-84.0, 84.0)
			var z = a.rng.randf_range(-74.0, 74.0)
			if absf(z - 34.0) < 6.0 or absf(z) < 3.0 or absf(z + 32) < 4.0: continue
			if (absf(absf(x) - 39.0) < 7.0 and absf(z + 10.0) < 6.0) or (absf(absf(x) - 52.0) < 7.0 and absf(z - 51.0) < 6.0): continue
			var h = a.rng.randf_range(0.24, 0.79)
			if g.sala.active and absf(absf(x) - 28.0) < 6.0 and absf(z - 9.0) < 3.0: continue
			for u in 2: a.leaves(Vector3(x, h * 0.45, z), 2 + j % 2, h * 1.41, h, j * 3.1 + u * 1.56)
	if i == 2: g.mix09.zone(2)
func menu(b):
	var u = g.ui
	button = u.button(b, "   " + NAMES[0] + "      ›", 24, 33, 383, open_menu)
	button.size.y = 42
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_color_override("font_color", Color("78e7dd"))
	button.tooltip_text = "Elegir uno de los ocho escenarios de batalla libre"
	u.buttons.append(button)
	box = u.panel(u.menu, Vector2.ZERO, Vector2(1280, 720), Color("06111a"))
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.hide()
	u.label(box, "F R E N T E S    D E    G U E R R A     /     B A T A L L A    L I B R E", 68, 22, 1020, 28, 14, Color("79e6df"), true)
	title = u.label(box, "Elige el escenario", 65, 48, 870, 54, 35, u.PAPER, true)
	back = u.button(box, "Volver", 1058, 40, 151, close_menu)
	back.focus_mode = Control.FOCUS_ALL
	for i in 8:
		var x = 48 + i % 4 * 300
		var ancho = 282
		var y = 119 + int(i / 4) * 242
		var panel = u.panel(box, Vector2(x, y), Vector2(ancho, 225), Color("102932"))
		var tex = TextureRect.new()
		tex.size = Vector2(ancho, 154)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		panel.add_child(tex)
		var border = u.panel(panel, Vector2(0, 152), Vector2(ancho, 3), u.AMBER)
		var index = u.label(panel, "%02d" % (i + 1), 15, 162, 43, 32, 18, u.AMBER, true)
		u.label(panel, NAMES[i], 49, 161, ancho - 52, 32, 17, u.PAPER, true)
		u.label(panel, INFO[i], 15, 191, ancho - 18, 27, 13, u.GRAY)
		var ctrl = Button.new()
		panel.add_child(ctrl)
		ctrl.flat = true
		ctrl.focus_mode = Control.FOCUS_ALL
		ctrl.size = panel.size
		ctrl.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		ctrl.pressed.connect(choose.bind(i))
		ctrl.mouse_entered.connect(highlight.bind(i))
		ctrl.focus_entered.connect(highlight.bind(i))
		ctrl.mouse_exited.connect(restore)
		for state in ["normal", "hover", "pressed", "focus"]: ctrl.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		cards.append([panel, tex, border, index, ctrl])
	for i in 8:
		var c = cards[i][4]
		c.focus_neighbor_left = c.get_path_to(cards[(i + 7) % 8][4])
		c.focus_neighbor_right = c.get_path_to(cards[(i + 1) % 8][4])
		c.focus_neighbor_top = c.get_path_to(cards[i - 4][4] if i >= 4 else back)
		c.focus_neighbor_bottom = c.get_path_to(cards[i + 4][4] if i < 4 else back)
		c.focus_next = c.focus_neighbor_right if i < 7 else c.get_path_to(back)
		c.focus_previous = c.focus_neighbor_left if i > 0 else c.get_path_to(back)
	back.focus_next = back.get_path_to(cards[0][4])
	back.focus_previous = back.get_path_to(cards[7][4])
	back.focus_neighbor_bottom = back.get_path_to(cards[2][4])
	back.focus_neighbor_top = back.get_path_to(cards[7][4])
	back.focus_neighbor_left = back.focus_neighbor_bottom
	back.focus_neighbor_right = back.focus_next
	hover = u.label(box, "", 68, 611, 1140, 38, 20, u.AMBER, true)
	u.label(box, "Selecciona un escenario y luego elige la modalidad. En campaña, el último duelo se juega en el Puente del Ocaso.", 68, 654, 1161, 32, 16, u.GRAY)
func close_menu():
	box.hide()
	button.grab_focus()
func restore():
	highlight(pick)
func highlight(j):
	for i in 8:
		var ink = Color("ffbd68") if i == j else (Color("7ee6dc") if i == pick else Color("617e8c"))
		cards[i][0].color = Color("28393d" if j == i else "0c202a")
		cards[i][1].modulate = Color.WHITE if j == i else Color(0.8, 0.83, 0.87)
		cards[i][2].color = ink
		cards[i][3].modulate = Color.WHITE if j == i else Color(0.6, 0.74, 0.8)
	var d = details[j]; var e = grandes[j]
	hover.text = "%s      /      Duelo y Carrera de armas  %d × %d m      ·      Maletín, Sabotaje y Bandera  %d × %d m" % [NAMES[j], d.w * 2, d.h * 2, e.w * 2, e.h * 2]
func open_menu():
	for i in 8:
		var file = "res://frentes/foto%d.jpg" % i
		if not cards[i][1].texture and ResourceLoader.exists(file): cards[i][1].texture = load(file)
	box.show()
	box.move_to_front()
	cards[pick][4].grab_focus()
	highlight(pick)
