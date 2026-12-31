extends RefCounted
# El portador planta el maletin en A o B. Quedan 30 s para defenderlo; el rival lo corta manteniendo E.
const PLANTA = 2.0
const DEFENSA = 30.0
const DESACTIVA = 4.0
const RONDA = 120.0

var g
var d
var on = false
var circuit = false
var pick = 2
var trigger
var menu
var picture
var map_btn
var box
var badge
var icon
var ribbon
var progress
var start = Vector3.ZERO
var pos = Vector3.ZERO
var ping = Vector3.ZERO
var owner = -1
var route = 0
var lock = 0.0
var scan = 0.0
var capture = 0.0
var control = [0.0, 0.0]
var next = 0.0
var prev_site = -1
var baton = [0, 0, 0, 0]
var buddy_hint = null
var hint_time = 0.0
var last_pass = -1
var blocked = -1
func setup(game):
	g = game
	d = g.duel
	var c = g.central291
	trigger = c.button(c.base, "Golpe y fuga    ›", 1061, 377, 164, 56, show_menu, false, 16)
	trigger.hide()
	trigger.add_theme_stylebox_override("normal", g.ui.style(Color("ffb76e")))
	var u = g.rival.ui
	menu = u.block(g.ui.menu, 0, 0, 1280, 720, "061820")
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	u.text(menu, "LA  RUPTURA      /      ADRENALINA        •        02 CONTRA 02", 56, 28, 802, 40, 16, "85e6dc", true)
	u.title(menu, "GOLPE Y FUGA", 52, 68, 945, 85, 62, "f8f8ee")
	g.ui.button(menu, "‹    Volver", 1015, 45, 203, menu.hide)
	picture = c.picture(menu, "", 56, 165, 636, 358)
	u.block(menu, 56, 165, 636, 4, "ffb767")
	map_btn = c.button(menu, "", 56, 533, 636, 58, change_map, false, 18)
	u.text(menu, "UN MALETÍN    /    DOS PUNTOS", 736, 160, 482, 40, 18, "ffbf73", true)
	var hints = ["Recoge el maletín del centro con E.", "Solo llevas pistola. Cúbrete y avanza.", "Con Q pásalo a un aliado a 6 m o suéltalo.", "Mantén E 2 s en A o B y defiende 30 s."]
	for i in 4:
		u.text(menu, "0" + str(i + 1), 736, 217 + i * 49, 43, 39, 18, "83ebdc", true)
		u.text(menu, hints[i], 783, 217 + i * 49, 469, 39, 17, "ecf5f2")
	u.block(menu, 735, 430, 484, 1, "41606b")
	var tip = u.text(menu, "Si explota, gana quien lo plantó. El rival\nlo desactiva manteniendo E durante 4 s.\nSin plantar, a los 2 min gana la posesión.", 736, 448, 480, 104, 18, "c6d8e2")
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	u.text(menu, "El torneo rota mapas y parejas automáticamente.", 736, 552, 501, 39, 17, "83ebdc", true)
	c.button(menu, "Practicar con bots", 56, 622, 300, 62, launch.bind(false), false, 18)
	c.button(menu, "Crear sala LAN   ›", 370, 622, 322, 62, launch.bind(true), true, 19)
	c.button(menu, "Torneo automático     /     4 amigos LAN", 734, 622, 485, 62, tournament, false, 18)
	menu.hide()
	badge = u.block(g.ui.hud, 0, 0, 206, 33, "0c2027f5")
	icon = u.text(badge, "", 0, 0, 206, 33, 16, "ffcb82", true, 1)
	ribbon = u.block(g.ui.hud, 352, 98, 576, 36, "071922ed")
	progress = u.block(ribbon, 0, 33, 0, 3, "ffb864")
	u.text(ribbon, "", 0, 0, 576, 34, 16, "a1f4df", true, 1)
	hide()
func hide():
	badge.hide(); ribbon.hide()
	if is_instance_valid(box): box.hide()
func show_menu():
	if g.mode != "menu": return
	update_map()
	menu.move_to_front(); menu.show()
func change_map():
	pick = (pick + 1) % g.maps25.NAMES.size()
	update_map()
func update_map():
	picture.texture = load("res://frentes/foto%d.jpg" % pick)
	map_btn.text = g.maps25.NAMES[pick] + "       /       Cambiar escenario    ›"
func launch(lan):
	if g.mode != "menu": return
	menu.hide()
	g.maps25.choose(pick)
	d.launch(lan, 0, true, true)
func tournament():
	if g.mode != "menu": return
	menu.hide()
	g.rival.start(true)
func configure(active, series = false):
	on = active
	circuit = on and series
	if not on: owner = -1
