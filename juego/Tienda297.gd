extends RefCounted
const WHITE = "eff7f4"
const TEAL = "74eedb"
const GOLD = "ffce82"
const MUTED = "adc1c7"
const HEAVY = preload("res://OpenSans-CondBold.ttf")
var link
var r:
	get: return link.get_ref()
var g
var u
var shop
var balance
var summary
var countdown
var ally
var right
var rows = []
var vest
var kit
var gift
var stat
var history
var hist_title
var hist_info = []
var hist_maps = []
var end
var final_rows = []
var final_title
var final_hint
var last_state = ""
func block(b, x, y, w, h, c):
	var box = u.panel(b, Vector2(x, y), Vector2(w, h), Color(c))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box
func text(b, v, x, y, w, h, s, c, bold = false, a = 0):
	var t = u.label(b, v, x, y, w, h, s, Color(c), bold, a)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return t
func title(b, v, x, y, w, h, s, c):
	var t = text(b, v, x, y, w, h, s, c, true)
	t.add_theme_font_override("font", HEAVY)
	return t
func setup(owner):
	link = weakref(owner); g = r.g; u = g.ui
	shop = block(u.hud, 138, 135, 1004, 392, "061721f6")
	block(shop, 0, 0, 1004, 3, TEAL)
	title(shop, "EQUIPAMIENTO", 27, 9, 302, 52, 34, WHITE)
	countdown = text(shop, "", 330, 17, 251, 38, 16, TEAL, true, 2)
	block(shop, 597, 19, 1, 352, "30505c")
	for j in 10:
		var x = 25 + 282 * (j / 5)
		var y = 71 + (j % 5) * 53
		var box = block(shop, x, y, 272, 46, "142e3b")
		var accent = block(box, 0, 0, 3, 46, "2c5262")
		var key = text(box, g.arsenal.KEYCAP[j + 1], 7, 7, 32, 32, 17, GOLD, true, 1)
		var label = text(box, r.EQUIP[j + 1], 45, 5, 144, 36, 16, WHITE, true)
		var price = text(box, "", 183, 5, 77, 36, 16, TEAL, true, 2)
		rows.append([box, accent, key, label, price])
	text(shop, "1    Deshacer compra de arma     ·     Pistola incluida", 28, 343, 553, 31, 15, MUTED, true)
	text(shop, "CRÉDITOS DISPONIBLES", 624, 16, 345, 27, 14, MUTED, true)
	balance = title(shop, "", 622, 39, 344, 52, 40, GOLD)
	summary = text(shop, "", 624, 94, 350, 28, 16, WHITE, true)
	ally = text(shop, "", 624, 122, 350, 30, 15, TEAL, true)
	block(shop, 624, 162, 349, 1, "345460")
	gift = text(shop, "", 624, 173, 350, 33, 16, WHITE, true)
	kit = text(shop, "", 624, 212, 350, 33, 16, WHITE, true)
	vest = text(shop, "", 624, 251, 350, 33, 16, WHITE, true)
	block(shop, 624, 298, 349, 1, "345460")
	right = text(shop, "", 624, 306, 350, 75, 16, GOLD, true)
	stat = text(u.hud, "", 33, 543, 472, 33, 15, TEAL, true)
	stat.add_theme_stylebox_override("normal", u.style(Color("08141ec9")))
	end = block(u.hud, 170, 181, 940, 322, "071923f9")
	block(end, 0, 0, 940, 3, GOLD)
	final_title = title(end, "", 28, 10, 892, 53, 34, WHITE)
	text(end, "JUGADOR", 36, 66, 280, 22, 13, MUTED, true)
	for k in 5: text(end, ["PTS", "1 vs 2", "OBJ.", "ASIST.", "BAJAS"][k], 355 + k * 109, 66, 101, 22, 13, MUTED, true, 1)
	for i in 4:
		var box = block(end, 24, 94 + i * 42, 892, 39, "132a39")
		var row = [box, text(box, "", 12, 0, 306, 39, 17, WHITE, true)]
		for k in 5: row.append(text(box, "", 331 + k * 109, 0, 101, 39, 18, GOLD if k == 0 else WHITE, true, 1))
		final_rows.append(row)
	final_hint = text(end, "", 31, 269, 875, 40, 15, TEAL, true)
	history = block(u.menu, 0, 0, 1280, 720, "071521")
	history.mouse_filter = Control.MOUSE_FILTER_STOP
	text(history, "BATALLA LIBRE    /    RIVALIDAD", 66, 32, 707, 34, 15, TEAL, true)
	hist_title = title(history, "HISTORIAL", 62, 70, 910, 68, 52, WHITE)
	u.button(history, "‹    Volver", 1014, 54, 204, history.hide)
	for j in 6:
		var box = block(history, 65 + 194 * j, 164, 180, 111, "132c38")
		text(box, ["VICTORIAS", "BAJAS", "ASISTENCIAS", "OBJETIVOS", "1 vs 2", "REMONTADA"][j], 16, 12, 156, 30, 14, MUTED, true)
		hist_info.append(title(box, "", 16, 40, 160, 58, 38, TEAL if j in [0, 4] else WHITE))
	for i in 3:
		var box = block(history, 65 + 389 * i, 300, 374, 103, "102534")
		text(box, ["MÁS VICTORIAS JUNTOS", "QUIÉN MÁS TE ELIMINÓ", "COPAS GANADAS"][i], 16, 12, 340, 30, 15, GOLD, true)
		hist_info.append(text(box, "", 16, 42, 345, 40, 21, WHITE, true))
	text(history, "VICTORIAS POR ESCENARIO", 65, 432, 700, 30, 15, TEAL, true)
	for k in 8:
		var b = block(history, 65 + 291 * (k % 4), 476 + 73 * int(k / 4), 280, 63, "122c38")
		var image = TextureRect.new()
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image.size = Vector2(58, 63)
		b.add_child(image)
		text(b, g.maps25.NAMES[k], 66, 11, 155, 40, 14, WHITE, true)
		hist_maps.append([image, text(b, "", 220, 11, 54, 40, 14, GOLD, true, 2)])
	text(history, "Perfil local    ·    Las partidas con bots cuentan. Las rivalidades solo incluyen jugadores humanos.", 66, 648, 1148, 31, 16, MUTED)
	history.hide()
	close()
