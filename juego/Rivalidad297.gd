extends RefCounted

const PRICE = [0, 2400, 1350, 1600, 3100, 3350, 2050, 1100, 650, 2250, 2650]
const EQUIP = ["Pistola", "Fusil", "Escopeta", "Subfusil", "Precisión", "Ametralladora", "Semiauto", "Doble cañón", "Magnum", "Silenciado", "Cerrojo"]
const KEYS = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS]
const ZERO = [0, 0, 0, 0]
const BUY = 800
const GIFT = 820
const KIT = 821
const VEST = 822
const LOOT = 823
const SPEED = [36, 36, 36, 36, 39, 36, 39]
const SIDE = [0, 0, 0, 0, 1, 0, 0]
const EDGE = [47, 48, 45, 49, 49, 47, 50]
var g
var d
var on = false
var preferred = true
var money = [950, 950, 950, 950]
var paid = ZERO.duplicate()
var escrow = ZERO.duplicate()
var loss = [0, 0]
var carry = ZERO.duplicate()
var kit = ZERO.duplicate()
var armor = ZERO.duplicate()
var floor_guns = []
var objects = ZERO.duplicate()
var assists = ZERO.duplicate()
var comeback = ZERO.duplicate()
var kills = ZERO.duplicate()
var vs = []
var deficit = [0, 0]
var series_stats = []
var last_alive = [-1, -1]
var bonus = ZERO.duplicate()
var ui = preload("res://Tienda297.gd").new()
var pictures = []
func setup(game):
	g = game
	d = g.duel
	ui.setup(self)
	init_series()
func init_series():
	series_stats = []
	for i in g.seats(): series_stats.append([0, 0, 0, 0])
func packet():
	if not on: return []
	return [money, paid, escrow, carry, kit, armor, floor_guns, objects, assists, comeback, kills, vs, deficit, series_stats, bonus, loss, gates, g.liga.pack(), g.golpe.pack(), g.balance.pack(), g.sector.pack()]
func accept(x):
	if not on or x.size() < 18: return
	money = x[0]; paid = x[1]; escrow = x[2]; carry = x[3]; kit = x[4]; armor = x[5]
	floor_guns = x[6]; objects = x[7]; assists = x[8]; comeback = x[9]; kills = x[10]
	vs = x[11]; deficit = x[12]; series_stats = x[13]; bonus = x[14]; loss = x[15]
	change(x[16])
	g.liga.read(x[17])
	if x.size() > 18: g.golpe.read(x[18])
	if x.size() > 19: g.balance.read(x[19])
	if x.size() > 20: g.sector.read(x[20])
func hide():
	ui.close()
	pictures.clear()
func start(heist = false):
	if g.mode != "menu": return
	g.war.prepare(0)
	g.golpe.configure(heist, heist)
	g.liga.fast = heist
	on = true
	g.war.health = 150
	g.war.power = 1.0
	g.war.skills = g.fill01(0)
	g.war.cup = 0
	g.war.series = 0
	g.war.totals = g.fill01(0)
	g.maps25.use(g.war.ROTATION[0])
	d.enabled = true
	d.story = false
	d.flag.rules = 0
	g.start_host()
	if g.mode == "menu":
		d.enabled = false
		g.war.cup = -1
		on = false
		g.golpe.configure(false)
func home(n):
	var i = g.maps25.current
	var side = 1 if g.team[n] == 1 else -1
	var z = SIDE[i] + side * (-2 if g.team.find(g.team[n]) == n else 2)
	return Vector3(side * SPEED[i], 0.08, z)
