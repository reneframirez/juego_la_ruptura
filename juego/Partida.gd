extends Node3D
const PORT = 24584
const COLORS = ["65d7fa", "ff993e", "85e3aa", "e6a6ff"]
var NAMES = ["Cielo", "Ámbar", "Menta", "Lila"]
const SPAWNS = [Vector3(-2.7, 0.06, 17), Vector3(-2.7, 0.06, -17), Vector3(2.7, 0.06, 17), Vector3(2.7, 0.06, -17)]
const TARGETS = [Vector3(-2.7, 1.55, 9), Vector3(2.2, 1.6, 8), Vector3(-8, 1.85, 12), Vector3(6, 1.65, -4), Vector3(-5, 1.7, -11), Vector3(13, 1.65, 4)]
var ui = preload("res://Panel.gd").new()
var arena
var cam
var gun
var mode = "menu"
var peers = { }
var targets = []
var yaw = 0.0
var pitch = 0.0
var local_id = 1
var connect_time = 0.0
var tick = 0
var flash = 0.0
var news = ""
var news_time = 0.0
var elapsed = 0.0
var finished = 0.0
var result = ""
var ips = ""
var sound = { }
var jump = false
var fire = false
var reload_now = false
var runner
var debug_test = ""
var last_seq = -1

func _ready():
	multiplayer.server_relay = false
	add_child(ui)
	ui.setup(self)
	multiplayer.peer_connected.connect(on_peer)
	multiplayer.peer_disconnected.connect(on_leave)
	multiplayer.connected_to_server.connect(connected)
	multiplayer.connection_failed.connect(failure)
	multiplayer.server_disconnected.connect(failure)
	sound.shot = tone(0.18, 160, true)
	sound.hit = tone(0.11, 880, false)
	sound.reload = tone(0.13, 370, false)
	var args = OS.get_cmdline_user_args()
	if args.size() > 0 and args[0].begins_with("test-"):
		debug_test = args[0]
		runner = preload("res://Prueba.gd").new()
		add_child(runner)
		runner.call_deferred("start", self, debug_test)

func tone(seconds, freq, noise):
	var pcm = PackedByteArray()
	var count = int(seconds * 22050)
	pcm.resize(count * 2)
	for i in count:
		var t = float(i) / count
		var v = sin(TAU * freq * i / 22050 * (1 - .4 * t))
		if noise:
			v = 0.65 * randf_range(-1, 1) + 0.35 * v
		pcm.encode_s16(i * 2, int(v * pow(1 - t, 4) * 21500))
	var clip = AudioStreamWAV.new()
	clip.mix_rate = 22050
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = pcm
	return clip

func play(key, vol = -8):
	var p = AudioStreamPlayer.new()
	p.stream = sound[key]
	p.volume_db = vol
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11:
			var win = get_window()
			win.mode = Window.MODE_FULLSCREEN if win.mode == Window.MODE_WINDOWED else Window.MODE_WINDOWED
		if event.keycode == KEY_ESCAPE:
			if mode == "connecting":
				leave()
			elif ui.hud.visible:
				if ui.pause.visible:
					resume()
				else:
					ui.pause.show()
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not ui.hud.visible or ui.pause.visible:
		return
	if event is InputEventMouseMotion:
		yaw = wrapf(yaw - event.relative.x * 0.0025, -PI, PI)
		pitch = clampf(pitch - event.relative.y * 0.0025, -1.43, 1.43)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		fire = true
	if event is InputEventKey and event.pressed and not event.echo:
		jump = jump or event.physical_keycode == KEY_SPACE
		reload_now = reload_now or event.physical_keycode == KEY_R

func resume():
	ui.pause.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func leave():
	mode = "menu"
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	peers.clear()
	targets.clear()
	if is_instance_valid(arena):
		arena.queue_free()
	arena = null
	ui.menu.show()
	ui.waiting(false)
	ui.hud.hide()
	ui.pause.hide()
	ui.status.text = "Conéctense a la misma red de la casa."
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func failure():
	if mode in ["connecting", "client"]:
		leave()
		ui.status.text = "Sin conexión. Revisa la IP, la red y que el anfitrión siga en la partida."

func setup_world():
	arena = preload("res://Valle.gd").new()
	add_child(arena)
	arena.build()
	cam = Camera3D.new()
	cam.near = 0.035
	cam.fov = 73
	arena.add_child(cam)
	gun = arena.pistol(cam)
	local_id = multiplayer.get_unique_id()
	ui.menu.hide()
	ui.hud.show()
	ui.damage.color.a = 0
	ui.aim.modulate = Color.WHITE
	resume()
	elapsed = 0
	finished = 0
	news_time = 0
	flash = 0
	last_seq = -1
	result = ""
	tick = 0
	yaw = 0
	pitch = 0
	fire = false
	jump = false
	reload_now = false