func close():
	shop.hide()
	stat.hide()
	end.hide()
	last_state = ""
func best(data):
	var label = "Sin registro"
	var count = 0
	for v in data:
		if data[v] > count:
			label = v + "   ·   " + str(data[v]); count = data[v]
	return label
func open():
	var reg = g.record23
	reg.refresh("")
	var data = reg.career.get_value(reg.key, "rival297", { })
	hist_title.text = "HISTORIAL    /    " + reg.title(reg.nick.text, reg.clan.text, 0).to_upper()
	for j in 6:
		var key = ["victorias", "bajas", "apoyos", "objetivos", "gestas", "remontada"][j]
		hist_info[j].text = str(data.get(key, 0)) + (" / " + str(data.get("partidas", 0)) if j == 0 else "")
	hist_info[6].text = best(data.get("socios", { }))
	hist_info[7].text = best(data.get("rivales", { }))
	hist_info[8].text = str(data.get("titulos", 0)) + " de " + str(data.get("copas", 0))
	for i in 8:
		var pair = data.get("mapas", { }).get(g.maps25.NAMES[i], [0, 0])
		hist_maps[i][0].texture = load("res://frentes/foto%d.jpg" % i)
		hist_maps[i][1].text = "%d / %d" % [pair[0], pair[1]]
	history.show()
	history.move_to_front()
func shop_draw(p):
	var n = p.slot
	var w = r.d.main[n]
	var mate = r.partner(n)
	var mw = r.d.main[mate.slot] if mate else -1
	var attack = g.team[n] == r.d.attack
	countdown.text = ("EQUIPO" if g.golpe.on else ("ATACAS" if attack else "DEFIENDES")) + "     /     %02d s" % ceili(g.timer)
	var state = str([r.money, r.paid, r.kit, r.armor, w, mw, attack, g.war.cup, r.d.round_id])
	if state == last_state: return
	last_state = state
	var cash = r.money[n]
	balance.text = "$ " + str(cash)
	summary.text = "Llevas   /   " + r.EQUIP[w]
	ally.text = g.NAMES[mate.slot] + "   ·   " + r.EQUIP[mw] if mate else "Sin compañero"
	gift.text = "H    Regalar subfusil                 $1600" if mw == 0 else "H    Regalo no disponible"
	kit.text = "J    Kit de corte    ·    " + ("equipado" if r.kit[n] else ("solo defensa" if attack else "$400    /    3,5 s"))
	vest.text = "K    Chaleco    ·    " + (str(r.armor[n]) + " de protección" if r.armor[n] else "$550    /    35 de protección")
	right.text = "Planta en A o B en 3 s.\nProtege la bomba durante 35 s." if attack else "Vigila A y B. Mantén E para\ndesactivar en 5 s o 3,5 s con kit."
	if g.golpe.on:
		kit.text = "Maletín    /    Solo pistola al llevarlo"
		right.text = "E   Recoge el maletín. Plántalo en A o B.\nQ   Pásalo cerca de un aliado o suéltalo."
	for i in 10:
		var line = rows[i]
		var selected = w == i + 1
		var cost = r.PRICE[i + 1] if r.escrow[n] != i + 1 else 0
		var ok = cost <= cash + r.paid[n]
		line[0].color = Color("215745" if selected else ("173744" if ok else "112530"))
		line[1].color = Color(TEAL if selected else ("538492" if ok else "283943"))
		line[3].modulate = Color.WHITE if ok or selected else Color("8698a1")
		line[4].text = "EN USO" if selected else ("TUYA" if cost == 0 else "$" + str(cost))
		line[4].add_theme_color_override("font_color", Color(GOLD if selected else (TEAL if ok else "a4b4ba")))