func build():
	hide()
	switches = []; gates = 0; in_motion = false
	if not on: return

	var a = g.arena
	var edge = EDGE[g.maps25.current]
	var width = g.maps25.map.h
	for s in [-1, 1]:
		var x = s * edge
		var c = "40dacf" if s < 0 else "f99755"
		a.wall(Vector3(x, 10, 0), Vector3(0.25, 32, width * 2))
		for y in [0.24, 1.1, 2.94, 5.65]:
			var strip = a.block(a, Vector3(x, y, 0), Vector3(0.16, 0.075, width * 2), c)
			strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for z in range(-int(width), int(width) + 1, 10):
			var pole = a.block(a, Vector3(x, 2.81, z), Vector3(0.17, 5.72, 0.17), c)
			pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if z % 20 == 0:
				a.sign3("LÍMITE   /   02", Vector3(x - .21 * s, 2.21, z), -s * PI * 0.5, 0.006, c)
				a.get_child(-1).visibility_range_end = 23.0
	for x in [-edge, edge]:
		for y in range(-int(width), int(width) + 1):
			var cell = Vector2i(x, y)
			if a.red.is_in_boundsv(cell): a.red.set_point_solid(cell, true)
func partner(n):
	var fallback = null
	for p in g.peers.values():
		if p.slot == n or g.team[p.slot] != g.team[n]: continue
		if not g.sala.active: return p
		if fallback == null: fallback = p
		if p.dead <= 0 and d.main[p.slot] == 0: return p
	return fallback
func reset():
	g.sector.reset()
	change(0, true)
	if d.round_id == 1:
		g.balance.clear(g.war.cup <= 0)
		money = g.fill01(3200 if g.golpe.on else 950)
		carry = g.fill01(0)
		kit = g.fill01(0)
		armor = g.fill01(0)
		objects = g.fill01(0)
		assists = g.fill01(0)
		comeback = g.fill01(0)
		kills = g.fill01(0)
		bonus = g.fill01(0)
		loss = [0, 0]
		deficit = [0, 0]
		vs = []
		for n in g.seats(): vs.append(g.fill01(0))
		if g.war.cup <= 0: init_series()
	floor_guns = []
	paid = g.fill01(0)
	escrow = carry.duplicate()
	last_alive = [-1, -1]
	for id in g.peers:
		var p = g.peers[id]
		set_gun(p, carry[p.slot])
		if id < 0:
			var funds = money[p.slot]
			if carry[p.slot] == 0:
				for weapon in [1, 3, 2, 8]:
					if funds >= PRICE[weapon]:
						purchase(id, p, weapon)
						break
			if g.team[p.slot] != d.attack and not kit[p.slot]: order(id, KIT)
			if not armor[p.slot]: order(id, VEST)
	g.liga.new_round()
func set_gun(p, w):
	d.main[p.slot] = w
	p.weapon = w
	p.unlock = 1 | (1 << w)
	p.load = 0.0
	p.heat = 0.0
	p.trigger_window = 0.0
func say(id, msg):
	if id > 0: g.inform(id, msg)
func purchase(id, p, w):
	var n = p.slot
	if w < 0 or w >= PRICE.size(): return

	var pick = escrow[n] if w == 0 else w
	var cost = 0 if pick == escrow[n] else PRICE[pick]
	var funds = money[n] + paid[n]
	if funds < cost:
		say(id, "Faltan $%d para %s" % [cost - funds, EQUIP[w]])
		return
	money[n] = funds - cost
	paid[n] = cost
	set_gun(p, pick)
