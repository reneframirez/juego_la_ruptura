extends RefCounted

var g
var marker
var recap
var icon
var tempo
var local_mark = []
var marks = [[], []]
var stamp = [-10.0, -10.0, -10.0, -10.0]
var cooldown = [0.0, 0.0]
var relays = [0, 0, 0, 0]
var received = [{ }, { }, { }, { }]
var report = ["", "", "", ""]
var last_run = -1
var last_call = -99
var lane23 = [0, 0, 0, 0]
func setup(game):
	g = game
	var u = g.ui
	marker = u.label(u.hud, "", 0, 0, 182, 30, 16, Color("ffdc77"), true, 1)
	recap = u.label(u.hud, "", 214, 424, 852, 47, 19, u.PAPER, true, 1)
	icon = u.label(u.hud, "", 385, 440, 510, 32, 17, u.PAPER, true, 1)
	tempo = u.label(u.hud, "", 375, 152, 530, 28, 17, Color("ffda82"), true, 1)
	for node in [marker, recap, icon, tempo]:
		node.add_theme_stylebox_override("normal", u.style(Color("06131bef")))
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.hide()
func reset():
	last_run = -1
	last_call = -99
	local_mark = []
	marks = [[], []]
	stamp = g.fill01(-10.0)
	cooldown = [0.0, 0.0]
	relays = g.fill01(0)
	received = g.fill01({ })
	report = g.fill01("")
	lane23 = g.fill01(0)
	for node in [marker, recap, icon, tempo]:
		if is_instance_valid(node): node.hide()
func pack():
	return [last_run, cooldown, relays, report, g.record23.medals]
func unpack(v):
	last_run = v[0]
	cooldown = v[1]
	relays = v[2]
	report = v[3]
	g.record23.medals = v[4]
func get_member(slot):
	for o in g.peers.values():
		if o.slot == slot: return o
	return null
func can_pass(p, other):
	if not other or other == p or p.dead > 0 or other.dead > 0: return false
	var f = g.team[p.slot]
	if f != g.team[other.slot] or cooldown[f] > g.stage_time: return false
	if p.air or other.air or p.act in [3, 5] or other.act in [3, 5]: return false
	var a = p.body.position + Vector3.UP * (0.87 if p.low else 1.32)
	var b = other.body.position + Vector3.UP * (0.87 if other.low else 1.32)
	return a.distance_squared_to(b) <= 49.0 and g.clear(a, b) and not g.duel.obscured(a, b)
func handoff(id, p):
	var f = g.team[p.slot]
	var flag = g.duel.flag
	if not flag.rules or not g.duel.is_live(): return
	var sender = get_member(flag.carrier[1 - f])
	if not sender: return
	var receiver = null
	if sender == p:
		var best = INF
		for other in g.peers.values():
			if not can_pass(p, other): continue
			var dist = p.body.position.distance_squared_to(other.body.position)
			if dist < best: best = dist; receiver = other
	else:
		for key in g.peers:
			if key < 0 and g.peers[key] == sender and can_pass(sender, p): receiver = p
	if not receiver:
		if id > 0: g.inform(id, "Relevo a 7 m sin humo. Solo puedes pedirle la bandera a un bot.")
		return
	receiver.protect = 0.0
	flag.carrier[1 - f] = receiver.slot
	flag.where[1 - f] = receiver.body.position
	cooldown[f] = g.stage_time + 3.0
	relays[sender.slot] += 1
	if g.sala.active: g.pulsa.relay(sender.slot)
	flag.notice("Relevo   ·   " + g.NAMES[sender.slot] + "   →   " + g.NAMES[receiver.slot])
	for role in g.duel.roles.values(): role.next = 0.0