func start_solo():
	if mode != "menu": return
	mode = "solo"
	setup_world()
	spawn(1, 0)
	for p in TARGETS:
		targets.append(arena.target(p))
	tell("Encuentra y derriba los 6 blancos", 2.6)

func start_host():
	if mode != "menu": return
	var peer = ENetMultiplayerPeer.new()
	if peer.create_server(PORT, 3) != OK:
		ui.status.text = "No se pudo crear la sala. Cierra otra partida abierta y vuelve a intentar."
		return
	multiplayer.multiplayer_peer = peer
	mode = "host"
	setup_world()
	spawn(1, 0)
	var addresses = []
	for ip in IP.get_local_addresses():
		if ip.contains(":"): continue
		if ip.begins_with("10.") or ip.begins_with("192.168.") or ip.begins_with("100.") or (ip.begins_with("172.") and int(ip.get_slice(".", 1)) in range(16, 32)):
			addresses.append(ip)
	ips = "  /  ".join(addresses.slice(0, 3)) if addresses else "Consulta la IPv4 de tu red"
	tell("Sala creada   •   Comparte tu IP", 3)

func join():
	if mode != "menu": return
	var ip = ui.address.text.strip_edges()
	if not ip.is_valid_ip_address() or ip.contains(":"):
		ui.status.text = "Escribe la IPv4 que muestra el anfitrión. Por ejemplo, 192.168.1.20."
		return
	var peer = ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT) != OK:
		ui.status.text = "No se pudo iniciar la conexión."
		return
	mode = "connecting"
	ui.status.text = "Conectando…   Esc para cancelar."
	ui.waiting(true)
	connect_time = 9.0
	multiplayer.multiplayer_peer = peer

func connected():
	if mode == "connecting":
		mode = "client"
		setup_world()
		tell("Conexión establecida", 1.2)

func on_peer(id):
	if mode != "host": return
	var taken = []
	for p in peers.values():
		taken.append(p.slot)
	for n in 4:
		if not n in taken:
			spawn(id, n)
			tell(NAMES[n] + " se unió", 2)
			return

func on_leave(id):
	if peers.has(id):
		peers[id].body.queue_free()
		peers.erase(id)

func spawn(id, slot):
	var b = CharacterBody3D.new()
	arena.add_child(b)
	b.position = SPAWNS[slot % 4]
	var hitbox = CollisionShape3D.new()
	hitbox.shape = CapsuleShape3D.new()
	hitbox.shape.radius = 0.39
	hitbox.shape.height = 1.86
	hitbox.position.y = 0.93
	b.add_child(hitbox)
	b.set_meta("player", id)
	var model = arena.avatar(b, COLORS[slot % 4])
	model.visible = id != local_id
	var tag = Label3D.new()
	tag.text = NAMES[slot]
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate = Color(COLORS[slot % 4])
	tag.font_size = 48
	tag.pixel_size = 0.006
	tag.position.y = 2.13
	model.add_child(tag)
	var angle = PI if slot % 2 else 0.0
	peers[id] = { "body": b, "model": model, "slot": slot, "hp": 100, "ammo": 12, "kills": 0, "dead": 0.0, "load": 0.0, "delay": 0.0, "dir": Vector2.ZERO, "yaw": angle, "pitch": 0.0, "jump": false, "shoot": false, "reload": false, "sprint": false, "age": 0.0, "dest": b.position }
	if id == local_id:
		yaw = angle
		cam.position = b.position + Vector3.UP * 1.55

func tell(msg, secs):
	news = msg
	news_time = secs

func take_input(id, dir, az, el, run, j, shot, refill):
	if not peers.has(id) or not dir.is_finite() or not is_finite(az) or not is_finite(el): return
	var p = peers[id]
	p.age = 0.0
	p.dir = dir.limit_length(1)
	p.yaw = wrapf(az, -PI, PI)
	p.pitch = clampf(el, -1.43, 1.43)
	p.sprint = run
	p.jump = p.jump or j
	p.shoot = p.shoot or shot
	p.reload = p.reload or refill

@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func command(dir: Vector2, az: float, el: float, run: bool):
	if mode == "host":
		take_input(multiplayer.get_remote_sender_id(), dir, az, el, run, false, false, false)

@rpc("any_peer", "call_remote", "reliable", 2)
func action(j: bool, shot: bool, refill: bool, az: float, el: float):
	var id = multiplayer.get_remote_sender_id()
	if mode == "host" and peers.has(id):
		var p = peers[id]
		take_input(id, p.dir, az, el, p.sprint, j, shot, refill)

