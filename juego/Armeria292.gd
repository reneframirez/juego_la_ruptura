extends Control
const WEAPON = preload("res://Arma.gd")
const FORGE = preload("res://Forja292.gd")
const NAMES = ["BRISA", "VÉRTICE", "TRUENO", "CHISPA", "HORIZONTE", "BASTIÓN", "LINCE", "GEMELOS", "YUNQUE", "SOMBRA", "VIGÍA"]
const PICKS = [["Abierta", "Refleja", "Lente"], ["Libre", "Freno", "Silencio"], ["Normal", "Firme", "Rápido"]]
const DESC = [["Visión amplia al apuntar.", "Acercamiento medio y punto luminoso.", "Más aumento. Menos visión periférica."], ["Sonido y retroceso originales.", "Menos retroceso. Se oye desde más lejos.", "Menos ruido y fogonazo. Baja el daño lejano."], ["Manejo equilibrado.", "Menor dispersión. Recarga más lenta.", "Recarga más rápida. Mayor dispersión."]]
const MISSIONS = ["Enlace", "Asalto", "Rescate"]
const TEXT = ["Antena de radio y placa de mando.", "Doble visor y mochila reforzada.", "Máscara clara y distintivo de rescate."]
var g
var c
var presets = []
var draft = []
var slots = []
var entries = []
var buttons = []
var help = []
var role_buttons = []
var title
var serial
var subtitle
var hero
var frame
var lens
var pivot
var model
var head
var runner
var counter
var home
var yaw = -1.22
var tilt = -.13
var current = 1
var dragging = false
var showing = false
var clock = -1.0
var last = 0.0
var mask
var gear_note
func validate(i, v):
	var value = clampi(int(v), 0, 26)
	return value - value % 9 + 6 + value % 3 if i == 9 else value
func valid_set(input):
	var list = []
	for j in 11: list.append(validate(j, input[j]) if input is Array and input.size() == 12 and input[j] is int else WEAPON.defaults(j))
	list.append(clampi(input[11], 0, 2) if input is Array and input.size() == 12 and input[11] is int else 0)
	return list
func setup(game):
	g = game
	c = g.central291
	presets = valid_set(g.quality.cfg.get_value("armas292", "piezas", []))
	for i in 4: slots.append(presets.duplicate() if i == 0 else valid_set([]))
	mask = c.button(c.base, "Armería    ›", 314, 24, 139, 43, open, false, 16)
	c.add_child(self)
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	build()
	hide()
func build():
	c.panel(self, 0, 0, 1280, 720, "07131b")
	c.panel(self, 0, 0, 1280, 5, "ffbd6a")
	c.condensed(self, "ARMERÍA", 42, 18, 310, 62, 43, "f7f2dd")
	c.text(self, "G U E R R A   T O T A L     /     0.7.1", 254, 30, 482, 38, 14, "f4c582", true)
	c.button(self, "Volver", 927, 25, 117, 46, cancel)
	c.button(self, "Guardar equipo    ›", 1056, 25, 181, 46, save, true)
	c.panel(self, 42, 86, 1196, 1, "34505c")
	c.text(self, "INVENTARIO     /     11", 43, 100, 213, 30, 14, "9dc1c9", true)
	for i in 11:
		var y = 141 + 49 * i
		var b = c.button(self, "", 42, y, 224, 44, select.bind(i))
		c.text(b, "%02d" % (i + 1), 13, 0, 31, 44, 13, "acbfc1", true)
		c.text(b, g.TYPE[i], 50, 0, 171, 44, 17, "f5f3e9", true)
		var line = c.panel(b, 0, 0, 3, 44, "ffbf70")
		entries.append([b, line])
	frame = c.panel(self, 283, 105, 954, 323, "102b39")
	var bg = ShaderMaterial.new()
	bg.shader = preload("res://Banco292.gdshader")
	frame.material = bg
	hero = c.picture(frame, "", 0, 0, 954, 323)
	hero.stretch_mode = TextureRect.STRETCH_SCALE
	serial = c.text(frame, "", 26, 14, 478, 23, 13, "9dcacf", true)
	title = c.condensed(frame, "", 23, 33, 508, 60, 44, "fff6df")
	subtitle = c.text(frame, "", 582, 14, 346, 29, 15, "d1e3de", true, 2)
	c.text(frame, "ARRASTRA PARA GIRAR", 26, 274, 281, 30, 13, "9dbec5", true)
	c.button(frame, "‹", 687, 266, 46, 41, rotate_by.bind(-.44), false, 23)
	c.button(frame, "›", 741, 266, 46, 41, rotate_by.bind(0.44), false, 23)
	runner = c.button(frame, "Recargar", 797, 266, 132, 41, animate_demo)
	counter = c.panel(frame, 0, 320, 0, 3, "ffbf70")
	for j in 3:
		var x = 285 + j * 322
		c.text(self, ["01     ÓPTICA", "02     BOCA", "03     AGARRE"][j], x, 440, 287, 30, 14, "89cfd3", true)
		var row = []
		for i in 3:
			var b = c.button(self, PICKS[j][i], x + 102 * i, 475, 97, 41, choose.bind(j, i), false, 14)
			row.append(b)
		buttons.append(row)
		var label = c.text(self, "", x, 520, 298, 58, 15, "c6d7dc")
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		help.append(label)
	c.panel(self, 285, 589, 952, 1, "29404c")
	c.text(self, "EQUIPO DEL PERSONAJE", 285, 600, 375, 31, 14, "9ed4cc", true)
	for i in 3:
		role_buttons.append(c.button(self, MISSIONS[i], 285 + i * 112, 637, 106, 42, choose_role.bind(i), false, 15))
	gear_note = c.text(self, "", 638, 623, 372, 62, 16, "dfede6")
	gear_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head = c.button(self, "Ver personaje   ›", 1055, 627, 182, 52, toggle_view)