func order(id, k):
	if not on or not g.peers.has(id): return false
	var p = g.peers[id]
	var n = p.slot
	if g.golpe.on and (k == KIT or g.golpe.intercept(id, p, k)): return true
	if k == LOOT:
		if d.is_live() and p.dead <= 0: loot(id, p)
		return true
	if d.phase != d.PREVIA or p.dead > 0: return k >= BUY and k <= LOOT
	if k >= BUY and k < BUY + PRICE.size():
		purchase(id, p, k - BUY)
		return true
	if k == GIFT:
		var mate = partner(n)
		if not mate or d.main[mate.slot] != 0 or escrow[mate.slot] != 0:
			say(id, "Solo puedes regalar a un aliado que lleva pistola")
		elif money[n] < 1600: say(id, "El regalo cuesta $1600")
		else:
			money[n] -= 1600
			escrow[mate.slot] = 3
			set_gun(mate, 3)
			say(id, "Subfusil para " + g.NAMES[mate.slot])
			for peer in g.peers:
				if g.peers[peer] == mate: say(peer, g.NAMES[n] + " te regaló un subfusil")
		return true
	if k == KIT or k == VEST:
		var cost = 400 if k == KIT else 550
		if k == KIT and g.team[n] == d.attack: say(id, "El kit solo se compra al defender")
		elif (k == KIT and kit[n] > 0) or (k == VEST and armor[n] > 0): say(id, "Ya lo tienes equipado")
		elif money[n] < cost: say(id, "Faltan $%d" % (cost - money[n]))
		else:
			money[n] -= cost
			if k == KIT: kit[n] = 1
			else: armor[n] = 35
		return true

	return k in [4, 5, 6, 70, 71, 72, 106, 107, 108, 109, 110]
func input(ev):
	if not on or not d.enabled or g.phase != 5 or g.ui.pause.visible: return false
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var idx = KEYS.find(ev.physical_keycode)
		if d.phase == d.PREVIA:
			if ev.keycode == KEY_MINUS or ev.physical_keycode == KEY_KP_SUBTRACT: idx = 10
			if idx >= 0: g.order(BUY + idx); return true
			if ev.physical_keycode in [KEY_H, KEY_J, KEY_K]:
				g.order(GIFT + [KEY_H, KEY_J, KEY_K].find(ev.physical_keycode))
				return true
		elif d.is_live() and ev.physical_keycode == KEY_Q:
			g.order(LOOT)
			return true
	return false
func mitigate(n, amount):
	if not on or armor[n] <= 0: return amount
	var absorb = mini(armor[n], floori(amount * 0.42))
	armor[n] -= absorb
	return amount - absorb
func earn(n, reward):
	money[n] = mini(8000, money[n] + reward)
func objective(n):
	if g.sala.active: g.pulsa.award(n, 65)
	objects[n] += 1
	earn(n, 300)
func down(a, b):
	var n = a.slot
	var t = b.slot
	if d.main[t] > 0:
		var w = d.main[t]
		floor_guns.append([b.body.position, w, b.mags[w], b.stock[w]])
	kit[t] = 0
	armor[t] = 0
	if g.team[n] == g.team[t]: return
	kills[n] += 1
	vs[n][t] += 1
	g.balance.revenge(n, t)
	earn(n, 250)
	for who in g.squad.received[t]:
		var damage = g.squad.received[t][who]
		if who != n and g.team[who] == g.team[n] and damage[0] >= 15 and g.stage_time - damage[2] <= 8.0:
			assists[who] += 1
			earn(who, 150)
	var f = g.team[t]
	var alive = []
	var others = 0
	for o in g.peers.values():
		if o.slot == t or o.dead > 0 or o.hp <= 0: continue
		if g.team[o.slot] == f: alive.append(o.slot)
		else: others += 1
	if alive.size() == 1 and others == 2: last_alive[f] = alive[0]
func finish(f):
	var other = 1 - f
	deficit[other] = maxi(deficit[other], int(g.points[f] - g.points[other]))
	var lone = last_alive[f]
	loss[f] = 0
	loss[other] += 1
	for p in g.peers.values():
		var i = p.slot
		if i == lone and p.dead <= 0 and p.hp > 0: comeback[i] += 1
		carry[i] = d.main[i] if p.dead <= 0 and p.hp > 0 else 0
		if p.dead > 0 or p.hp <= 0: kit[i] = 0; armor[i] = 0
		bonus[i] = 2200 if g.team[i] == f else mini(2500, 1300 + 400 * (loss[other] - 1))
		earn(i, bonus[i])
		if d.phase == d.FINAL:
			if g.team[i] == f: g.war.totals[i] += 3
			series_stats[i][0] += objects[i]
			series_stats[i][1] += assists[i]
			series_stats[i][2] += comeback[i]
			series_stats[i][3] += kills[i]
	g.liga.finish(f)