func _physics_process(dt):
	if mode == "connecting":
		connect_time -= dt
		if connect_time <= 0: failure()
		return
	if mode == "menu" or (mode == "solo" and ui.pause.visible): return
	tick += 1
	var dir = Vector2.ZERO
	var run = false
	if not ui.pause.visible:
		dir = Vector2(int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)), int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W)))
		run = Input.is_key_pressed(KEY_SHIFT)
	if mode == "client":
		if peers.has(local_id):
			if tick % 2 == 0: command.rpc_id(1, dir, yaw, pitch, run)
			if jump or fire or reload_now: action.rpc_id(1, jump, fire, reload_now, yaw, pitch)
	else:
		take_input(1, dir, yaw, pitch, run, jump, fire, reload_now)
		if finished > 0:
			finished -= dt
			if finished <= 0: restart()
		else:
			elapsed += dt
			for id in peers:
				if finished > 0: break
				simulate(id, peers[id], dt)
		if mode == "host" and tick % 2 == 0 and peers.size() > 1:
			var data = { }
			for id in peers:
				var p = peers[id]
				data[id] = [p.slot, p.body.position, p.yaw, p.hp, p.ammo, p.kills, p.dead, p.load]
			state.rpc(tick, data, finished, result)
	jump = false
	fire = false
	reload_now = false

@rpc("authority", "call_remote", "unreliable_ordered", 3)
func state(seq: int, data: Dictionary, fin: float, winner: String):
	if mode != "client" or seq <= last_seq: return
	last_seq = seq
	finished = fin
	result = winner
	for id in peers.keys():
		if not data.has(id): on_leave(id)
	for id in data:
		var d = data[id]
		if not peers.has(id): spawn(id, d[0])
		var p = peers[id]
		if id == local_id and d[3] < p.hp: ui.damage.color.a = 0.35
		if id == local_id and ((p.dead > 0 and d[6] <= 0) or (p.kills > 0 and d[5] == 0)):
			yaw = PI if p.slot % 2 else 0.0
			pitch = 0.0
		p.dest = d[1]
		p.yaw = d[2]
		p.hp = d[3]
		p.ammo = d[4]
		p.kills = d[5]
		p.dead = d[6]
		p.load = d[7]
		p.model.visible = id != local_id and p.dead <= 0
		p.model.rotation.y = p.yaw

func simulate(id, p, dt):
	var b = p.body
	if p.dead > 0:
		p.dead -= dt
		p.jump = false
		p.shoot = false
		p.reload = false
		if p.dead <= 0: revive(id, p)
		return
	p.age += dt
	if p.age > 0.35: p.dir = Vector2.ZERO
	var v = Vector3(p.dir.x, 0, p.dir.y).rotated(Vector3.UP, p.yaw) * (7.8 if p.sprint else 5.2)
	b.velocity.x = v.x
	b.velocity.z = v.z
	b.velocity.y -= 20 * dt
	if p.jump and b.is_on_floor(): b.velocity.y = 6.1
	b.move_and_slide()
	p.model.rotation.y = p.yaw
	p.delay -= dt
	if p.load > 0:
		p.load -= dt
		if p.load <= 0: p.ammo = 12
	elif p.reload and p.ammo < 12:
		p.load = 1.15
		if id == local_id: play("reload")
	elif p.shoot and p.delay <= 0:
		if p.ammo > 0: shoot(id, p)
		else: p.load = 1.15
	p.jump = false
	p.shoot = false
	p.reload = false

func revive(id, p):
	p.hp = 100
	p.dead = 0
	p.load = 0
	p.delay = 0
	p.ammo = 12
	p.body.velocity = Vector3.ZERO
	p.body.position = SPAWNS[p.slot]
	p.body.collision_layer = 1
	p.model.visible = id != local_id
	p.jump = false
	p.shoot = false
	p.reload = false
	if id == local_id:
		yaw = PI if p.slot % 2 else 0.0
		pitch = 0.0

func restart():
	if mode == "solo":
		for p in TARGETS: targets.append(arena.target(p))
		yaw = 0
		pitch = 0
	for id in peers:
		revive(id, peers[id])
		peers[id].kills = 0
	finished = 0
	elapsed = 0
	result = ""