func podium(p):
	var order = r.podium()
	var last = g.war.cup == 2
	var top = r.rank_value(order[0]) == r.rank_value(order[1])
	final_title.text = ("COPA COMPARTIDA" if top else "GANA   /   " + g.NAMES[order[0]].to_upper()) if last else "COPA RIVALIDAD    /    MAPA %d DE 3" % (g.war.cup + 1)
	for i in 4:
		var n = order[i]
		var row = final_rows[i]
		row[0].color = Color("1c504d" if p.slot == n else "132a39")
		row[1].text = ("›    " if p.slot == n else "") + g.NAMES[n]
		var values = r.rank_value(n)
		for k in 5: row[2 + k].text = str(values[k])
	final_hint.text = "Tres puntos por victoria. Desempate por 1 vs 2, objetivos, asistencias y bajas." if last else "Sigue   /   " + g.maps25.NAMES[g.war.ROTATION[3 * g.war.series + g.war.cup + 1]] + "    ·    Cambian las parejas y se reinician los créditos."
func draw(p):
	var d = r.d
	var n = p.slot
	var visible_game = not u.pause.visible and not u.plano.visible and not g.pending
	shop.visible = d.phase == d.PREVIA and visible_game and not u.tab.visible
	end.visible = d.phase == d.FINAL and g.war.cup >= 0 and visible_game
	stat.visible = d.is_live() and p.dead <= 0 and visible_game and not u.tab.visible
	if d.phase == d.PREVIA:
		g.arsenal.belt.hide()
		u.card.hide(); u.subtitle.hide()
		u.prompt.text = "Pulsa el número para comprar. Conservas tu arma si sobrevives."
		u.task.text = ""
		u.aim.hide()
		if shop.visible: shop_draw(p)
	else: last_state = ""
	if end.visible:
		final_hint.visible = g.war.cup != 2
		u.tab.hide(); g.record23.award.hide()
		podium(p)
		u.prompt.text = ("T    /    " + ("Nueva copa" if g.war.cup == 2 else "Siguiente mapa") + "      Esc    /    Salir") if g.mode == "host" else "El anfitrión continúa la serie"
	if d.phase == d.CORTE:
		u.prompt.text = "Ronda   +$%d     ·     Saldo   $%d     ·     Cambian los roles" % [r.bonus[n], r.money[n]]
	if not r.floor_guns.is_empty() or not r.pictures.is_empty(): r.dropped()
	if d.is_live():
		u.hint.text = "Ctrl  Silencio    ·    Z / X  Asomarse\nQ  Recoger arma    ·    M  Plano"
		stat.text = "   $%d     ·     Chaleco %d     ·     %s" % [r.money[n], r.armor[n], "Kit de corte" if r.kit[n] else r.EQUIP[d.main[n]]]
		if d.phase == d.CARGA and g.team[n] != d.attack and g.timer <= (g.golpe.DESACTIVA if g.golpe.on else 3.5 if r.kit[n] else 5.0) and d.runner < 0: u.notice.text = "No queda tiempo para desactivar"
		if stat.visible and d.runner < 0 and not d.close_enough(p):
			var j = r.nearby(p)
			if j < 0 and r.barrier_index(p) >= 0: u.prompt.text = "P    /    Subir o bajar la persiana"
			if j >= 0: u.prompt.text = "Q    /    Recoger " + r.EQUIP[r.floor_guns[j][1]] + "    ·    %d balas" % r.floor_guns[j][2]
	if g.war.cup >= 0 and d.phase < d.CORTE:
		d.result.text = "COPA   %d / 3     ·     RONDA %d     ·     %s" % [g.war.cup + 1, d.round_id, ("BOMBA " + ("A" if d.armed == 0 else "B")) if d.armed >= 0 else ("ATAQUE" if g.team[n] == d.attack else "DEFENSA")]