func mark(p):
	if p.dead > 0 or g.stage_time - stamp[p.slot] < 1.35: return
	if g.duel.enabled and not g.duel.is_live(): return
	if not g.duel.enabled and g.phase not in [1, 2, 7]: return
	var from = p.body.position + Vector3.UP * (0.99 if p.low else 1.55) + g.shoulder(p)
	var dir = Vector3.FORWARD.rotated(Vector3.RIGHT, p.pitch).rotated(Vector3.UP, p.yaw)
	var q = from + dir * 57.0
	var ray = PhysicsRayQueryParameters3D.create(from, q, 11, [p.body.get_rid()])
	var hit = g.get_world_3d().direct_space_state.intersect_ray(ray)
	var enemy = false
	if hit:
		q = hit.position
		var actor = hit.collider
		enemy = actor.has_meta("bot")
		if actor.has_meta("player"):
			var other = g.peers.get(actor.get_meta("player"))
			enemy = g.duel.enabled and other and g.team[other.slot] != g.team[p.slot]
	if g.duel.enabled and g.duel.obscured(from, q): return
	stamp[p.slot] = g.stage_time
	var f = g.team[p.slot] if g.duel.enabled else 0
	var m = [p.slot, q, g.stage_time + 5.0, enemy]
	marks[f] = m
	for key in g.peers:
		var o = g.peers[key]
		if g.duel.enabled and g.team[o.slot] != f: continue
		if key < 0:
			if g.duel.roles.has(key): g.duel.roles[key].next = 0.0
		elif key == g.local_id: g.signal23(g.serial, m)
		elif g.mode == "host": g.signal23.rpc_id(key, g.serial, m)
func active(m):
	return not m.is_empty() and m[2] > g.stage_time
func bot_dest(p, usual):
	var f = g.team[p.slot]
	var m = marks[f]
	if not active(m) or p.slot in g.duel.flag.carrier: return usual
	if g.duel.flag.rules and (g.duel.flag.carrier[f] != -1 or g.duel.flag.expiry[f] > 0.0): return usual
	if g.duel.phase == g.duel.CARGA or g.duel.runner >= 0: return usual
	return m[1]
func damage(attacker, victim, amount):
	var n = attacker.slot
	var r = received[victim.slot]
	if not r.has(n) or g.stage_time - r[n][2] > 8.0: r[n] = [0, 0, 0.0]
	r[n][0] += mini(victim.hp, amount)
	r[n][1] += 1
	r[n][2] = g.stage_time
func down(attacker, victim, weapon, critical):
	var i = attacker.slot
	var j = victim.slot
	var data = received[j].get(i, [0, 0, 0.0])
	var back = received[i].get(j, [0, 0, -99.0])
	var retaliation = back[0] if g.stage_time - back[2] < 8 else 0
	report[j] = "%s   /   %s%s   ·   %d m     |     Recibiste %d   ·   Infligiste %d" % [g.NAMES[i], weapon, "  ◆" if critical else "", roundi(victim.body.position.distance_to(attacker.body.position)), data[0], retaliation]
func spawn(p, normal):

	var f = g.team[p.slot]
	var threats = []
	for o in g.peers.values():
		if g.team[o.slot] != f and o.dead <= 0 and normal.distance_squared_to(o.body.position) < 1600.0: threats.append(o)
	if threats.is_empty(): return normal
	var best = normal
	var high = -INF
	var side = signf(normal.x)
	for i in [0, -1, 1]:
		var target = normal if i == 0 else Vector3(side * (g.maps25.map.w - 6.0 if g.maps25.current else 81.0), 0.05, i * 12.5)
		if i != 0 and g.maps25.current:
			target = g.maps25.safe_point(target)
			target.y = 0.05
		var rating = 100.0
		for foe in threats:
			var eye = foe.body.position + Vector3.UP * 1.34
			var visible = g.clear(eye, target + Vector3.UP * 1.34)
			rating = minf(rating, target.distance_to(foe.body.position) - (29.0 if visible else 0.0))
		for o in g.peers.values():
			if o != p and o.dead <= 0 and o.body.position.distance_to(target) < 3.0: rating -= 55.0
		if rating > high:
			high = rating
			best = target
	return best