func shoot(id, p):
	p.delay = 0.21
	p.ammo -= 1
	var origin = p.body.position + Vector3.UP * 1.55
	var dir = Vector3.FORWARD.rotated(Vector3.RIGHT, p.pitch).rotated(Vector3.UP, p.yaw)
	var query = PhysicsRayQueryParameters3D.create(origin, origin + dir * 95, 1, [p.body.get_rid()])
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	var good = false
	var point = origin + dir * 95
	if not hit.is_empty():
		point = hit.position
		var b = hit.collider
		if b in targets:
			good = true
			targets.erase(b)
			b.collision_layer = 0
			b.queue_free()
			if targets.is_empty():
				result = "6 de 6   •   %.1f s" % elapsed
				finished = 5
		elif b.has_meta("player"):
			var victim = b.get_meta("player")
			if peers.has(victim) and peers[victim].dead <= 0:
				good = true
				var other = peers[victim]
				other.hp -= 25
				if victim == local_id: ui.damage.color.a = 0.35
				if other.hp <= 0:
					other.dead = 3.0
					other.body.collision_layer = 0
					other.model.hide()
					p.kills += 1
					if p.kills >= 5:
						result = "Victoria de " + NAMES[p.slot]
						finished = 6
	effect(id, point, good)
	if mode == "host" and peers.size() > 1: effect.rpc(id, point, good)

@rpc("authority", "call_remote", "unreliable", 4)
func effect(id: int, point: Vector3, good: bool):
	if not is_instance_valid(arena): return
	play("shot", -6 if id == local_id else -15)
	if id == local_id:
		flash = 0.13
		if good:
			play("hit")
			ui.aim.modulate = Color("52ffbf")
	if cam.position.distance_to(point) < 65:
		var spark = arena.block(arena, point, Vector3.ONE * 0.13, "ffce65")
		var tween = spark.create_tween()
		tween.tween_property(spark, "scale", Vector3.ZERO, 0.16)
		tween.tween_callback(spark.queue_free)

func _process(dt):
	if not ui.hud.visible or not peers.has(local_id): return
	if mode == "client":
		for other in peers.values():
			var b = other.body
			b.position = other.dest if b.position.distance_to(other.dest) > 2 else b.position.lerp(other.dest, 1 - exp(-28 * dt))
	var p = peers[local_id]
	flash = maxf(0, flash - dt)
	if flash <= 0: ui.aim.modulate = Color.WHITE
	cam.position = p.body.position + Vector3.UP * 1.55
	cam.rotation = Vector3(pitch, yaw, 0)
	gun.position = Vector3(0.224, -.205 + sin(elapsed * 2) * 0.003, -.5 + flash * 0.37)
	gun.rotation.x = flash * 1.9
	gun.visible = p.dead <= 0
	news_time -= dt
	ui.damage.color.a = maxf(0, ui.damage.color.a - dt * 0.95)
	ui.hp.text = str(p.hp)
	ui.ammo.text = "Recargando" if p.load > 0 else ("R  Recargar" if p.ammo == 0 else "%02d" % p.ammo)
	ui.notice.text = news if news_time > 0 else ""
	if p.dead > 0: ui.notice.text = "Reapareces en %d" % ceili(p.dead)
	if finished > 0: ui.notice.text = result + "\nNueva ronda en %d" % ceili(finished)
	ui.net.text = ""
	if mode == "solo":
		ui.title.text = "VALLE GRIS    /    PRÁCTICA"
		ui.score.text = "%d / 6 blancos     %.1f s" % [6 - targets.size(), elapsed]
		ui.hint.text = "WASD   Moverse    •    Clic   Disparar\nR   Recargar    •    Esc   Menú"
		if not targets.is_empty() and elapsed > 5:
			var nearest = targets[0]
			for t in targets:
				if cam.position.distance_to(t.position) < cam.position.distance_to(nearest.position): nearest = t
			var delta = (nearest.position - cam.position).rotated(Vector3.UP, -yaw)
			var angle = atan2(delta.x, -delta.z)
			var tip = "Al frente" if abs(angle) < 0.38 else ("Gira a la derecha" if angle > 0 else "Gira a la izquierda")
			ui.net.text = tip + "   •   %d m" % roundi(delta.length())
	else:
		ui.title.text = "LAN    /    %d DE 4     •     %s" % [peers.size(), NAMES[p.slot].to_upper()]
		ui.score.text = "%d / 5 eliminaciones" % p.kills
		ui.hint.text = "Todos contra todos\nR   Recargar    •    Esc   Menú"
		ui.net.text = "IP   " + ips if mode == "host" else "Valle Gris   •   Conectado"
		if Input.is_key_pressed(KEY_TAB):
			var lines = []
			for other in peers.values(): lines.append(NAMES[other.slot] + "   " + str(other.kills))
			ui.notice.text = "\n".join(lines)