func build():
	hide()
	box = null
	if not on: return
	start = g.arena.free_place(Vector3.ZERO) - Vector3.UP * 1.02
	box = Node3D.new()
	g.arena.add_child(box)
	var a = g.arena
	a.block(box, Vector3(0, 0.25, 0), Vector3(0.76, 0.48, 0.32), "263643")
	for s in [-1, 1]:
		a.block(box, Vector3(s * 0.26, 0.25, 0), Vector3(0.081, 0.5, 0.35), "ffce65")
		a.block(box, Vector3(0.13 * s, 0.53, 0), Vector3(0.05, 0.12, 0.08), "1b2530")
	a.block(box, Vector3(0, 0.59, 0), Vector3(0.31, 0.047, 0.083), "ffce65")
	a.block(box, Vector3(0, 0.24, 0), Vector3(0.15, 0.1, 0.36), "8fffee")
	for child in box.get_children(): child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	box.rotation.y = PI * 0.5
	box.position = start
	if g.mode != "client": pos = start; ping = start
func pack():
	if not on: return []
	return [pos, owner, scan, ping, capture, control, next, baton]
func read(x):
	if not on or x.size() != 8: return
	if x[1] != owner: hint_time = 0.0
	pos = x[0]; owner = x[1]; scan = x[2]; ping = x[3]; capture = x[4]; control = x[5]; next = x[6]; baton = x[7]
func reset():
	owner = -1; lock = 0.0; scan = 0.0; capture = 0.0; next = 0.0; last_pass = -1; blocked = -1
	buddy_hint = null; hint_time = 0.0
	pos = start; ping = start; control = [0.0, 0.0]
	route = d.round_id % 2
	prev_site = -1
	if d.round_id == 1: baton = g.fill01(0)
func get_player(n):
	for p in g.peers.values():
		if p.slot == n: return p
	return null
func reach(p):
	return owner < 0 and d.phase == d.VIVA and (lock <= 0 or blocked != p.slot) and p.body.position.distance_squared_to(pos) < 5.76 and g.clear(p.body.position + Vector3.UP, pos + Vector3.UP * 0.34)
func partner(p):
	var closest = null
	var best = 36.0
	var src = p.body.position
	for m in g.peers.values():
		if m.slot == p.slot or m.dead > 0 or g.team[m.slot] != g.team[p.slot]: continue
		var dist = src.distance_squared_to(m.body.position)
		if dist > best or (dist == best and closest and m.slot > closest.slot): continue
		if not g.clear(src + Vector3.UP, m.body.position + Vector3.UP): continue
		if g.sala.active and d.obscured(src + Vector3.UP, m.body.position + Vector3.UP): continue
		closest = m
		best = dist
	return closest
func take(p, passed = false):
	if g.sala.active and not passed: g.pulsa.first_touch(p.slot)
	owner = p.slot; capture = 0.0; lock = 0.35; scan = 4.0; blocked = -1
	pos = p.body.position; ping = pos
	p.weapon = 0; p.load = 0.0; p.heat = 0.0; p.hold = 0.0; p.delay = maxf(p.delay, 0.15); p.unlock = 1
	g.announce(g.NAMES[owner] + (" recibió el pase" if passed else " tiene el maletín"))
func drop(p):
	p.unlock = 1 | (1 << d.main[p.slot])
	owner = -1; capture = 0.0; blocked = p.slot; lock = 0.66
	pos = g.arena.free_place(p.body.position) - Vector3.UP * 1.02
	if g.sala.active:
		var from = p.body.position + Vector3.UP * 0.31
		var floor_hit = g.trace_wall(from, from - Vector3.UP * 11.0)
		if floor_hit: pos = floor_hit.position + Vector3.UP * 0.045
	ping = pos
	last_pass = -1
	g.announce("Maletín libre")
func intercept(id, p, k):
	if not on or not d.is_live(): return false
	if p.dead > 0: return true
	if owner != p.slot: return false
	if k == g.rival.LOOT:
		if lock > 0: return true
		var buddy = partner(p)
		if buddy:
			p.unlock = 1 | (1 << d.main[p.slot])
			baton[p.slot] += 1; last_pass = p.slot
			if g.sala.active: g.pulsa.relay(p.slot)
			take(buddy, true)
		else: drop(p)
		return true
	return k in [4, 5, 6, 70, 71, 72, 106, 107, 108, 109, 110, 44, 60, 61, 74, 98]
