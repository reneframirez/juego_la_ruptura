extends Node

const PORT = 24587
const NICKS = ["Lince", "Nube", "Rayo", "Cobre", "Roca", "Faro", "Puma", "Huella", "Águila", "Delta"]
const LEVEL = ["Fácil", "Normal", "Difícil", "Élite"]
const MODES = ["Golpe y fuga", "Sabotaje", "Duelo por equipos", "Captura la bandera", "Carrera de armas"]
const SIDES = ["Equilibrados", "Amigos vs. bots", "Manual"]
var g
var squad = preload("res://Brigada01.gd").new()
var menu = preload("res://Panel01.gd").new()
var net = preload("res://Internet01.gd").new()
var active = false
var online = false
var waiting = false
var humans = []
var labels = { }
var styles = { }
var loadouts = { }
var local05 = false
var cap = 10
var bots = 3
var skill = 2
var balance = 0
var replace = true
var kind = 0
var map = 6
var sides = { }
var secret = ""
var invited = ""
var address = ""
var challenges = { }
var timeout = 0.0
var approved = false
var fail_text = ""
var last_result = ""
var hints = { }
var spawns = { }
var original_relay = true

var ticket = PackedByteArray()
var guest_keys = { }
var vacancies = { }
var tries = 0
var retrying = false
var serial_retry = 0
var seats_at_start = 0
func available():
	if local05: return false
	return can_join() or (g.phase == 5 and not g.busy and not vacancies.is_empty())
func cancel_retry():
	serial_retry += 1
	retrying = false
	tries = 0
	ticket = PackedByteArray()
func queue_retry(ip, pw, key, left):
	retrying = true
	var stamp = serial_retry
	menu.message("Conexión interrumpida. Reintentando…     /     Esc para cancelar")
	await get_tree().create_timer(1.5 if left == 2 else 3.0).timeout
	if stamp != serial_retry or active or g.mode != "menu" or not menu.root.visible: return
	retrying = false
	tries = left
	ticket = key
	join(ip, pw, true)
func swap_player(old, new):
	var n = g.roster[old]
	var p = g.peers[old]
	g.ack.erase(old)
	g.roster.erase(old)
	g.roster[new] = n
	g.peers.erase(old)
	g.peers[new] = p
	p.body.set_meta("player", new)
	p.dir = Vector2.ZERO
	p.shoot = false; p.jump = false; p.hold = 0.0; p.trigger_window = 0.0
	g.duel.roles.erase(old)
	if new < 0:
		g.war.skills[n] = skill
		g.duel.assign_ai(new, p)
	else:
		g.war.skills[n] = 0
	g.order_queue = g.order_queue.filter(func(row): return row[0] != old)
func recover(id):
	var key = guest_keys.get(id, "")
	if g.phase != 5 or g.busy or not vacancies.has(key):
		g.multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	var claim = vacancies[key]
	var n = claim[0]
	var bot = -100 - n
	if not g.peers.has(bot):
		g.multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	vacancies.erase(key)
	humans.append(id)
	labels[id] = claim[1]; styles[id] = g.suits291[n]; loadouts[id] = g.bench292.slots[n]
	sides[id] = g.team[n]
	swap_player(bot, id)
	g.NAMES[n] = labels[id]
	g.room01.rpc_id(id, [cap, bots, skill, balance, replace, kind, map, humans, labels, sides, "", online])
	g.roster23.rpc(g.NAMES, g.suits291, g.bench292.slots)
	g.enter.rpc_id(id, g.serial, 5, g.roster, g.team, g.victor, g.points, g.elimination, true, g.classic, g.maps25.codigo(), g.duel.flag.rules, false, g.war.config(), g.ecos.pack(), g.suits291, g.bench292.slots, false, false)
	g.announce(labels[id] + " ha vuelto a la partida")

var entered = { }
func permit_name(id):
	if entered.has(id): return false
	entered[id] = true
	return true