func nearby(p):
	var nearest = -1
	var best = 2.3 * 2.3
	for i in floor_guns.size():
		var q = floor_guns[i][0]
		var dist = p.body.position.distance_squared_to(q)
		if dist < best and g.clear(q + Vector3.UP * 0.41, p.body.position + Vector3.UP * 0.82):
			nearest = i
			best = dist
	return nearest
func loot(id, p):
	if p.load > 0 or p.hold > 0 or p.act != 0: return
	var j = nearby(p)
	if j < 0: return
	var row = floor_guns.pop_at(j)
	var w = d.main[p.slot]
	if w > 0: floor_guns.append([p.body.position, w, p.mags[w], p.stock[w]])
	set_gun(p, row[1])
	p.mags[p.weapon] = row[2]
	p.stock[p.weapon] = row[3]
	p.delay = 0.34
	say(id, "Recogiste " + EQUIP[p.weapon])
func rank_value(n):
	var t = series_stats[n]
	return [g.war.totals[n], t[2], t[0], t[1], t[3]]
func ahead(a, b):
	var x = rank_value(a)
	var y = rank_value(b)
	for i in x.size():
		if x[i] != y[i]: return x[i] > y[i]
	return a < b
func podium():
	var seats = [0, 1, 2, 3]
	seats.sort_custom(ahead)
	return seats
func record(slot, won):
	if not on or vs.size() != g.seats() or g.war.measured: return
	var db = g.record23.career
	var key = g.record23.key
	var data = db.get_value(key, "rival297", { })
	for item in [["partidas", 1], ["victorias", int(won)], ["bajas", kills[slot]], ["apoyos", assists[slot]], ["objetivos", objects[slot]], ["gestas", comeback[slot]]]:
		data[item[0]] = int(data.get(item[0], 0)) + item[1]
	if won: data.remontada = maxi(int(data.get("remontada", 0)), deficit[g.team[slot]])
	if not data.has("socios"): data.socios = { }; data.rivales = { }; data.mapas = { }
	var map = g.maps25.NAMES[g.maps25.current]
	var mark = data.mapas.get(map, [0, 0])
	data.mapas[map] = [int(mark[0]) + int(won), int(mark[1]) + 1]
	for id in g.peers:
		var n = g.peers[id].slot
		if id <= 0 or n == slot: continue
		var foe = g.NAMES[n]
		if g.team[n] == g.team[slot]:
			if won: data.socios[foe] = int(data.socios.get(foe, 0)) + 1
		elif vs[n][slot] > 0: data.rivales[foe] = int(data.rivales.get(foe, 0)) + vs[n][slot]
	if g.war.cup == 2:
		data.copas = int(data.get("copas", 0)) + 1
		if rank_value(slot) == rank_value(podium()[0]): data.titulos = int(data.get("titulos", 0)) + 1
	db.set_value(key, "rival297", data)
	g.liga.save(slot, won)
	g.balance.save(slot)



var gates = 0
var switches = []
var cooldown = { }
var in_motion = false
func shutters():
	switches = []
	gates = 0
	cooldown = { }
	in_motion = false
	if not on: return
	var b = g.barriers292
	for i in b.walls.size():
		if not b.walls[i][2]: continue
		switches.append(i)
		var root = b.walls[i][0]
		for side in [-1, 1]:
			var frame = g.arena.block(g.arena, root.position + Vector3(0, 1.94, side * 1.17), Vector3(0.12, 3.86, 0.095), "e6aa53")
			frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.arena.sign3("P    /    PASO", root.position + Vector3(0.14 * side, 3.41, 0), side * PI * 0.5, 0.0033, "ffe0a3")
			g.arena.get_child(-1).visibility_range_end = 15.0
			g.arena.get_child(-1).double_sided = false
		g.arena.block(g.arena, root.position + Vector3.UP * 3.74, Vector3(0.22, 0.16, 2.48), "485660")