func plantar(p, site):
	g.rival.objective(owner)
	if last_pass >= 0: g.rival.assists[last_pass] += 1; g.rival.earn(last_pass, 150)
	p.unlock = 1 | (1 << d.main[p.slot])
	p.weapon = d.main[p.slot]; p.delay = maxf(p.delay, 0.3); p.hold = 0.0
	owner = -1; capture = 0.0; last_pass = -1; blocked = -1
	pos = d.SITES[site]; ping = pos
	d.attack = g.team[p.slot]
	d.armed = site; d.current = -1; d.runner = -1; d.action = 0.0
	d.phase = d.CARGA
	g.timer = DEFENSA
	for ai in d.roles.values(): ai.next = 0.0
	g.announce("Maletín plantado en " + ("A" if site == 0 else "B") + "   ·   30 segundos")
func bot_goal(p, a):
	if d.phase == d.CARGA:
		var side = 1.0 if g.team[p.slot] == 1 else -1.0
		if g.team[p.slot] == d.attack: return pos + Vector3(side * 4.6, 0, a.lane * 4.2)
		return pos if d.runner < 0 or d.runner == p.slot else pos + Vector3(side * 3.6, 0, -a.lane * 3.4)
	if owner < 0: return pos
	if owner == p.slot:
		var goal = d.orders[g.team[p.slot]]
		if goal < 0: goal = route
		return d.SITES[goal]
	if g.team[owner] == g.team[p.slot]:
		var spot = d.SITES[0] if pos.distance_squared_to(d.SITES[0]) < pos.distance_squared_to(d.SITES[1]) else d.SITES[1]
		return pos.move_toward(spot, 3.0) + Vector3(a.lane * 1.7, 0, 0)
	return ping
func win(f, reason): d.win(f, reason)
func cierre():
	if circuit and g.war.cup in [0, 1] and d.phase == d.FINAL: next = 10.0
func step(dt):
	lock = maxf(0.0, lock - dt)
	var live = [0, 0]
	for id in g.peers:
		var p = g.peers[id]
		if p.dead > 0: continue
		if id < 0: d.bot(id, p, dt)
		if owner == p.slot:
			p.weapon = 0; p.bash = false; p.charge = -1.0
			if d.site(p) >= 0 and p.hold > 0:
				p.shoot = false; p.dir = Vector2.ZERO; p.jump = false; p.trigger_window = 0.0
		g.simulate(id, p, dt)
	for p in g.peers.values():
		if p.dead > 0:
			if p.slot == owner: drop(p)
		else: live[g.team[p.slot]] += 1
	if live[0] == 0 or live[1] == 0:
		win(1 if live[0] == 0 else 0, "Equipo eliminado")
		return
	var near = null
	var best_gap = INF
	for p in g.peers.values():
		if p.dead > 0: continue
		if p.hold > 0:
			if owner < 0 and reach(p):
				var dist = p.body.position.distance_squared_to(pos)
				if dist < best_gap: near = p; best_gap = dist
			p.hold = maxf(0.0, p.hold - dt)
	if near: take(near)
	if owner >= 0:
		var p = get_player(owner)
		pos = p.body.position
		scan -= dt
		if scan <= 0.0: ping = pos; scan = 4.0
		control[g.team[owner]] += dt
		var site = d.site(p)
		if prev_site != site: capture = 0.0; prev_site = site
		if site >= 0 and p.hold > 0 and p.load <= 0:
			capture += dt
			if capture >= PLANTA:
				plantar(p, site)
				return
		else: capture = 0.0
	if g.timer <= 0.0:
		var side = 0 if control[0] > control[1] else 1
		if absf(control[0] - control[1]) < 0.001:
			side = g.team[owner] if owner >= 0 else d.attack
			win(side, "Empate    /    Prioridad de " + g.TEAM[side])
		else: win(side, "Mayor tiempo de control")
func marker():
	if d.phase == d.CARGA and d.armed >= 0: return d.SITES[d.armed]
	return pos if owner < 0 or g.team[owner] == g.team[g.slot] else ping
