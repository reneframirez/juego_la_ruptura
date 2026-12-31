extends RefCounted

const RULES = [
	["Planta el maletín en A o B y defiéndelo.", "30 s para explotar   /   Gana 3 rondas"],
	["Planta o desactiva la carga en A o B.", "100 s   /   Gana 3 rondas"],
	["Suma bajas con tu equipo. Reapareces en 4 s.", "20 bajas   /   3 min"],
	["Roba la bandera y vuelve a tu base.", "3 capturas   /   6 min"],
	["Individual. Cada baja te cambia el arma.", "11 armas   /   6 min"]]
const ACCENT = "7af1d7"
const WHITE = "fff6e6"
var m
var s
var c
var cards = []
var maps = []
var totals = []
var levels = []
var modal
var prompt
var numbers
var hint
var solo
var lan
var web
var invite
var summary
var join_panel
var create_panel
var setup_btn
var apply_btn
var form = []
var edit_mode = false
var library_btn
var modal_msg
var limit_text
var cap_more
var cap_less
var fog
var banner
func btn(p, txt, x, y, w, h, fn, fs = 16):
	var b = c.button(p, txt, x, y, w, h, fn, false, fs)
	for k in ["normal", "hover", "pressed", "disabled", "focus"]:
		var st = c.u.style(Color({ "normal": "152f40", "hover": "295266", "pressed": "31687a", "disabled": "132534", "focus": "00000000" }[k]))
		st.content_margin_left = 3; st.content_margin_right = 3
		st.set_corner_radius_all(5)
		if k == "focus":
			st.border_color = Color("ffcf87")
			st.set_border_width_all(1)
		b.add_theme_stylebox_override(k, st)
	b.add_theme_color_override("font_disabled_color", Color("8ca6b0"))
	return b
func mark(b, on):
	b.get_theme_stylebox("normal").bg_color = Color(ACCENT if on else "152f40")
	b.get_theme_stylebox("hover").bg_color = Color("aaf8e7" if on else "2c5464")
	b.add_theme_color_override("font_color", Color("07232b" if on else "dfeced"))
	b.add_theme_color_override("font_hover_color", Color("061d26" if on else "ffffff"))
func section(p, num, title, x, y):
	c.text(p, num, x, y, 32, 29, 14, ACCENT, true)
	c.text(p, title, x + 32, y - 2, 300, 32, 19, WHITE, true)
