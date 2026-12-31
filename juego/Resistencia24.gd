extends RefCounted

var g
var active = false
var progress = [0.0, 0.0]
var aid = [0.0, 0.0]
var spent = [false, false]
var site = 0
var contested = false
var sudden = false
var view
var health
var rescue
var filled = []
var beacon
var revived = [0, 0, 0, 0]
func setup(game):
	g = game
	var u = g.ui
	view = u.panel(u.hud, Vector2(421, 103), Vector2(438, 59), Color("071620eb"))
	health = u.label(view, "", 4, 1, 430, 31, 16, u.PAPER, true, 1)
	for j in 2:
		u.panel(view, Vector2(15 + 209 * j, 37), Vector2(199, 6), Color("31444d"))
		filled.append(u.panel(view, Vector2(15 + 209 * j, 37), Vector2(0, 6), Color("50dfec" if j == 0 else "ff994d")))
	rescue = u.label(u.hud, "", 316, 430, 648, 35, 19, Color("dcfdbe"), true, 1)
	rescue.add_theme_stylebox_override("normal", u.style(Color("071620ed")))
	hide()
func hide():
	view.hide()
	rescue.hide()
	if is_instance_valid(beacon): beacon.hide()
func reset():
	progress = [0.0, 0.0]
	aid = [0.0, 0.0]
	spent = [false, false]
	site = (g.duel.round_id - 1) % 2
	sudden = false
	contested = false
	if g.duel.round_id == 1: revived = g.fill01(0)
func pack():
	return [active, site, progress, aid, spent, contested, sudden, revived]
func read(a):
	active = a[0]
	site = a[1]
	progress = a[2]
	aid = a[3]
	spent = a[4]
	contested = a[5]
	sudden = a[6]
	revived = a[7]
func buddy(p):
	for o in g.peers.values():
		if o != p and g.team[o.slot] == g.team[p.slot]: return o
	return null
func can_help(p, o):
	return o and p.dead <= 0 and o.dead > 0 and not spent[g.team[p.slot]] and not p.air and p.act == 0 and p.body.position.distance_squared_to(o.body.position) < 8.41 and g.clear(p.body.position + Vector3.UP, o.body.position + Vector3.UP * 0.42)
func tick(dt):
	var d = g.duel
	var alive = [0, 0]
	var zone = [0, 0]
	var helping = [false, false]
	for id in g.peers:
		var p = g.peers[id]
		if p.dead > 0: continue
		var f = g.team[p.slot]
		var o = buddy(p)
		if id < 0: d.bot(id, p, dt)
		var assist = can_help(p, o) and (id < 0 or p.hold > 0.0)
		p.hold = maxf(0.0, p.hold - dt)
		if assist:
			p.dir = Vector2.ZERO
			p.trigger_window = 0.0
			p.shoot = false
			p.bash = false
			p.jump = false
			p.load = 0.0
		var old = p.hp
		g.simulate(id, p, dt)
		if assist and p.hp == old and can_help(p, o):
			helping[f] = true
			aid[f] += dt
			if aid[f] >= 2.5:
				aid[f] = 0.0
				spent[f] = true
				revived[p.slot] += 1
				o.hp = roundi(g.war.health * 0.48)
				o.dead = 0.0
				o.body.collision_layer = 8
				o.body.velocity = Vector3.ZERO
				o.protect = 0.55
				o.delay = 0.55
				o.shoot = false
				o.bash = false
				o.jump = false
				o.trigger_window = 0.0
				o.dir = Vector2.ZERO
				g.squad.report[o.slot] = ""
				g.announce(g.NAMES[p.slot] + " levantó a " + g.NAMES[o.slot])
	for f in 2:
		if not helping[f]: aid[f] = 0.0
	for p in g.peers.values():
		if p.dead <= 0:
			var f = g.team[p.slot]
			alive[f] += 1
			if d.site(p) == site: zone[f] += 1
	for f in 2:
		if alive[f] == 0:
			d.win(1 - f, "Patrulla eliminada")
			return
	contested = zone.min() > 0
	if not contested and zone.max() > 0:
		var leading = 0 if zone[0] > 0 else 1
		progress[leading] = minf(1.0, progress[leading] + dt / 7.0)
		if progress[leading] >= 1.0:
			d.win(leading, "Núcleo dominado")
			return
	if g.timer <= 0.0:
		if not is_equal_approx(progress[0], progress[1]):
			d.win(int(progress[1] > progress[0]), "Mayor control del núcleo")
		elif alive[0] != alive[1]:
			d.win(int(alive[1] > alive[0]), "Superioridad numérica")
		else: sudden = true
func goal(p, a):
	var f = g.team[p.slot]
	var o = buddy(p)
	var q = g.duel.SITES[site]
	if o and o.dead > 0 and not spent[f] and not sudden and p.body.position.distance_to(o.body.position) < 24 and progress[1 - f] < 0.87:
		return o.body.position
	var guard = o and o.dead <= 0 and o.body.position.distance_squared_to(q) < 10 and p.body.position.distance_squared_to(q) > 12
	if guard: return q + Vector3(4.5 if f == 0 else -4.5, 0, 4.0 * a.lane)
	return q + Vector3(0.0, 0.0, a.lane * 1.35)
func draw(p):
	var d = g.duel
	var u = g.ui
	hide()
	if not d.enabled or not active: return
	var f = g.team[p.slot]
	var name_site = d.NAMES[site]
	d.badges[1 - site][0].hide()
	u.title.text = g.TEAM[f].to_upper() + "   /   RESISTENCIA"
	d.result.text = ("MUERTE SÚBITA" if sudden and d.is_live() else "RONDA %d    ·    AL MEJOR DE NUEVE" % d.round_id)
	if d.phase == d.PREVIA:
		u.subtitle.text = name_site + "   ·   Controla 7 s o elimina a tus rivales. Mantén E para rescatar una vez por equipo."
	if d.phase == d.CORTE: u.prompt.text = "Siguiente núcleo   /   " + d.NAMES[1 - site]
	if not d.is_live(): return
	u.prompt.text = ""
	u.task.text = ""
	d.bar.hide()
	if u.plano.visible or u.pause.visible or Input.is_key_pressed(KEY_TAB): return
	view.show()
	health.text = "%d %%   ·   %s   ·   %d %%" % [int(100 * progress[0]), "EN DISPUTA" if contested else name_site, int(100 * progress[1])]
	for j in 2: filled[j].size.x = 199.0 * progress[j]
	var o = buddy(p)
	if not o or spent[f]: return
	if o.dead > 0 and p.dead <= 0:
		if not is_instance_valid(beacon):
			beacon = Label3D.new()
			beacon.modulate = Color("cfff9c")
			beacon.font_size = 41
			beacon.pixel_size = 0.009
			beacon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			g.arena.add_child(beacon)
		beacon.position = o.body.position + Vector3.UP * 1.14
		beacon.text = "+  " + g.NAMES[o.slot]
		beacon.show()
		rescue.text = "Mantén E   /   Reanimar   %d %%" % int(40.0 * aid[f]) if can_help(p, o) else "Aliado caído   ·   %d m" % roundi(p.body.position.distance_to(o.body.position))
		rescue.show()