func draw(p):
	var u = g.ui
	var show = d.is_live() and not g.pending and not u.pause.visible and not u.plano.visible and not u.tab.visible
	ribbon.visible = show; badge.visible = show
	if not is_instance_valid(box): return
	box.visible = owner < 0 and d.phase <= d.VIVA
	if box.visible: box.position = pos
	var team = g.team[p.slot]
	var mine = p.slot == owner
	var ally = owner >= 0 and g.team[owner] == team
	u.title.text = "GOLPE Y FUGA   /   " + g.TEAM[team].to_upper()
	if d.phase == d.PREVIA:
		u.prompt.text = "E   Recoger, plantar o desactivar     ·     Q   Pasar o soltar     ·     U   Cortar la luz en A o B"
		g.liga.layout_title.text = "GOLPE Y FUGA      /      Primero en ganar 3      ·      2 min      ·      " + g.liga.MAPS[g.liga.layout]
	elif d.phase == d.CORTE: u.prompt.text = "Ronda   +$%d      ·      Saldo   $%d      ·      Vuelve el maletín al centro" % [g.rival.bonus[p.slot], g.rival.money[p.slot]]
	elif d.phase == d.FINAL and circuit and g.war.cup in [0, 1]:
		g.liga.next_label.text = "Cambio de mapa y parejas en %d s     ·     T   Adelantar (anfitrión)" % ceili(next)
	if d.is_live(): d.result.text = "RONDA %d     /     " % d.round_id + ("TORNEO   %d DE 3" % (g.war.cup + 1) if circuit else "GOLPE Y FUGA")
	if not show: return
	u.hint.text = "E  Objetivo    ·    Q  Pasar o soltar\nP  Puerta    ·    U  Luz    ·    M  Plano"
	var goal = marker()
	var v = (goal - g.cam.position).rotated(Vector3.UP, -g.cam.rotation.y)
	var angle = atan2(v.x, -v.z)
	var px = clampf(640.0 + angle * 430.0, 382.0, 1155.0)
	badge.position = Vector2(px - 103.0, 146.0)
	badge.visible = not mine
	if d.phase == d.CARGA: draw_carga(p, team, angle, goal); return
	icon.text = ("MALETÍN" if owner < 0 else ("ALIADO" if ally else "ÚLTIMA SEÑAL")) + "   %d m" % roundi(goal.distance_to(p.body.position))
	if absf(angle) > 0.92: icon.text = ("‹  " if angle < 0 else "") + icon.text + ("  ›" if angle >= 0 else "")
	var who = "LIBRE" if owner < 0 else ("LO LLEVAS TÚ" if mine else g.NAMES[owner].to_upper())
	ribbon.get_child(1).text = "ARCA   %.1f s       /       %s       /       %.1f s   RUPTURA" % [control[0], who, control[1]]
	progress.size.x = 576.0 * minf(1.0, capture / PLANTA)
	if p.dead > 0: return
	u.task.text = "A los 2 min gana la mayor posesión   ·   Empate para " + g.TEAM[d.attack] if owner < 0 else "Próxima señal en %d s     ·     " % ceili(scan) + ("Llega a A o B" if ally else "Vigila las dos salidas")
	if owner < 0: u.prompt.text = "E   /   Recoger el maletín" if reach(p) else "Llega primero al maletín"
	elif mine:
		if hint_time <= g.stage_time or hint_time > g.stage_time + 0.16:
			buddy_hint = partner(p)
			hint_time = g.stage_time + 0.11
		u.prompt.text = "Q   /   Pasar a " + g.NAMES[buddy_hint.slot] if buddy_hint else "Q   /   Soltar el maletín"
		if d.site(p) >= 0: u.prompt.text = "Mantén E   /   Plantar el maletín   %.1f s" % maxf(0.0, PLANTA - capture)
	elif ally: u.prompt.text = "Cubre a " + g.NAMES[owner] + "   ·   Acércate para recibir un pase"
	else: u.prompt.text = "Intercepta al portador en A o B"
func draw_carga(p, team, angle, goal):
	var u = g.ui
	var cuida = team == d.attack
	var letra = "A" if d.armed == 0 else "B"
	var queda = ceili(g.timer)
	icon.text = "MALETÍN  " + letra + "   %d m" % roundi(goal.distance_to(p.body.position))
	if absf(angle) > 0.92: icon.text = ("‹  " if angle < 0 else "") + icon.text + ("  ›" if angle >= 0 else "")
	ribbon.get_child(1).text = "PLANTADO EN " + letra + "       /       EXPLOTA EN %d s       /       " % queda + ("DEFIÉNDELO" if cuida else "DESACTÍVALO")
	progress.size.x = 576.0 * (d.action if d.runner >= 0 else clampf(g.timer / DEFENSA, 0.0, 1.0))
	if p.dead > 0: return
	var corta = d.runner >= 0
	u.task.text = "El rival está desactivando el maletín" if cuida and corta else ("Aguanta hasta que explote" if cuida else "" if d.runner == p.slot else "Llega a " + letra + " y mantén E durante 4 s")
	if cuida: u.prompt.text = "¡Lo están desactivando!   ·   Vuelve a " + letra if corta else "Protege el maletín en " + letra
	elif d.runner == p.slot: u.prompt.text = "Desactivando   /   %.1f s" % maxf(0.0, DESACTIVA * (1.0 - d.action))
	elif corta: u.prompt.text = "Cubre a " + g.NAMES[d.runner] + "   ·   Está desactivando"
	elif d.close_enough(p): u.prompt.text = "Mantén E   /   Desactivar el maletín" if g.timer > DESACTIVA else "Ya no alcanza el tiempo   ·   ¡Aléjate!"
	else: u.prompt.text = "Desactiva el maletín en " + letra