func setup(owner):
	m = owner; s = m.s; c = m.c
	var p = m.front
	c.panel(p, 0, 0, 1280, 720, "091724")
	c.panel(p, 0, 0, 1280, 81, "0d2230")
	c.panel(p, 44, 20, 5, 42, ACCENT)
	c.condensed(p, "COMPETITIVO", 63, 11, 400, 58, 38, WHITE)
	section(p, "01", "Modo de juego", 44, 98)
	section(p, "02", "Mapa", 484, 98)
	for k in s.MODES.size():
		var b = btn(p, "", 44, 136 + 61 * k, 416, 56, choose.bind(k))
		var st = c.panel(b, 0, 0, 4, 56, ACCENT)
		var top = c.text(b, s.MODES[k], 19, 1, 343, 30, 19, WHITE, true)
		var sub = c.text(b, RULES[k][0], 19, 28, 396, 25, 15, "c9e1e6")
		var badge = c.text(b, "✓", 364, 4, 43, 27, 20, ACCENT, true, 1)
		cards.append([b, st, top, sub, badge])
		m.choices.append(b)
	for k in 8:
		var w = 181
		var b = btn(p, "", 484 + k % 4 * 190, 138 + int(k / 4) * 150, w, 142, pick_map.bind(k))
		var pic = c.picture(b, "res://frentes/foto%d.jpg" % k, 3, 3, w - 6, 99)
		var label = c.text(b, s.g.maps25.NAMES[k], 10, 102, w - 18, 37, 14, WHITE, true)
		if k == 7:
			var tag = c.panel(b, 10, 9, 77, 25, "092735")
			c.text(tag, "NUEVO", 0, 0, 77, 25, 13, ACCENT, true, 1)
		var ok = c.panel(b, w - 41, 9, 31, 27, ACCENT)
		c.text(ok, "✓", 0, 0, 31, 27, 18, "08242b", true, 1)
		maps.append([b, pic, label, ok])
	c.panel(p, 44, 449, 1192, 1, "2a495a")
	section(p, "03", "Cantidad de bots", 44, 464)
	section(p, "04", "Dificultad de bots", 657, 464)
	for k in 10: totals.append(btn(p, str(k), 44 + 58 * k, 507, 51, 45, pick_bots.bind(k), 18))
	for k in 4: levels.append(btn(p, s.LEVEL[k], 657 + k * 146, 507, 138, 45, pick_level.bind(k + 1), 16))
	hint = c.text(p, "", 44, 558, 843, 34, 15, "b6d3e4")
	cap_less = btn(p, "−", 1077, 559, 44, 33, capacity.bind(-1), 18)
	cap_more = btn(p, "+", 1186, 559, 44, 33, capacity.bind(1), 18)
	limit_text = c.text(p, "", 1121, 559, 65, 33, 17, ACCENT, true, 1)
	c.text(p, "Plazas en sala", 904, 559, 158, 33, 16, WHITE, true, 2)
	c.panel(p, 0, 602, 1280, 118, "0e2534")
	summary = c.text(p, "", 44, 618, 530, 33, 18, WHITE, true)
	m.teaser = c.text(p, "", 44, 652, 553, 40, 16, ACCENT, true)
	solo = btn(p, "Jugar con bots", 600, 631, 188, 55, play_alone, 17)
	lan = btn(p, "Crear sala LAN", 800, 631, 204, 55, create.bind(false), 17)
	web = btn(p, "Crear por Internet", 1016, 631, 220, 55, create.bind(true), 17)
	mark(lan, true)
	apply_btn = btn(p, "Guardar y volver a la sala", 893, 631, 343, 55, apply, 17)
	mark(apply_btn, true)
	invite = btn(p, "Unirme por IP o código", 546, 20, 247, 43, show_dialog.bind(0), 16)
	library_btn = btn(p, "Más opciones", 317, 20, 210, 43, show_extra, 16)
	m.quit = btn(m.root, "‹   Volver", 1052, 20, 184, 43, m.cancel)
	modal = c.panel(m.root, 0, 0, 1280, 720, "020a13d7")
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	var base = c.panel(modal, 309, 108, 662, 508, "112a39")
	c.panel(base, 0, 0, 662, 4, ACCENT)
	prompt = c.condensed(base, "", 34, 22, 520, 52, 32, WHITE)
	btn(base, "×", 572, 26, 54, 43, back, 23)
	var j = c.panel(base, 34, 94, 594, 354, "112a39")
	join_panel = j
	c.text(j, "Código de Internet o IP del anfitrión", 0, 0, 590, 29, 17, WHITE, true)
	m.code = m.edit(j, 0, 36, 423, "LR-… o dirección IP", false)
	btn(j, "Pegar", 435, 36, 159, 49, m.paste)
	c.text(j, "Clave de la sala", 0, 101, 594, 27, 17, WHITE, true)
	m.pw = m.edit(j, 0, 135, 594, "Opcional en LAN", true)
	c.text(j, "Pídele el código o la IP a quien creó la partida.\nTodos deben tener la edición 0.8.", 0, 197, 588, 60, 16, "c2dbe6")
	mark(btn(j, "Unirme a la sala", 0, 288, 594, 54, m.join, 18), true)
	m.pw.text_submitted.connect(func(_x): m.join())
	var h = c.panel(base, 34, 93, 594, 354, "112a39")
	create_panel = h
	banner = c.text(h, "", 0, 0, 598, 60, 17, WHITE, true)
	numbers = c.text(h, "", 0, 70, 594, 30, 16, ACCENT, true)
	m.create_pw = m.edit(h, 0, 110, 594, "Clave", true)
	fog = c.text(h, "", 0, 171, 594, 106, 16, "c2dbe6")
	setup_btn = btn(h, "Crear sala", 0, 289, 594, 54, confirm_host, 18)
	mark(setup_btn, true)
	m.create_pw.text_submitted.connect(func(_x): confirm_host())
	modal_msg = c.text(base, "", 25, 450, 610, 45, 15, "ffc27a", true, 1)
	modal_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal.hide()
func show_extra():
	if s.active: return
	m.root.hide()
	s.g.liga.quick_menu = false
	s.g.war.open()
	s.g.war.select_mode(s.g.war.chosen)
var web_mode = false
func show_dialog(which):
	if s.active: return
	m.message("")
	modal_msg.text = ""
	join_panel.visible = which == 0
	create_panel.visible = which != 0
	web_mode = which == 2
	prompt.text = ["UNIRME A UNA SALA", "CREAR SALA LAN", "INTERNET   /   BETA"][which]
	modal.show(); modal.move_to_front()
	if which == 0:
		m.code.grab_focus()
		return
	banner.text = summary.text + "\n" + m.teaser.text
	numbers.text = "Clave obligatoria   ·   Mínimo 8 caracteres" if web_mode else "Clave opcional para tu red local"
	m.create_pw.placeholder_text = "Crea una clave" if web_mode else "Déjala vacía para jugar sin clave"
	fog.text = "Comparte el código LR y la clave por separado.\nEsta beta usa Noray y puede fallar. La conexión directa\ncomparte tu IP. Juega solo con gente de confianza." if web_mode else "La sala mostrará tu IP local. Tus amigos pueden entrar\ndesde Competitivo con «Unirme por IP o código».\nPodrás ajustar los equipos antes de empezar."
	setup_btn.text = "Crear sala por Internet" if web_mode else "Crear sala LAN"
	m.create_pw.grab_focus()