func check_clock():
	var flag = g.duel.flag
	if flag.overtime or flag.victor >= 0: return
	if g.timer > 0: return


	if last_run < 0:
		var mask = 0
		for i in 2:
			if flag.carrier[i] >= 0: mask |= 1 << i
		if mask:
			last_run = mask
			flag.notice("¡Último cruce!   /   Capturen o recuperen la bandera")
			return
	else:
		for i in 2:
			if flag.at_base(i): last_run &= ~(1 << i)
		if last_run > 0: return
		last_run = -1
	if flag.rules == 1 and flag.scores()[0] != flag.scores()[1]: flag.finish(int(flag.scores()[1] > flag.scores()[0]), "Más capturas")
	elif g.points[0] != g.points[1]: flag.finish(0 if g.points[0] > g.points[1] else 1, "Más bajas")
	else:
		g.timer = 0.0
		flag.overtime = true
		flag.notice("Empate    /    Decide la próxima baja o captura")
func draw(p):
	var d = g.duel
	var u = g.ui
	var f = g.team[p.slot]
	var shown = not (u.pause.visible or u.plano.visible or Input.is_key_pressed(KEY_TAB))
	var live = d.enabled and d.is_live()
	marker.visible = shown and active(local_mark) and (live or g.phase in [1, 2, 7])
	if marker.visible:
		var v = local_mark[1] - g.cam.position
		var rel = v.rotated(Vector3.UP, -g.cam.rotation.y)
		var a = atan2(rel.x, -rel.z)
		var pos = Vector2(clampf(640.0 + a * 520.0, 115.0, 1165.0), 246.0)
		if absf(a) < 0.9 and not g.cam.is_position_behind(local_mark[1]):
			pos = g.cam.unproject_position(local_mark[1]) - Vector2(0, 54)
			pos.x = clampf(pos.x, 108.0, 1172.0)
			pos.y = clampf(pos.y, 226.0, 492.0)
			if pos.distance_to(Vector2(640, 360)) < 81: pos.y = 273
		marker.position = pos - Vector2(91, 15)
		marker.text = ("‹  " if a < -1 else "") + ("Peligro" if local_mark[3] else g.NAMES[local_mark[0]]) + "  ·  %d m" % roundi(v.length()) + ("  ›" if a > 1 else "")
		marker.add_theme_color_override("font_color", Color("ff896b" if local_mark[3] else "ffdc77"))
	recap.visible = shown and live and p.dead > 0.0 and report[p.slot] != ""
	if recap.visible: recap.text = report[p.slot]
	tempo.visible = false
	icon.visible = false
	if not live: return
	u.hint.text = "M  Plano   ·   C  Señalar   ·   V / B  Rutas\nY  Granada   ·   G  Humo"
	if not d.flag.rules: return
	if last_run >= 0:
		d.result.text = "ÚLTIMO CRUCE    /    SIN LÍMITE"
		d.result.add_theme_color_override("font_color", u.AMBER)
	if not d.flag.overtime and g.timer <= 10 and ceili(g.timer) != last_call:
		last_call = ceili(g.timer)
		g.play("pick", -16.0)
	if not shown or p.dead > 0: return
	if d.flag.carrier[1 - f] >= 0 and cooldown[f] <= g.stage_time:
		var best = INF
		for key in g.peers:
			var o = g.peers[key]
			if o == p or g.team[o.slot] != f or not can_pass(p, o): continue
			if d.flag.carrier[1 - f] != p.slot and (key >= 0 or o.slot != d.flag.carrier[1 - f]): continue
			var distance = p.body.position.distance_squared_to(o.body.position)
			if distance >= best: continue
			best = distance
			icon.text = "E   /   Pasa la bandera a " + g.NAMES[o.slot] if d.flag.carrier[1 - f] == p.slot else "E   /   Pide la bandera al compañero"
			icon.visible = true
	if d.flag.sub.visible: return
	if last_run >= 0:
		tempo.text = "La prórroga termina al capturar o recuperar la bandera"
		tempo.visible = true
	elif d.flag.carrier[f] >= 0:
		tempo.text = "Han robado tu bandera. Intercepta por el centro o las bóvedas."
		tempo.visible = true