func setup(game):
	game.add_child(self)
	g = game
	menu.setup(self)
	net.s = self
func count_ai():
	return mini(bots, maxi(0, cap - humans.size()))
func total():
	return humans.size() + count_ai()
func seats_list():
	var out = humans.duplicate()
	for n in count_ai(): out.append(-1 - n)
	return out
func side(id, n):
	if balance == 1: return int(id < 0)
	if balance == 2: return sides.get(id, n % 2)
	return n % 2
func valid():
	if total() < 2 or humans.is_empty() or (not replace and humans.size() + bots > cap): return false
	var both = 0
	var n = 0
	for id in seats_list():
		both |= 1 << side(id, n)
		n += 1
	return both == 3 or kind == 4
func can_join():
	return g.phase < 0 and humans.size() < cap and (replace or humans.size() + bots < cap)
func change(k):
	if g.mode == "client" or waiting or g.phase >= 0: return
	if k == 2: balance = 2
	cap = clampi(cap, maxi(2, humans.size()), 10)
	bots = clampi(bots, 0, cap - 1 if replace else cap - humans.size())
	if balance != 2:
		sides.clear()
		for i in total():
			var id = seats_list()[i]
			sides[id] = side(id, i)
	refresh()
func toggle(n):
	if n < 0 or n >= total() or g.phase >= 0: return
	var id = seats_list()[n]
	if g.mode == "client":
		if id == g.local_id and balance == 2: g.prefer01.rpc_id(1)
		return
	if waiting: return
	var prev = side(id, n)
	if balance != 2:
		for i in total():
			var who = seats_list()[i]
			sides[who] = side(who, i)
	balance = 2
	sides[id] = 1 - prev
	refresh()
func refresh():
	menu.draw()
	if g.mode == "host" and humans.size() > 1 and g.phase < 0:
		var state = [cap, bots, skill, balance, replace, kind, map, humans, labels, sides, last_result, online]
		for id in humans:
			if id == 1 or not id in g.multiplayer.get_peers(): continue
			var remote = g.multiplayer.multiplayer_peer.get_peer(id)
			if remote and remote.get_state() == ENetPacketPeer.STATE_CONNECTED: g.room01.rpc_id(id, state)
func accept(row):
	if not active or g.mode != "client" or row.size() != 12: return
	if g.phase >= 0: back()
	cap = row[0]; bots = row[1]; skill = row[2]; balance = row[3]; replace = row[4]
	kind = row[5]; map = row[6]; humans = row[7]; labels = row[8]; sides = row[9]
	last_result = row[10]; online = row[11]
	waiting = false
	tries = 0
	g.roster = { }
	for i in humans.size(): g.roster[humans[i]] = i
	menu.draw()
func next_map61():
	return (map + 1) % g.maps25.NAMES.size()
func request61(next_map):
	if not active or g.mode != "host" or g.phase != 5 or g.duel.phase != g.duel.FINAL or g.pending or g.busy or g.ui.pause.visible: return
	call_deferred("continue61", next_map, g.serial)
func continue61(next_map, stamp):

	if stamp != g.serial or not active or g.mode != "host" or g.phase != 5 or g.busy or g.pending or g.duel.phase != g.duel.FINAL: return
	if not vacancies.is_empty() or not valid():
		lobby()
		return
	g.record23.complete()
	if next_map: map = next_map61()
	launch61()
func handle(ev):
	if menu.root and menu.root.visible:
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_ESCAPE:
			g.get_viewport().set_input_as_handled()
			menu.cancel()
		return true
	if not active: return false
	if g.phase == 5 and g.duel.phase == g.duel.FINAL and not g.ui.pause.visible and not g.busy and not g.pending:
		if ev is InputEventKey and ev.pressed and not ev.echo:
			var key = ev.keycode if ev.keycode != 0 else ev.physical_keycode
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_R, KEY_T]:
				g.get_viewport().set_input_as_handled()
				request61(key in [KEY_ENTER, KEY_KP_ENTER])
				return true
		if ev is InputEventMouseMotion or ev is InputEventMouseButton: return true
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_F6 and g.mode == "host" and g.phase == 5 and not g.busy and (g.duel.phase == g.duel.FINAL or g.ui.pause.visible):
		lobby()
		return true
	return false