func open():
	if g.mode != "menu": return
	draft = presets.duplicate()
	home = SubViewport.new()
	add_child(home)
	home.own_world_3d = true
	home.transparent_bg = true
	home.size = Vector2i(954, 323)
	home.render_target_update_mode = SubViewport.UPDATE_ONCE
	hero.texture = home.get_texture()
	lens = Camera3D.new()
	home.add_child(lens)
	lens.position = Vector3(0.0, 0.0, 3.8)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	pivot = Node3D.new()
	home.add_child(pivot)
	for i in 3:
		var light = DirectionalLight3D.new()
		home.add_child(light)
		light.light_color = Color(["ffe5bc", "89d1ff", "ffad5e"][i])
		light.light_energy = [1.31, 1.48, 1.47][i]
		light.rotation_degrees = Vector3([-41, 7, -31][i], [22, -62, 146][i], 0)
	var env = Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a0c4d5")
	env.ambient_light_energy = 0.68
	lens.environment = env
	showing = false
	move_to_front()
	show()
	select(current)
func cancel():
	hide()
	dragging = false
	if home:
		hero.texture = null
		home.queue_free()
		home = null; model = null; pivot = null; lens = null
func save():
	presets = valid_set(draft)
	slots[0] = presets.duplicate()
	g.quality.cfg.set_value("armas292", "piezas", presets)
	if not g.in_test: g.quality.write()
	c.u.status.text = "Equipo guardado    /    " + MISSIONS[presets[11]]
	cancel()
func toggle_view():
	showing = not showing
	reset_view()
	draw_model()
func choose_role(i):
	draft[11] = i
	if not showing: toggle_view()
	else: draw_model()
func select(i):
	current = posmod(i, 11)
	showing = false
	reset_view()
	draw_model()
func reset_view():
	yaw = PI - .36 if showing else 1.28
	tilt = -.04 if showing else 0.089
func rotate_by(delta):
	yaw += delta
	orient()
func orient():
	pivot.rotation = Vector3(tilt, yaw, 0)
	home.render_target_update_mode = SubViewport.UPDATE_ONCE
func style(b, on):
	b.add_theme_stylebox_override("normal", c.u.style(Color("225063" if on else "112735")))
	b.add_theme_color_override("font_color", Color("ffdb9d" if on else "d2e3e4"))
func choose(row, opt):
	if row == 1 and current == 9: return
	var div = [1, 3, 9][row]
	draft[current] += (opt - int(draft[current] / div) % 3) * div
	if showing: reset_weapon()
	draw_model()
func reset_weapon():
	showing = false
	reset_view()