func back():
	modal.hide()
	m.create_pw.clear(); m.pw.clear()
	m.message("")
func create(online): show_dialog(2 if online else 1)
func confirm_host():
	if not modal.visible or not create_panel.visible or s.active: return
	if web_mode and m.create_pw.text.strip_edges().length() < 8:
		modal_msg.text = "Necesitas una clave de al menos 8 caracteres."
		return
	modal.hide()
	s.balance = 0; s.replace = true
	s.host(m.create_pw.text, web_mode)
func play_alone():
	if s.bots == 0 or s.active: return
	s.balance = 0; s.replace = true
	s.host("", false, true)
	if s.active and not s.waiting: s.start()
func capacity(delta):
	if edit_mode:
		form[4] = clampi(form[4] + delta, maxi(2, s.humans.size()), 10)
		form[2] = mini(form[2], form[4] - s.humans.size())
	else:
		s.cap = clampi(s.cap + delta, 2, 10)
		s.bots = mini(s.bots, s.cap - 1)
	refresh()
var first05 = true
func select_first():
	if first05:
		s.cap = clampi(maxi(4, s.bots + 1), 4, 10)
		first05 = false
	edit_mode = false
	modal.hide()
	refresh()
func reconfigure():
	if s.g.mode != "host" or s.waiting: return
	edit_mode = true
	form = [s.kind, s.map, s.bots, s.skill, s.cap]
	m.front.show(); m.room.hide(); m.msg.text = ""
	refresh()
func rollback():
	if edit_mode and form.size() == 5:
		form.clear()
	edit_mode = false
	m.draw()
func apply():
	if not edit_mode: return
	var selection = form.duplicate()
	edit_mode = false
	s.kind = selection[0]; s.map = selection[1]; s.bots = selection[2]; s.skill = selection[3]; s.cap = selection[4]
	s.change(-1)
func choose(k):
	if edit_mode: form[0] = k
	else: s.kind = k
	refresh()
func pick_map(k):
	if edit_mode: form[1] = k
	else: s.map = k
	refresh()
func pick_bots(k):
	if edit_mode:
		form[2] = k
		form[4] = maxi(form[4], mini(10, s.humans.size() + k))
	else:
		s.bots = k
		s.cap = maxi(s.cap, k + 1)
	refresh()
func pick_level(k):
	if edit_mode: form[3] = k
	else: s.skill = k
	refresh()
func refresh():
	var humans = s.humans.size() if edit_mode else 1
	var info = form if edit_mode else [s.kind, s.map, s.bots, s.skill, s.cap]
	if edit_mode:
		form[2] = mini(form[2], 10 - humans)
	var k = info[0]; var idx = info[1]; var bots = info[2]; var difficulty = info[3]
	limit_text.text = str(info[4])
	cap_less.disabled = info[4] <= maxi(2, humans)
	cap_more.disabled = info[4] >= 10
	for i in cards.size():
		var a = cards[i]
		var on = i == k
		a[0].get_theme_stylebox("normal").bg_color = Color("174741" if on else "112a39")
		a[1].visible = on; a[2].add_theme_color_override("font_color", Color(ACCENT if on else WHITE))
		a[4].visible = on
		if i >= levels.size(): continue
		mark(levels[i], i + 1 == difficulty and bots > 0)
		levels[i].disabled = bots == 0
	for i in 8:
		var a = maps[i]
		mark(a[0], i == idx)
		a[1].modulate = Color.WHITE if i == idx else Color(0.83, 0.86, 0.92)
		a[2].add_theme_color_override("font_color", Color("07202b" if i == idx else WHITE))
		a[3].visible = i == idx
	for i in 10:
		totals[i].disabled = i + humans > 10
		mark(totals[i], i == bots)
	summary.text = s.MODES[k] + "    /    " + s.g.maps25.NAMES[idx] + ("    ·    mapa grande" if k in [0, 1, 3] else "    ·    mapa corto")
	m.teaser.text = RULES[k][1] + "    ·    " + ("Sin bots" if bots == 0 else ("%d bot" % bots if bots == 1 else "%d bots" % bots) + "   ·   " + s.LEVEL[difficulty - 1])
	hint.text = "Solo personas. Crea una sala para invitar a tus amigos." if not bots else "Tú + %d %s. Si se llena la sala, un amigo puede ocupar el lugar de un bot." % [bots, "bot" if bots == 1 else "bots"]
	if edit_mode: hint.text = "Participantes humanos en la sala   %d. Los cambios se compartirán al guardar." % humans
	solo.disabled = bots == 0
	for item in [solo, lan, web, invite, library_btn, m.career_btn]: item.visible = not edit_mode
	apply_btn.visible = edit_mode
	m.quit.text = "Cancelar" if edit_mode else "‹   Volver"
	m.msg.text = ""