func arm(pw, web):
	g.record23.remember()
	g.record23.new_game()
	secret = pw.strip_edges()
	active = true
	entered.clear()
	online = web
	waiting = true
	humans = []; labels = { }; styles = { }; loadouts = { }; hints = { }; spawns = { }
	g.phase = -1; g.local_id = 1; g.roster = { }
	g.war.cup = -1
	g.NAMES = g.fill01("")
	g.bench292.slots = g.fill01(g.bench292.valid_set([]))
	g.bench292.slots[0] = g.bench292.presets.duplicate()
	g.suits291 = g.fill01(0)
	g.locked = g.fill01(false); g.team = g.fill01(-1); g.roles = g.fill01(0)
	g.record23.new_game()
	g.arsenal.reset(true)
	g.grenades = g.fill01(1); g.pack_blade = g.fill01(0)
	g.duel.downs = g.fill01(0); g.duel.main = g.fill01(1)
	g.rival.on = false
	g.ui.menu.hide()
	menu.root.show()
	approved = false; fail_text = ""; last_result = ""
	original_relay = g.multiplayer.server_relay
	g.multiplayer.server_relay = false
	g.multiplayer.allow_object_decoding = false
	g.multiplayer.auth_callback = authenticate
	g.multiplayer.auth_timeout = 7.0
	g.multiplayer.peer_authenticating.connect(challenge)
	g.multiplayer.peer_authentication_failed.connect(rejected)
	timeout = 22.0
func host(pw, web, private05 = false):
	if not active: cancel_retry()
	if active or g.mode != "menu": return
	if web and pw.strip_edges().length() < 8:
		menu.message("Para Internet, crea una clave de 8 caracteres o más.")
		return
	local05 = private05
	arm(pw, web)
	g.mode = "host"
	humans = [1]
	labels[1] = g.record23.title(g.record23.nick.text, g.record23.clan.text, 0)
	styles[1] = g.central291.palette
	loadouts[1] = g.bench292.presets.duplicate()
	address = "127.0.0.1"
	for ip in IP.get_local_addresses():
		if "." in ip and not ":" in ip and (ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("172.")):
			address = ip
			break
	if web:
		menu.draw()
		net.begin(true, "")
	else: start_host()
func start_host():
	var peer = ENetMultiplayerPeer.new()
	if local05: peer.set_bind_ip("127.0.0.1")
	if peer.create_server(0 if local05 else PORT, 9) != OK:
		failed("El puerto UDP 24587 está ocupado. Cierra la otra sala y vuelve a intentar.")
		return
	g.multiplayer.multiplayer_peer = peer
	waiting = false
	rebuild()
	refresh()
func join(target, pw, resuming = false):
	var loc = target.strip_edges()
	if active: return
	var web = loc.begins_with("LR-")
	if not web and not loc.is_valid_ip_address():
		menu.message("Escribe una IP o pega el código completo LR- de la sala.")
		return
	if web and (not net.valid_code(loc.substr(3)) or pw.strip_edges().length() < 8):
		menu.message("Revisa el código LR- y la clave de al menos 8 caracteres.")
		return
	if not resuming:
		cancel_retry()
		ticket = Crypto.new().generate_random_bytes(24)
	arm(pw, web)
	invited = loc
	g.mode = "connecting"
	menu.draw()
	if web: net.begin(false, loc.substr(3))
	else: dial(loc, PORT, 0)
func dial(ip, port, local):
	var peer = ENetMultiplayerPeer.new()
	if peer.create_client(ip, port, 0, 0, 0, local) != OK:
		failed("El puerto está ocupado o la dirección es incorrecta.")
		return
	timeout = 14.0
	g.multiplayer.multiplayer_peer = peer
	menu.message("Conectando con el anfitrión…")