func draw_model():
	if model: model.free()
	clock = -1.0; counter.size.x = 0.0
	var w = current
	var code = draft[w]
	for j in 11:
		style(entries[j][0], j == w)
		entries[j][1].visible = j == w
	for k in 3:
		var m = int(code / [1, 3, 9][k]) % 3
		for i in 3:
			var b = buttons[k][i]
			b.disabled = w == 9 and k == 1 and i != 2
			style(b, m == i)
		help[k].text = "Silenciador integrado de fábrica." if w == 9 and k == 1 else DESC[k][m]
		style(role_buttons[k], draft[11] == k)
	gear_note.text = TEXT[draft[11]] + "\nSolo cambia la apariencia."
	head.text = "Ver arma   ›" if showing else "Ver personaje   ›"
	runner.visible = not showing
	if showing:
		serial.text = "BRIGADA    /    " + c.ARMOR[c.palette].to_upper()
		title.text = MISSIONS[draft[11]].to_upper()
		subtitle.text = "VISTA DEL OPERADOR"
		lens.size = 2.3
		model = preload("res://Figura.gd").new()
		pivot.add_child(model)
		model.dress({ }, 3, 0, c.TONE[c.palette])
		c.uniform(model, c.palette)
		model.gear292(c.palette, draft[11])
		model.arm292(w, code)
		model.weapon_class = g.arsenal.BASE[w]
		model.position.y = -1.0
		model.pose("Fusil")
		model.anim.advance(0.1)
	else:
		serial.text = "MODELO    /    %02d     ·     %s" % [w + 1, g.TYPE[w].to_upper()]
		title.text = NAMES[w]
		var delay = g.RELOAD[w] * factor(code) if w != 2 else 0.31 * factor(code)
		subtitle.text = "%d cart.     /     %.2f s%s     /     %.1f×" % [g.CAP[w], delay, " por cart." if w == 2 else "", g.quality.fov / zoom(w, code)]
		model = WEAPON.new()
		pivot.add_child(model)
		model.mount(null, w, code, false, g.record23.PAINT[g.record23.finish] if g.record23.finish else "")
		lens.size = maxf(0.815 if w in [1, 3, 5, 9] else 0.735, (model.tip + FORGE.BACK[w]) * 0.47)
		model.position = Vector3(0, 0.019, (model.tip - FORGE.BACK[w]) * 0.5)
	orient()
func animate_demo():
	if showing: return
	clock = 0.0
	g.play("rack", -13)
func _process(dt):
	if not visible or not home: return
	if showing:
		last += dt
		if last > 0.064: last = 0.0; orient()
	elif clock >= 0.0:
		clock = minf(1.0, clock + dt / (maxf(0.84, g.RELOAD[current]) * factor(draft[current])))
		model.cycle_reload(clock, 0.0)
		counter.size.x = 954 * clock
		home.render_target_update_mode = SubViewport.UPDATE_ONCE
		if clock >= 1.0:
			counter.size.x = 0.0
			clock = -1.0
			g.play("bolt", -14.0)
func handle(ev):
	if not visible or not is_visible_in_tree(): return false
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		dragging = ev.pressed and frame.get_global_rect().has_point(ev.position) and ev.position.y < 365
	if ev is InputEventMouseMotion and dragging:
		tilt = clampf(tilt + ev.relative.y * 0.006, -.58, 0.58)
		rotate_by(ev.relative.x * 0.008)
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_ESCAPE: cancel()
			KEY_UP, KEY_LEFT: select(current - 1)
			KEY_DOWN, KEY_RIGHT: select(current + 1)
			KEY_R: animate_demo()
			KEY_ENTER: save()
		get_viewport().set_input_as_handled()
	return true
func kit(p):
	return slots[p.slot][p.weapon]
func quiet(p):
	return int(kit(p) / 3) % 3 == 2 or (g.phase == 7 and g.wild.active and g.wild.packs.size() > p.slot and g.wild.packs[p.slot][49] > 0)
func factor(code): return [1.0, 1.085, 0.85][int(code / 9)]
func zoom(w, code):
	return minf(g.quality.fov - 2.0, [62.0, 50.0, 26.0 if w in [4, 10] else 35.0][code % 3])
func climb(code): return [1.0, 0.74, 0.96][int(code / 3) % 3] * [1.0, 0.81, 1.13][int(code / 9)]