func barrier_index(p):
	if not on or not d.is_live() or p.dead > 0: return -1
	var b = g.barriers292
	for i in switches:
		var j = 3 * i
		if i >= b.walls.size() or b.hp[j] + b.hp[j + 1] + b.hp[j + 2] == 0: continue
		var target = b.walls[i][0].position
		target.y = 0.85
		var origin = p.body.position + Vector3.UP * 0.83
		if target.distance_squared_to(origin) > 8.4: continue
		var probe = g.trace_wall(origin, target)
		if probe and int(probe.collider.get_meta("tablon292", -9) / 3) != i: continue
		return i
	return -1
func toggle(id, p):
	var i = barrier_index(p)
	if i < 0: return false
	if cooldown.get(i, -1.0) > g.stage_time: return true
	var base = g.barriers292.walls[i][0].position
	for o in g.peers.values():
		var sep = o.body.position - base
		if o.dead <= 0 and absf(sep.x) < 0.86 and absf(sep.z) < 1.72 and o.body.position.y < 4.2:
			say(id, "Paso ocupado")
			return true
	cooldown[i] = g.stage_time + 1.55
	change(gates ^ (1 << i))
	for brain in d.roles.values(): brain.next = 0.0
	return true
func change(mask, resetting = false):
	if mask == gates and not resetting: return
	var b = g.barriers292
	for i in switches:
		if i >= b.walls.size(): continue
		if (mask ^ gates) & (1 << i) and not resetting: g.cue("steel", b.walls[i][0].position, -5)
		var j = 3 * i
		var intact = b.hp[j] + b.hp[j + 1] + b.hp[j + 2] > 0
		b.mark(i, not (mask & (1 << i)) and intact)
		if resetting: b.walls[i][0].position.y = 0.0
	gates = mask
	in_motion = not resetting
	if resetting: cooldown = { }
func step(dt):
	if not in_motion: return
	in_motion = false
	for i in switches:
		var root = g.barriers292.walls[i][0]
		var goal = 2.16 if gates & (1 << i) else 0.0
		root.position.y = move_toward(root.position.y, goal, dt * 5.9)
		if root.position.y != goal: in_motion = true
func dropped():

	for i in floor_guns.size():
		var entry = floor_guns[i]
		if pictures.size() <= i:
			var rack = Node3D.new()
			g.arena.add_child(rack)

			var marker = g.arena.block(rack, Vector3(0, 0.045, 0), Vector3(0.56, 0.028, 0.11), "fcbe53")
			marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var tag = Label3D.new()
			tag.position.y = 0.77
			tag.font_size = 44; tag.pixel_size = 0.005
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.modulate = Color("ffe2a5"); tag.visibility_range_end = 9.0
			rack.add_child(tag)
			pictures.append(rack)
		var model = pictures[i]
		model.position = entry[0]
		if model.get_meta("tipo297", -1) != entry[1]:
			if model.get_child_count() > 2:
				var old = model.get_child(2)
				model.remove_child(old)
				old.queue_free()
			var gun = preload("res://Arma.gd").new()
			model.add_child(gun)
			gun.mount(null, entry[1])
			gun.rotation.y = -PI * 0.5
			gun.position = Vector3(-gun.tip * 0.28, 0.38, 0)
			model.set_meta("tipo297", entry[1])
			model.get_child(1).text = "Q    ·    " + EQUIP[entry[1]]
		model.visible = d.is_live() and model.position.distance_squared_to(g.cam.position) < 676.0
		if model.visible: model.rotation.y = g.cam.rotation.y
	for j in range(floor_guns.size(), pictures.size()): pictures[j].hide()