func challenge(id):
	if g.mode != "host": return
	if not available():
		g.multiplayer.send_auth(id, "LLENA".to_utf8_buffer())
		return
	var nonce = Crypto.new().generate_random_bytes(24)
	challenges[id] = nonce
	g.multiplayer.send_auth(id, nonce)
func proof(data, role):
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256, ("LR12-E1|" + secret).to_utf8_buffer(), role.to_utf8_buffer() + data)
func authenticate(id, data):
	if g.mode == "host":
		if data.size() != 56 or not challenges.has(id): return
		var pair = challenges[id] + data.slice(0, 24)
		challenges.erase(id)
		if not available() or not Crypto.new().constant_time_compare(proof(pair, "guest"), data.slice(24)):
			g.multiplayer.send_auth(id, "CLAVE".to_utf8_buffer())
			return
		var key = data.slice(0, 24).hex_encode()
		if g.phase >= 0 and not vacancies.has(key):
			g.multiplayer.send_auth(id, "LLENA".to_utf8_buffer())
			return
		guest_keys[id] = key
		g.multiplayer.send_auth(id, proof(pair, "host"))
		g.multiplayer.complete_auth(id)
	elif g.mode == "connecting" and id == 1:
		if data.size() == 24:
			var nonce = ticket
			challenges[1] = data + nonce
			g.multiplayer.send_auth(1, nonce + proof(challenges[1], "guest"))
		elif data.size() == 32 and challenges.has(1) and Crypto.new().constant_time_compare(data, proof(challenges[1], "host")):
			approved = true
			g.multiplayer.complete_auth(1)
		else:
			fail_text = "Sala llena o en partida." if data == "LLENA".to_utf8_buffer() else "Clave incorrecta o edición distinta. Usen 0.8."
			call_deferred("failed", fail_text)
func rejected(id):
	challenges.erase(id)
	guest_keys.erase(id)
	if active and g.mode == "connecting": call_deferred("failed", "No se pudo validar la sala. Revisa la clave y la conexión.")
func failed(msg = ""):
	if not active: return
	var why = fail_text if fail_text != "" else (msg if msg != "" else "Se perdió la conexión. Revisa la IP, el código y la clave de la sala.")
	var left = 2 if g.mode == "client" and not waiting else tries - 1
	var retry = left > 0 and ticket.size() == 24 and invited != "" and msg != "Cancelado"
	var target = invited
	var pass01 = secret
	var key = ticket
	if g.phase >= 0: back()
	stop()
	g.ui.menu.show()
	menu.open()
	menu.message(why)
	if retry: queue_retry(target, pass01, key, left)
func stop():
	if not active: return
	active = false
	local05 = false
	cancel_retry()
	vacancies.clear(); guest_keys.clear()
	waiting = false
	net.close()
	secret = ""; invited = ""; challenges.clear()
	g.mode = "menu"
	var mp = g.multiplayer
	mp.auth_callback = Callable()
	if mp.peer_authenticating.is_connected(challenge): mp.peer_authenticating.disconnect(challenge)
	if mp.peer_authentication_failed.is_connected(rejected): mp.peer_authentication_failed.disconnect(rejected)
	if mp.multiplayer_peer: mp.multiplayer_peer.close()
	mp.multiplayer_peer = OfflineMultiplayerPeer.new()
	mp.server_relay = original_relay
	g.team = [-1, -1, -1, -1]; g.roles = [0, 0, 0, 0]; g.locked = [false, false, false, false]
	g.suits291 = [g.central291.palette, 1, 2, 3]
	g.bench292.slots = g.fill01(g.bench292.valid_set([]))
	g.bench292.slots[0] = g.bench292.presets.duplicate()
	g.roster = { }; g.local_id = 1; g.slot = 0; g.phase = -1
	g.record23.new_game()
	g.record23.remember()
	g.war.skills = [0, 2, 2, 2]; g.war.expected = 4; g.war.cup = -1
	g.war.totals = g.fill01(0)
	g.duel.downs = g.fill01(0); g.duel.main = [1, 1, 3, 1]
	g.pack_blade = g.fill01(0); g.grenades = g.fill01(2)
	g.arsenal.reset(true)
	g.settings.clear()
	g.duel.enabled = false; g.rival.on = false; g.golpe.configure(false); g.liga.fast = false
	g.duel.flag.rules = 0
	g.ui.menu.show()
	menu.again.hide()
	menu.table.hide()
	g.ui.tab.modulate.a = 1.0
	menu.pw.clear()
	menu.create_pw.clear()
	g.ui.waiting(false)
	menu.root.hide()
	humans.clear()
func step(dt):
	if online: net.update(dt)
	if active and waiting:
		timeout -= dt
		if timeout <= 0.0: failed("La sala no respondió. Revisa la red o prueba por IP.")
func rate():
	if humans.size() >= 7 or (online and humans.size() > 4): return 4
	return 3
func arrive(id):
	if g.mode != "host": return
	if g.phase >= 0:
		recover(id)
		return
	if not can_join():
		g.multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	humans.append(id)
	labels[id] = "Jugador " + str(humans.size())
	styles[id] = 0; loadouts[id] = g.bench292.valid_set([])
	rebuild()
	refresh()
func note_name(id, name01):
	if not id in humans: return
	if name01 in labels.values(): name01 = name01.left(13) + " · " + str(g.roster[id] + 1)
	g.NAMES[g.roster[id]] = name01
	labels[id] = name01
	var n = g.roster[id]
	styles[id] = g.suits291[n]; loadouts[id] = g.bench292.slots[n]
	refresh()
func depart(id):
	if g.mode != "host" or not id in humans: return
	var label = labels.get(id, "Jugador")
	var key = guest_keys.get(id, "")
	guest_keys.erase(id)
	humans.erase(id)
	entered.erase(id)
	labels.erase(id); styles.erase(id); loadouts.erase(id); sides.erase(id)
	if g.phase == 5 and not g.busy and g.peers.has(id) and key != "":
		var n = g.roster[id]
		vacancies[key] = [n, label]
		swap_player(id, -100 - n)
		g.NAMES[n] = "IA · " + label.left(11)
		g.roster23.rpc(g.NAMES, g.suits291, g.bench292.slots)
		g.announce("Un bot cubre a " + label + " hasta que vuelva")
	elif g.phase >= 0:
		lobby("Se perdió una conexión durante la carga. Vuelve a iniciar el mapa.")
	else:
		rebuild()
		call_deferred("refresh_if_open")
func refresh_if_open():
	if active and g.phase < 0: refresh()
func rebuild():
	g.roster = { }
	for n in humans.size():
		var id = humans[n]
		g.roster[id] = n
		g.NAMES[n] = labels[id]
		g.suits291[n] = styles[id]
		g.bench292.slots[n] = loadouts[id]
func start():
	if g.mode != "host" or waiting or g.phase >= 0 or not valid(): return
	launch61()
func launch61():
	rebuild()
	g.war.prepare([0, 0, 4, 1, 7][kind])
	if kind == 4: g.carrera.empezar(true)
	g.war.skills = g.fill01(0)
	g.war.totals = g.fill01(0)
	g.team = g.fill01(-1)
	for n in total():
		var id = seats_list()[n]
		g.team[n] = side(id, n)
		if id < 0:
			g.war.skills[n] = skill
			g.NAMES[n] = "Bot · " + NICKS[-id - 1]
			g.suits291[n] = n % 4; g.bench292.slots[n] = g.bench292.valid_set([])
	g.rival.on = kind in [0, 1]
	g.war.health = 150
	g.war.power = 1.0
	g.war.duration = 360 if kind in [3, 4] else 180
	g.war.capture_goal = 3 if kind == 3 else 1
	g.golpe.configure(kind == 0)
	g.liga.fast = kind in [0, 1]
	g.maps25.use(map)
	g.duel.enabled = true; g.duel.story = false; g.duel.flag.rules = int(kind == 3)
	g.roster23.rpc(g.NAMES, g.suits291, g.bench292.slots)
	g.duel.begin()
func play():
	map = g.maps25.current
	g.ui.tab.hide()
	g.ui.plano.hide()
	menu.actions61.hide()
	squad.reset(g)
	seats_at_start = g.roster.size()
	waiting = false
	menu.root.hide()
	menu.table.hide()
	menu.cool = 0.0
	spawns.clear()
	g.ui.menu.hide()
	g.arsenal.reset(true)
	g.squad.reset()
	g.balance.clear(true)
	for prop in ["money", "paid", "carry", "escrow", "kit", "armor", "objects", "assists", "comeback", "kills", "bonus"]:
		g.rival.set(prop, g.fill01(0))
	for prop in ["rounds", "titles", "xp", "series"]: g.liga.set(prop, g.fill01(0))
	g.golpe.baton = g.fill01(0)
	g.duel.used = g.fill01(false)
func back():
	g.serial += 1
	g.phase = -1; g.pending = false; g.busy = false; g.ack.clear()
	g.reset_world()
	g.ui.pause.hide(); g.ui.loadbox.hide(); g.ui.hud.hide(); g.ui.page.hide(); g.ui.menu.hide()
	g.ui.plano.hide(); g.quality.root_panel.hide()
	g.ui.tab.hide()
	menu.table.hide()
	g.ui.tab.modulate.a = 1.0
	g.order_queue.clear()
	g.duel.enabled = false; g.rival.on = false; g.golpe.configure(false); g.liga.fast = false
	g.duel.timer_box.hide(); g.duel.bar.hide()
	g.slot = 0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu.root.show()
func lobby(why = ""):
	if g.mode != "host": return
	last_result = why
	if g.duel.phase == g.duel.FINAL and why == "" and g.peers.has(g.local_id):
		g.record23.complete()
		var marks = g.duel.flag.scores() if kind == 3 else g.points
		last_result = "Último mapa   /   %s     ·     Arca %d  –  %d Ruptura" % [g.maps25.NAMES[map], int(marks[0]), int(marks[1])]
		if kind == 4: last_result = "Último mapa   /   %s     ·     Ganó %s" % [g.maps25.NAMES[map], g.NAMES[g.war.winner] if g.war.winner >= 0 else "nadie"]
	vacancies.clear()
	back()
	rebuild()
	refresh()
func home(n):
	if g.carrera.on: return g.carrera.inicio(n)
	if not spawns.is_empty(): return spawns.get(n, Vector3.ZERO)
	for k in (seats_at_start if seats_at_start > 0 else total()):
		var f = g.team[k]
		var rank = 0
		for i in k:
			if g.team[i] == f: rank += 1
		var base = g.rival.home(k) if kind in [0, 1] else Vector3(g.maps25.map.spawn * (-1 if f == 0 else 1), 0.08, 0.0)
		var z0 = g.rival.SIDE[map] if kind in [0, 1] else 0
		var first = Vector3(base.x, 0, z0 + (1 if f == 0 else -1) * [2, -2, 0, 4, -4, 6, -6, 8, -8, 10][rank])
		var pick = first
		for j in 60:
			var q = g.arena.free_place(first + Vector3((1 if f == 0 else -1) * (j % 6), 0, 2.0 * int(j / 6) * (-1 if j % 2 else 1))) - Vector3.UP * 0.98
			var free = true
			for other in spawns.values():
				if q.distance_squared_to(other) < 2.0: free = false; break
			if free: pick = q; break
		spawns[k] = pick
	return spawns[n]
