extends "res://Partida.gd"
var pulsa = preload("res://Impulso02.gd").new()
var gancho = preload("res://Gancho07.gd").new()
var armas = preload("res://Armas07.gd").new()
var carrera = preload("res://Carrera07.gd").new()
var sala = preload("res://Sala01.gd").new()
func seats(): return 10 if sala.active else 4
func fill01(value):
	var result = []
	for j in seats():
		result.append(value.duplicate(true) if value is Dictionary or value is Array else value)
	return result
var liga = preload("res://Liga298.gd").new()
var sector = preload("res://Sector299.gd").new()
var balance = preload("res://Balance299.gd").new()
var golpe = preload("res://Golpe299.gd").new()
var suave = preload("res://Suave10.gd").new()
var noche = preload("res://Noche298.gd").new()
var guardianes = preload("res://Guardianes297.gd").new()
var rival = preload("res://Rivalidad297.gd").new()
var burst27 = false
var burst_left = 0
var burst_clock = 0.0
var burst_weapon = -1
func trigger27(p, dt):
	burst_clock -= dt
	if p.weapon != burst_weapon or p.dead > 0 or p.load > 0 or ui.pause.visible or reload_now or (duel.enabled and not duel.is_live()):
		burst_left = 0
		burst_weapon = p.weapon
	if p.weapon not in [1, 3, 5, 9] or ui.pause.visible or (duel.enabled and not duel.is_live()): return false
	if not burst27: return trigger and tick % 2 == 0
	if fire and p.load <= 0 and p.dead <= 0:
		burst_left = mini(2, p.mags[p.weapon] - 1)
		burst_clock = PERIOD[p.weapon]
		return false
	if burst_left > 0 and p.mags[p.weapon] > 0 and burst_clock <= 0.0001:
		burst_left -= 1
		burst_clock = PERIOD[p.weapon]
		return true
	return false
var tail27 = -1.0
var heartbeat27 = 0.0
var effects27
var efectos07
var sector27
var instinct = preload("res://Instinto27.gd").new()
var war = preload("res://Guerra27.gd").new()
var ecos = preload("res://Ecos29.gd").new()
var wild = preload("res://Supervivencia26.gd").new()
var maps25 = preload("res://Frentes25.gd").new()
var expedition = preload("res://Expedicion24.gd").new()
var crossing = preload("res://Paso24.gd").new()
var arsenal = preload("res://Arsenal24.gd").new()
var last24 = preload("res://Resistencia24.gd").new()
const CAP = [12, 24, 6, 32, 5, 60, 14, 2, 8, 30, 4]
const TYPE = preload("res://Arsenal24.gd").DESCR
const TEAM = ["Arca", "Ruptura"]
const UNITS = [["Custodio", "Tirador", "Médico"], ["Guerrero", "Arquero", "Hechicero"]]
const CHAPTER = ["Expedición", "Supervivencia", "Los Vacíos", "La ruptura", "Los dos caminos", "La guerra", "Desenlace", "Valle Cero", "El último vagón", "Bosque Rojo   ·   El Último Tren"]
const LOC = [Vector3(-14, 0, 42), Vector3(24, 0, 1), Vector3(-25, 0, -46), Vector3(0, 0, -80), Vector3(26, 0, 55), Vector3(-30, 0, 11), Vector3(30, 0, -38), Vector3(4, 0, -68), Vector3(-3.7, 0, 73), Vector3(8, 0, 53), Vector3(4, 0, 26), Vector3(-9, 0, 4), Vector3(6, 0, -19), Vector3(-9, 0, -56)]
const MET = [Vector3(-9, 0, 78), Vector3(9, 0, 38), Vector3(0, 0, -14), Vector3(-5, 0, 9), Vector3(9, 0, 61), Vector3(-8, 0, 31)]
const BASE = [Vector3(0, 0, 16), Vector3(-14, 0, -15), Vector3(14, 0, -15), Vector3(0, 0, -20), Vector3(-21, 0, 4), Vector3(21, 0, 4)]
const NODES = [["Aserradero", "Vado del río", "Santuario", "Acceso al metro", "Refugio de caza", "Puesto médico", "Puesto de guardia", "Arsenal", "4 · Subfusil", "3 · Escopeta", "5 · Precisión", "2 · Fusil", "6 · Ametralladora", "5 · Precisión"], ["Relé oeste", "Relé este", "Núcleo", "Provisiones", "Enfermería", "Armas"], ["Reclutamiento", "Prueba oeste", "Prueba este", "Arsenal", "Enfermería", "Intendencia"], ["Reserva oeste", "Reserva este", "Reserva oeste", "Reserva este"]]
const MSG = ["", "La presa sigue emitiendo una señal. Registra las cabañas y reúne al equipo frente a la compuerta.", "Los Vacíos oyen tus disparos. Cruza el tren y enciende el relé al oeste.", "", "El tiempo corre para ambos bandos. Superen pruebas para obtener créditos y recluten junto al estandarte.", "Tomen el círculo dorado. Si ambos equipos están dentro, la transmisión se detiene.", ""]
const VIDA = 200
var classic = false
var carga = preload("res://Carga22.gd").new()
var amb23 = preload("res://Ambiente23.gd").new()
var record23 = preload("res://Registro23.gd").new()
var squad = preload("res://Patrulla23.gd").new()
var duel = preload("res://Asalto.gd").new()
var use_pressed = false
var practice = false
var ads = 0.0
var sensitivity = 1.0
var recoil = 0.0
var stride = 0.0
var speed_fx = 0.0
var run23 = 0.0
var latch23 = 0
var eye = 1.55
var muzzle
var last_wave = -1
var nature_clock = 1.3
var phase = -1
var serial = 0
var pending = false
const ROLES = ["Sin rol", "Asalto", "Exploración", "Apoyo", "Defensa"]
var roles = [0, 0, 0, 0]
var reconnecting = false
var ack = { }
var team = [-1, -1, -1, -1]
var locked = [false, false, false, false]
var wallets = [6, 6]
var troops = [[], []]
var flags = 0
var wave = -1
var points = [0.0, 0.0]
var mobs = { }
var encounter = 0
var timer = 0.0
var stage_time = 0.0
var ready_time = 0.0
var victor = -1
var reserve = { }
var roster = { }
var slot = 0
var trigger = false
var special = 0
var display_weapon = -1
var quality
var extra
var settings = { }
var last_tip = ""
var order_queue = []
var actors = []
var busy = false
var waiting = false
var in_test = false
var central291 = preload("res://Central291.gd").new()
var tactics292 = preload("res://Tactica292.gd").new()
var barriers292 = preload("res://Fractura292.gd").new()
var bench292 = preload("res://Armeria292.gd").new()
var suits291 = [0, 1, 2, 3]
func recover_local24():

	if in_test or not OS.get_cmdline_user_args().is_empty(): return
	var old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 0.6.1")
	if not DirAccess.dir_exists_absolute(old_dir): old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 0.6")
	if not DirAccess.dir_exists_absolute(old_dir): old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 0.5")
	if not DirAccess.dir_exists_absolute(old_dir): old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 0.4")
	if not DirAccess.dir_exists_absolute(old_dir): old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 0.3")
	if not DirAccess.dir_exists_absolute(old_dir): old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 0.2")
	if not DirAccess.dir_exists_absolute(old_dir): old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 0.1")
	if not DirAccess.dir_exists_absolute(old_dir): old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.9")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.8")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.7")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.6")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.5")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.4")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.3")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.2")
	if not DirAccess.dir_exists_absolute(old_dir):
		old_dir = OS.get_user_data_dir().get_base_dir().path_join("LA RUPTURA 2.9.1")
	for local_name in ["frente29.cfg", "viaje_10.sav.prev", "brigada_10.sav.prev", "solo28_0.cfg", "solo28_1.cfg", "solo28_2.cfg", "grupo28_0.cfg", "grupo28_1.cfg", "grupo28_2.cfg", "solo28_0.cfg.prev", "solo28_1.cfg.prev", "solo28_2.cfg.prev", "grupo28_0.cfg.prev", "grupo28_1.cfg.prev", "grupo28_2.cfg.prev", "familia23.cfg", "ajustes10.cfg", "patrulla26.cfg", "solo26.cfg", "viaje_10.sav", "brigada_10.sav"]:
		var uri = "user://" + local_name
		var src = old_dir.path_join(local_name)
		if FileAccess.file_exists(uri) or not FileAccess.file_exists(src): continue
		if local_name.ends_with(".sav") or local_name.ends_with(".prev"):
			DirAccess.copy_absolute(src, ProjectSettings.globalize_path(uri))
			continue
		var read_cfg = ConfigFile.new()
		if read_cfg.load(src) == OK: read_cfg.save(uri)
func _ready():
	recover_local24()
	ui.menu.free()
	ui.pause.free()
	ui.hud.free()
	ui.free()
	ui = preload("res://Interfaz.gd").new()
	super._ready()
	for i in 6: sound["gun" + str(i)] = report(i)
	sound.relay = preload("res://switch5.wav")
	sound.light = preload("res://click4.wav")
	sound.reload = preload("res://switch12.wav")
	sound.growl = preload("res://Lamento.wav")
	sound.rumble = preload("res://Andenes.wav")
	director = preload("res://Cerebro.gd").new(self)
	sound.down = tone(0.23, 1360, false)
	sound.echo = tone(1.55, 144, false)
	sound.bird = tone(0.46, 2370, false)
	sound.branch = tone(0.17, 167, true)
	sound.stone = tone(0.155, 103, true)
	sound.water = tone(0.24, 347, true)
	sound.roll = tone(0.35, 84, true)
	sound.foot = tone(0.13, 74, true)
	sound.pick = tone(0.28, 655, false)
	sound.hurt = tone(0.21, 82, true)
	sound.alarm = tone(0.48, 240, false)
	sound.faro298 = load("res://faro298.wav")
	sound.sello298 = load("res://sello298.wav")
	sound.melee = tone(0.14, 110, true)
	quality = preload("res://Calidad.gd").new()
	quality.setup(self)
	get_viewport().size_changed.connect(quality.apply)
	var args = OS.get_cmdline_user_args()
	add_child(mix09)
	mix09.configure(sound, args.size() > 0 and (args[0].begins_with("check") or args[0].begins_with("qa")) and not "check-audio" in args)
	ui.hud.add_child(visor09)
	ui.home10()
	maps25.setup(self)
	duel.setup(self)
	squad.setup(self)
	record23.setup(self)
	amb23.setup(self)
	arsenal.setup(self)
	last24.setup(self)
	crossing.setup(self)
	expedition.setup(self)
	wild.setup(self)
	war.setup(self)
	instinct.setup(self)
	ecos.setup(self)
	tren.setup(self)
	rival.setup(self)
	liga.setup(self)
	noche.setup(self)
	central291.setup(self)
	golpe.setup(self)
	suave.setup(self)
	balance.setup(self)
	sector.setup(self)
	golpe.trigger.visible = central291.mode == 2
	bench292.setup(self)
	sala.setup(self)
	pulsa.setup(self)
	gancho.setup(self)
	armas.setup(self)
	carrera.setup(self)
	tactics292.g = self
	barriers292.g = self
	if args.size() and args[0].begins_with("qa07"):
		in_test = true
		var test07 = preload("res://Pruebas07.gd").new()
		add_child(test07)
		test07.call_deferred("start", self, args[0])
		return
	if args.size() and args[0].begins_with("qa28"):
		in_test = true
		var test28 = preload("res://Pruebas28.gd").new()
		add_child(test28)
		test28.call_deferred("start", self, args[0])
		return
	if "medir01" in args or "medir27" in args or "medir28" in args or "medir298" in args:
		var meter27 = preload("res://Medicion27.gd").new()
		add_child(meter27)
		meter27.call_deferred("run", self)
	if args.size() and args[0].begins_with("qa27"):
		in_test = true
		var tests = preload("res://Pruebas27.gd").new()
		add_child(tests)
		tests.call_deferred("start", self, args[0])
	if args.size() and args[0].begins_with("qa26"):
		in_test = true
		var sim = preload("res://Pruebas26.gd").new()
		add_child(sim)
		sim.call_deferred("start", self, args[0])
	get_tree().create_timer(0.18).timeout.connect(carga.menu)
	mix09.player_mute = quality.cfg.get_value("video", "mute", false)
	if args.size() and args[0].begins_with("qa25"):
		in_test = true
		var probe25 = preload("res://Pruebas25.gd").new()
		add_child(probe25)
		probe25.call_deferred("start", self, args[0])
	if args.size() and args[0].begins_with("qa24"):
		in_test = true
		var probe = preload("res://Pruebas24.gd").new()
		add_child(probe)
		probe.call_deferred("start", self, args[0])
	if args.size() and args[0].begins_with("qa23"):
		in_test = true
		var probe = preload("res://Pruebas23.gd").new()
		add_child(probe)
		probe.call_deferred("start", self, args[0])
	if args.size() and args[0].begins_with("qa22"):
		in_test = true
		var trial = preload("res://Pruebas22.gd").new()
		add_child(trial)
		trial.call_deferred("start", self, args[0])
	if args.size() and args[0].begins_with("qa20"):
		in_test = true
		var tester = preload("res://Pruebas20.gd").new()
		add_child(tester)
		tester.call_deferred("start", self, args[0])
	if args.size() and args[0].begins_with("check"):
		in_test = true
		var check = preload("res://Ensayo.gd").new()
		add_child(check)
		check.call_deferred("start", self, args[0])

func _exit_tree():
	if sala.active: sala.net.close()
	if ecos.relato:
		ecos.relato.sc = null
		ecos.relato.e = null
func leave():
	if mode == "menu": return
	if sala.active: sala.stop()
	get_viewport().scaling_3d_scale = 1.0
	mode = "menu"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	get_tree().call_deferred("change_scene_to_file", "res://Campana.tscn")
func failure():
	if sala.active:
		sala.failed()
		return
	golpe.configure(false)
	rival.on = false
	rival.hide()
	liga.hide(); noche.close()
	war.cup = -1
	ecos.disable()
	tren.apagar()
	suits291 = [central291.palette, 1, 2, 3]
	bench292.slots[0] = bench292.presets.duplicate()
	wild.active = false
	wild.view.hide()
	duel.enabled = false
	duel.kills = []
	duel.timer_box.hide()
	duel.bar.hide()
	duel.feed.text = ""
	duel.log_text.text = ""
	if phase == 6 and victor >= 0: return
	if mode in ["connecting", "client"]:
		mode = "menu"
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		ui.hud.hide()
		ui.loadbox.hide()
		ui.page.hide()
		ui.pause.hide()
		ui.waiting(false)
		ui.menu.show()
		ui.status.text = "Se perdió la conexión. Revisa la IP y vuelve a unirte."
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		phase = -1
		serial = 0
		local_id = 1
		team = [-1, -1, -1, -1]
		locked = [false, false, false, false]
		roles = [0, 0, 0, 0]
		troops = [[], []]
		wallets = [6, 6]
		victor = -1
		settings.clear()
		points = [0.0, 0.0]
		reset_world()
func station():
	if mode != "menu": return
	mode = "solo"
	roster = { 1: 0 }
	advance(2)
func train():
	if mode != "menu": return
	practice = true
	classic = true
	mode = "solo"
	roster = { 1: 0 }
	advance(3)
func start_solo():
	if mode != "menu": return
	diary.active = true
	mode = "solo"
	roster = { 1: 0 }
	advance(1)
func start_host():
	if mode != "menu": return
	record23.remember()
	var peer = ENetMultiplayerPeer.new()
	if peer.create_server(24586, 3) != OK:
		ui.status.text = "No se pudo abrir la sala. Comprueba si ya tienes una creada."
		return
	mode = "host"
	multiplayer.multiplayer_peer = peer
	roster = { 1: 0 }
	var ips_list = []
	for ip in IP.get_local_addresses():
		if not ip.contains(":") and (ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("172.") or ip.begins_with("100.")): ips_list.append(ip)
	ips = "   /   ".join(ips_list.slice(0, 3)) if ips_list else "Consulta la IPv4 de tu red"
	advance(0)
func join():
	if mode != "menu": return
	record23.remember()
	var ip = ui.address.text.strip_edges()
	if not ip.is_valid_ip_address() or ip.contains(":"):
		ui.status.text = "Escribe la dirección IPv4 del anfitrión."
		return
	var peer = ENetMultiplayerPeer.new()
	if peer.create_client(ip, 24586) != OK: return
	mode = "connecting"
	connect_time = 10
	ui.waiting(true)
	ui.status.text = "Conectando…  Esc para cancelar."
	multiplayer.multiplayer_peer = peer
@rpc("any_peer", "call_remote", "reliable", 0)
func identify23(raw: String, clan: String, uniform: int, options: Array):
	var id = multiplayer.get_remote_sender_id()
	if mode != "host" or not roster.has(id) or raw.length() > 16 or clan.length() > 8: return
	var n = roster[id]
	if sala.active and (phase >= 0 or not sala.permit_name(id)): return
	NAMES[n] = record23.title(raw, clan, n)
	suits291[n] = clampi(uniform, 0, 5)
	if phase == 0 or pending or (sala.active and phase < 0): bench292.slots[n] = bench292.valid_set(options)
	if sala.active and phase < 0: sala.note_name(id, NAMES[n])
	roster23.rpc(NAMES, suits291, bench292.slots)
@rpc("authority", "call_remote", "reliable", 0)
func roster23(names: Array, uniforms: Array, items: Array):
	if mode == "client" and items.size() == seats(): bench292.slots = items.duplicate(true)
	if mode == "client" and uniforms.size() == seats(): suits291 = uniforms.duplicate()
	if mode == "client" and names.size() == seats(): NAMES = names.duplicate()
func connected():
	if mode == "connecting":
		mode = "client"
		if not in_test and not sala.active:
			quality.cfg.set_value("lan293", "ultima_ip", ui.address.text.strip_edges())
			quality.cfg.save("user://ajustes10.cfg")
		local_id = multiplayer.get_unique_id()
		ui.status.text = "Esperando al anfitrión…"
		identify23.rpc_id(1, record23.nick.text, record23.clan.text, central291.palette, bench292.presets)
func on_peer(id):
	if sala.active:
		sala.arrive(id)
		return
	if mode != "host": return
	if ecos.active and ((phase != 0 and reserve.is_empty()) or (phase == 0 and not diary.from_room.is_empty() and roster.size() >= ecos.count())):
		multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	if tren.active and phase != 0 and reserve.is_empty():
		multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	if wild.active and ((phase == 7 and reserve.is_empty()) or (phase == 0 and not wild.saved.is_empty() and roster.size() >= wild.number)):
		multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	if duel.enabled and phase == 5 and reserve.is_empty():
		multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	for n in 4:
		if (duel.enabled and phase == 5 or ecos.active and phase != 0 or tren.active and phase != 0) and not reserve.has(n): continue
		if n in roster.values(): continue
		if wild.active and phase == 7 and not reserve.has(n): continue
		roster[id] = n
		if reserve.has(n):
			peers[id] = reserve[n]
			peers[id].body.set_meta("player", id)
			reserve.erase(n)
		pending = true
		ack[id] = false
		enter.rpc_id(id, serial, phase, roster, team, victor, points, elimination, duel.enabled, classic, maps25.codigo(), duel.flag.rules, wild.active, war.config(), relatos(), suits291, bench292.slots, wild.town294, wild.ridge295)
		return
func on_leave(id):
	if sala.active:
		sala.depart(id)
		return
	if mode == "host" and roster.has(id):
		var n = roster[id]
		if peers.has(id):
			reserve[n] = peers[id]
			peers.erase(id)
		roster.erase(id)
		ack.erase(id)
		locked[n] = false
		if phase != 0 and phase != 6: pending = true
func reset_world():
	sector.clean()
	pulsa.clear_all()
	file02 = 0
	balance.hide()
	golpe.hide()
	liga.hide()
	noche.hide()
	wild.t.red293.close_radio()
	barriers292.clear_all()
	tactics292.reset()
	ecos.clean()
	tren.limpiar()
	war.clear_visuals()
	instinct.reset()
	wild.view.hide()
	amb23.reset()
	arsenal.reset(true)
	last24.hide()
	crossing.clean()
	expedition.clean()
	squad.reset()
	record23.new_game()
	duel.flag.clean()
	for badge in duel.badges: badge[0].hide()
	duel.veil.hide()
	duel.radar.hide()
	duel.timer_box.hide()
	duel.bar.hide()
	duel.effects.clear()
	duel.log_text.text = ""
	mix09.zone(phase)
	decals.clear()
	ticket = 0
	gate_time = 0.0
	pending_shots.clear()
	seen_shots.clear()
	confirmed = 0
	rise = 0.0
	torque = 0.0
	pattern299 = 0; last299 = -10.0; weapon299 = -1; sway299 = 0.0; spring299 = 0.0
	visor09.ttl = 0.0
	visor09.style291 = clampi(quality.cfg.get_value("identidad", "mira", 0), 0, 2)
	visor09.hue = Color(central291.TONE[central291.palette])
	visor09.reduced = quality.cfg.get_value("identidad", "movimiento", false)
	visor09.progress = -1.0
	visor09.gap = 10.0
	visor09.streak = 0
	visor09.flash291 = 0.0
	visor09.point = false
	visor09.focused = false
	visor09.queue_redraw()
	ui.aim.show()
	ui.plano.hide()
	visor09.life = 0.0
	peers.clear()
	reserve.clear()
	mobs.clear()
	if is_instance_valid(arena):
		remove_child(arena)
		arena.queue_free()
	arena = null
func advance(next):
	if ecos.active and next in [1, 2]: ecos.d.c = next
	if mode == "client": return
	if not sala.active and (phase < 0 or (peers.is_empty() and (mode == "solo" or next == 0))): record23.remember()
	if next == 7:
		wild.town294 = wild.saved.is_empty() or bool(wild.saved.get("town294", false))
		wild.ridge295 = wild.town294 and (wild.saved.is_empty() or bool(wild.saved.get("ridge295", false)))
	serial += 1
	if next == 5: maps25.ajustar()
	ack.clear()
	for id in roster:
		if id > 0: ack[id] = false
	pending = true
	if next == 6: end_report()
	if next == 4: locked = [false, false, false, false]
	if mode == "host": enter.rpc(serial, next, roster, team, victor, points, elimination, duel.enabled, classic, maps25.codigo(), duel.flag.rules, wild.active, war.config(), relatos(), suits291, bench292.slots, wild.town294, wild.ridge295)
	build_stage(next)
@rpc("authority", "call_remote", "reliable", 0)
func enter(ver: int, next: int, players: Dictionary, teams: Array, win: int, marks: Array, knockout: bool, match_play: bool, old: bool, map25: int, rule25: int, survival: bool, cfg27: Array, story29: Dictionary, styles: Array, items: Array, town294: bool, ridge295: bool):
	wild.town294 = town294
	wild.ridge295 = town294 and ridge295
	bench292.slots = items.duplicate(true)
	suits291 = styles.duplicate()
	relatar(story29)
	war.configure(cfg27)
	wild.active = survival
	classic = old
	duel.enabled = match_play
	maps25.use(map25)
	if match_play: duel.flag.rules = rule25
	elimination = knockout
	if mode != "client" or not players.has(local_id): return
	serial = ver
	roster = players
	identify23.rpc_id(1, record23.nick.text, record23.clan.text, central291.palette, bench292.presets)
	team = teams
	victor = win
	points = marks
	pending = true
	build_stage(next)
func build_stage(next):
	paciencia(true)
	if sala.active: sala.play()
	busy = true
	last_move05 = -1
	next_move05 = -30
	strafe05 = 0.0
	brake05 = 0.0
	visor09.reset05()
	if next == 5: duel.last_id = -1; duel.last_gate = -1
	phase = next
	reset_extra()
	shard = Vector3.ZERO
	refuel = 0
	circles.clear()
	last_signal = -1
	slot = roster[local_id]
	flags = 0
	wave = -1
	timer = (900.0 if classic else 720.0) if phase == 4 else 0.0
	ready_time = 0
	stage_time = 0
	tail27 = -1.0
	heartbeat27 = 0.0
	duel.kills = []
	duel.feed.text = ""
	last_seq = -1
	fragments23.clear()
	news_time = 0
	order_queue.clear()
	trigger = false
	fire = false
	jump = false
	reload_now = false
	special = 0
	display_weapon = -1
	ads = 0
	flash = 0
	recoil = 0
	eye = 1.55
	speed_fx = 0
	last_wave = -1
	ui.menu.hide()
	quality.root_panel.hide()
	ui.pause.hide()
	ui.hud.hide()
	ui.page.hide()
	var revision = serial
	var with_world05 = phase not in [0, 3, 6]
	carga.begin05(self)
	ui.fill22.size.x = 1.0
	ui.status22.text = "Preparando la partida…"
	ui.mapname.text = maps25.NAMES[maps25.current] if duel.enabled else CHAPTER[phase]
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if sala.active:
		settings.clear()
	else:
		for id in peers:
			var p = peers[id]
			settings[p.slot] = [p.mags, p.stock, p.unlock, p.kit, p.weapon, p.kills]
	if with_world05 and DisplayServer.get_name() != "headless":

		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if not is_inside_tree() or revision != serial or mode == "menu": return
	reset_world()
	contract10 = fill01(0)
	ringing10 = 0.0
	birds10 = 0.0
	call10 = 0.0
	if not diary.restoring.is_empty():
		diary.read_into(self)
	elif phase in [2, 4, 5, 8]:
		diary.save(self)
		if diary.fault: ui.mapname.text += "   /   Error al guardar"
	if phase in [0, 3, 6]:
		ui.draw_page(phase)
	else:
		await carga.enter(self, 6 if duel.enabled or phase in [8, 9] else phase)
		if revision != serial or mode == "menu": return
		arena = preload("res://Mundo.gd").new()
		add_child(arena)
		arena.duel = duel.enabled or phase in [8, 9]
		arena.maps25 = maps25
		arena.generate(5 if phase in [8, 9] else phase, maxi(0, team[slot]), mode == "host", mode != "client", quality.active)
		quality.apply()
		quality.calibrate()
		ui.fill22.size.x = 412.0
		ui.status22.text = "Preparando los equipos…"
		if DisplayServer.get_name() != "headless":
			await get_tree().process_frame
			if not is_inside_tree() or revision != serial or mode == "menu": return
		effects27 = preload("res://Residuos27.gd").new()
		arena.add_child(effects27)
		efectos07 = preload("res://Efectos07.gd").new()
		arena.add_child(efectos07)
		cam = Camera3D.new()
		if phase in [2, 7, 9]:
			lamp = SpotLight3D.new()
			lamp.position = Vector3(0.04, 0.11, -.37)
			lamp.spot_range = 31.0 if phase == 7 else 23.0
			lamp.spot_angle = 26.0
			lamp.spot_angle_attenuation = 1.23
			lamp.light_energy = 5.8
			lamp.light_color = Color("d5f5ff")
			cam.add_child(lamp)
		cam.near = 0.034
		cam.far = 165 if phase == 4 else 325
		cam.fov = 76
		arena.add_child(cam)
		sector27 = preload("res://Sector27.gd").new()
		arena.add_child(sector27)
		sector27.create(self)
		gun = arena.pistol(cam)
		forge()
		local_id = multiplayer.get_unique_id()
		for id in roster: make_player(id, roster[id])
		diary.restoring = { }
		var markers = locations(slot)
		for i in markers.size():
			var pos = markers[i]
			if phase == 1 and i >= 8: pos = arena.tierra(pos)
			arena.item(pos, ("ffce65" if i < 3 or (phase == 1 and i >= 8) else "8fffee"), labels()[i])
			if phase == 1 and i >= 8:
				var rack = preload("res://Arma.gd").new()
				arena.icons[i].add_child(rack)
				arena.icons[i].move_child(rack, 0)
				rack.position = Vector3(0.19, 0.99, 0.49)
				rack.rotation.y = -PI / 2
				rack.scale = Vector3.ONE * 1.36
				rack.mount(arena, ARMORY[i - 8])
				arena.icons[i].get_child(-1).position.y = 1.93
				for piece in rack.get_children():
					if piece is GeometryInstance3D: piece.visibility_range_end = 33.0
				arena.icons[i].get_child(-2).visibility_range_end = 30.0
		if phase == 1:
			if mode != "client": arena.cache_site(site10())
			prism = arena.crystal()
			circles.append(build_ring())
			earth20 = build_ring()
		if duel.enabled:
			open_center = true
			rival.build()
			if mode != "client": duel.reset()
		elif phase == 7: wild.boot()
		elif phase in [8, 9]: pass
		elif mode != "client": populate()
		amb23.build()
		crossing.build()
		expedition.build()
		add_atmosphere()
		if ecos.active:
			if phase == 2: file02 = ecos.d.get("files", 0)
			ecos.build()
		if tren.active: tren.construir()
		barriers292.build(self)
		if duel.enabled:
			rival.shutters()
			sector.build()
			golpe.build()
			if sala.active: pulsa.start()
		cam.rotation = Vector3(pitch, yaw, 0)
		cam.make_current()
		peers[local_id].model.hide()
		ui.hud.show()
	ui.loadbox.move_to_front()
	carga.complete(ui)
	ui.damage.color.a = 0
	ui.aim.modulate = Color.WHITE
	await get_tree().process_frame
	await get_tree().physics_frame
	if with_world05 and DisplayServer.get_name() != "headless":

		await RenderingServer.frame_post_draw
		if revision == serial and mode != "menu": await preload("res://Calentar10.gd").hacer(self)
	if not is_inside_tree() or revision != serial or mode == "menu": return
	busy = false
	if phase == 6:
		pending = false
		release_load()
	if mode == "client" and room_link_ready(): loaded.rpc_id(1, serial)
	else: ack[1] = true
@rpc("any_peer", "call_remote", "reliable", 0)
func loaded(ver: int):
	var id = multiplayer.get_remote_sender_id()
	if mode == "host" and serial == ver and roster.has(id): ack[id] = true
# Un PC lento deja de responder varios segundos mientras carga un mapa: la red lo espera hasta 90 s y despues vuelve a lo normal
func paciencia(cargando):
	paciente = cargando
	var link = multiplayer.multiplayer_peer
	if not link is ENetMultiplayerPeer or link.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED: return
	for id in multiplayer.get_peers():
		var par = link.get_peer(id)
		if par: par.set_timeout(0, 90000 if cargando else 8000, 90000 if cargando else 30000)
var paciente = false
func release_load():
	ui.loadbox.hide()
	if phase in [1, 2, 4, 5, 7, 8, 9] and not ui.pause.visible: resume()
func locations(n):
	if phase == 5: return [] if duel.enabled else CACHES
	if phase == 1: return LOC
	if phase == 2: return MET
	var arr = []
	if phase == 4:
		for x in BASE: arr.append(x + Vector3(180 * team[n], 0, 0))
	return arr
func labels():
	if phase == 4 and not classic: return ["Sala de mando", "Antena oeste", "Antena este", "Arsenal", "Enfermería", "Intendencia"]
	if phase == 5: return NODES[3]
	return NODES[0 if phase == 1 else (1 if phase == 2 else 2)]
func spawnpoint(n):
	if phase == 8: return ecos.spawn(n)
	if phase == 9: return tren.nace(n)
	if phase == 7: return wild.spawn(n)
	if duel.enabled: return duel.home(n)
	match phase:
		1: return Vector3((n - 1.5) * 1.7, 0.04, [81, 36, -12, -62][number()])
		2: return Vector3((n - 1.5) * 1.45, 0.04, 32 if flags & 2 else (68 if flags & 1 else 106))
		4: return Vector3(team[n] * 180 + (n - 1.5) * 1.4, 0.04, 21)
		5: return Vector3((62 if open_center else 140) * (1 if team[n] == 0 else -1), 0.04, (n - 1.5) * 1.37)
	return Vector3.ZERO
func make_player(id, n):
	super.spawn(id, n)
	var p = peers[id]
	if phase in [1, 2, 7, 8, 9]:
		central291.uniform(p.model, suits291[n])
		if ecos.active and quality.active <= 1:
			for part in p.model.bones.get_children():
				if part is MeshInstance3D: part.lod_bias = 0.55 if quality.active == 0 else 0.8
	if phase == 5:
		var faction = n % 4 if duel.enabled and war.rule == 7 else team[n]
		var color = Color(["52e9ff", "ff883c", "e895fa", "a6f397"][faction])
		p.model.bones.get_node("Arca").material_override.set_shader_parameter("accent", color)
		if suits291[n] >= 4: p.model.disfraz(["soldado", "centinela"][suits291[n] - 4], color.to_html(false))
		p.model.harness(faction)
		if duel.enabled:
			if quality.active <= 1:
				for part in p.model.bones.get_children():
					if part is MeshInstance3D: part.lod_bias = 0.62 if quality.active == 0 else 0.82
			p.model.bones.get_node("Arca").material_override.set_shader_parameter("uniforme", true)
			p.model.scale *= Vector3(1.115, 1.034, 1.115)
			p.flash22 = arena.block(p.model.weapon, Vector3(0, 0.046, 0.69), Vector3(0.155, 0.143, 0.39), "ffce65")
			p.flash22.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			p.flash22.hide()
			p.shot22 = -1.0
		p.model.bones.get_node("SuperHero_Male").material_override.set_shader_parameter("cloth", Color("203f56" if team[n] == 0 else "542a1a"))
		for s in [-1, 1]:
			var applique = BoneAttachment3D.new()
			p.model.bones.add_child(applique)
			applique.bone_name = "upperarm_l" if s == 1 else "upperarm_r"
			var band = arena.cone(applique, Vector3(0, 0.123, 0), 0.087 if suits291[n] < 4 else 0.108, 0.084 if suits291[n] < 4 else 0.104, 0.067 if suits291[n] < 4 else 0.04, color.to_html(false), 8 if suits291[n] < 4 else 14)
			band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if phase in [1, 2, 5, 7, 8, 9]:
		p.model.gear292(suits291[n] if phase != 5 else (n if duel.enabled and war.rule == 7 else team[n]), bench292.slots[n][11])
	p.body.position = spawnpoint(n)
	p.dest = p.body.position
	p.yaw = -PI / 2 if phase in [8, 9] else ((PI / 2 if team[n] == 0 else -PI / 2) if phase == 5 else 0.0)
	if duel.enabled: p.yaw = -p.yaw
	init_motion(p)
	p.body.collision_mask = 1
	p.body.collision_layer = 8
	if id == local_id:
		yaw = p.yaw
		pitch = 0
		cam.position = p.dest + Vector3.UP * 1.55
	var set_up = settings.get(n, [CAP.duplicate(), [24, 0, 0, 0, 0, 0], 1, 1, 0, 0])
	p.mags = set_up[0].duplicate()
	p.stock = set_up[1].duplicate()
	while p.mags.size() < CAP.size(): p.mags.append(CAP[p.mags.size()])
	while p.stock.size() < CAP.size(): p.stock.append(0)
	p.unlock = set_up[2]
	p.kit = set_up[3]
	p.weapon = set_up[4]
	p.kills = set_up[5]
	p.loot = set_up[6] if phase == 1 and set_up.size() > 6 else 0
	p.hp = VIDA
	if phase == 8: ecos.equip(p)
	if phase == 9: tren.equipar(p)
	p.low = false
	p.rest = 0.0
	p.heat = 0.0
	p.hold = 0.0
	p.anchor = p.body.position
	p.still = 0.0
	p.grace = 0.0
	p.buffer = 0.0
	p.trigger_window = 0.0
	p.request09 = 0
	p.last_request = 0
	p.shot_angle = Vector2.ZERO
	p.report_id = 0
	p.step_origin = p.body.position
	p.foley = 0.0
	p.has_load = false
	p.noise_point = p.body.position
	p.noise_tick = -1000
	if phase == 4:
		p.unlock = 2047
		p.weapon = 1
		p.mags = CAP.duplicate()
		p.stock = [72, 144, 36, 192, 30, 360, 84, 18, 48, 180, 24]
	if phase == 2:
		p.unlock |= 7
		p.stock[1] += 96
		p.stock[2] += 18
		p.mags = CAP.duplicate()
		p.weapon = 1
	p.protect = 2.0
	p.bash = false
	p.tag = p.model.get_child(-1)
	p.tag.visibility_range_end = 38
	p.tag.font_size = 33
	if team[n] != -1:
		p.tag.text = TEAM[team[n]] + " · " + NAMES[n]
		p.tag.modulate = Color("68edff" if team[n] == 0 else "ffad69")
		if phase != 5: arena.block(p.model, Vector3(0, 1.25, 0.33), Vector3(0.48, 0.21, 0.06), ["55f3ff", "ff893b"][team[n]])
	if phase in [2, 4, 5]:
		p.stock[0] += 24
		p.kit = maxi(1, p.kit)
	if phase == 5:
		p.mags = CAP.duplicate()
		p.stock[1] += 48
		p.stock[2] += 12
var tap_at = -1000
var tap_run = false
var preparing = false
var warning20 = []
var source20 = -1
var earth20
var tempo20 = 0.0
var lastpulse20 = -1.0
var danger20 = 0.0
func running_key():
	return not ui.pause.visible and ads < 0.15 and (Input.is_key_pressed(KEY_SHIFT) or (tap_run and Input.is_physical_key_pressed(KEY_W)))
func _input(ev):
	if sala.handle(ev): return
	if bench292.handle(ev): return
	if central291.handle(ev): return
	if ecos.handle(ev): return
	if tren.tecla(ev): return
	if mode == "menu" and war.menu and war.menu.visible and not maps25.box.visible and ev is InputEventKey:
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			war.menu.hide()
			get_viewport().set_input_as_handled()
		return
	if mode == "menu" and wild.view.menu and wild.view.menu.visible and ev is InputEventKey:
		if ev.pressed and ev.keycode == KEY_ESCAPE:
			wild.view.menu.hide()
			get_viewport().set_input_as_handled()
		return
	if phase == 7 and noche.on and not pending and not busy and noche.input(ev): return
	if phase == 7 and wild.rescued:
		if ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE: leave()
		return
	if mode == "menu" and maps25.box and maps25.box.visible and ev is InputEventKey:
		if ev.keycode == KEY_ESCAPE and ev.pressed:
			maps25.close_menu()
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventKey and ev.keycode in [KEY_ESCAPE, KEY_F8]:
		tap_run = false
		tap_at = -1000
	if ev is InputEventKey and ev.physical_keycode == KEY_W and not ev.pressed:
		tap_run = false
	if not quality: return
	if quality.root_panel.visible:
		if ev is InputEventKey and ev.pressed and ev.keycode in [KEY_ESCAPE, KEY_F8]: quality.close()
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_F8 and (mode == "menu" or ui.hud.visible):
			if ui.hud.visible and not ui.pause.visible:
				ui.pause.show()
				trigger = false
			quality.open()
			return
		if ev.keycode == KEY_F7:
			quality.fps.visible = not quality.fps.visible
			quality.write()
			return
	if pending and not busy and ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE:
		leave()
		return
	if mode == "connecting" and ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE: leave()
	if not ui.hud.visible or pending or busy: return
	if duel.enabled and rival.on and ev is InputEventKey and ev.pressed and not ev.echo and not ui.pause.visible:
		if ev.physical_keycode == KEY_R and duel.phase == duel.FINAL and war.cup in [-1, 2]:
			order(824)
			return
	if rival.input(ev): return
	if phase == 7 and not ui.pause.visible and wild.t.handle(ev): return
	if ev is InputEventKey and not ev.pressed and ev.physical_keycode == KEY_F: order(61)
	if ev is InputEventMouseMotion and not ui.pause.visible:
		drift = (drift + ev.screen_relative * 0.00022).limit_length(0.038)
		var v = ev.screen_relative * 0.0022 * sensitivity * (1.0 - ads * 0.49)
		yaw = wrapf(yaw - v.x, -PI, PI)
		pitch = clampf(pitch - v.y, -1.46, 1.46)
		return
	super._input(ev)
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_MIDDLE and ev.pressed and not ui.pause.visible:
		order(65 if rival.on and duel.enabled and duel.is_live() and peers.has(local_id) and armas.ESPECIAL.has(peers[local_id].weapon) else 93)
		return
	if ev is InputEventMouseButton and ev.button_index in [MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2] and ev.pressed and not ui.pause.visible:
		if duel.enabled and duel.is_live(): order(64)
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		trigger = ev.pressed and not ui.pause.visible
	if ev is InputEventMouseButton and ev.pressed and not ui.pause.visible and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and peers.has(local_id):
		var p = peers[local_id]
		for i in range(1, CAP.size()):
			var w = posmod(p.weapon + (i if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -i), CAP.size())
			if p.unlock & (1 << w):
				order(4 + w if w < 3 else (67 + w if w < 6 else 100 + w))
				break
	if ui.pause.visible:
		trigger = false
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if phase == 7:
			if ev.physical_keycode in wild.KEYS:
				order(120 + wild.KEYS.find(ev.physical_keycode))
				return
			if ev.physical_keycode == KEY_T:
				wild.view.selected = (wild.view.selected + 2) % 10 - 1
				play("pick", -14)
				return
		if ev.keycode == KEY_MINUS or ev.physical_keycode == KEY_KP_SUBTRACT:
			order(110)
			return
		match ev.physical_keycode:
			KEY_F1, KEY_F2, KEY_F3, KEY_F4: order((920 if sala.active and duel.enabled else 30) + ev.physical_keycode - KEY_F1)
			KEY_G: order(44)
			KEY_F6:
				mix09.player_mute = not mix09.player_mute
				quality.cfg.set_value("video", "mute", mix09.player_mute)
				quality.write()
				tell("Música desactivada" if mix09.player_mute else "Música activada", 1.2)
			KEY_4, KEY_5, KEY_6: order(70 + ev.physical_keycode - KEY_4)
			KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS: order(106 + [KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS].find(ev.physical_keycode))
			KEY_N: order(98)
			KEY_P: order(99)
			KEY_I: arsenal.inspect_time = 2.1
			KEY_K:
				burst27 = not burst27
				burst_left = 0
				play("rack", -14)
				tell("Ráfaga de tres" if burst27 else "Fuego automático", 1.1)
			KEY_F5: order(73)
			KEY_Y: order(74)
			KEY_U:
				if duel.enabled and (rival.on or sala.active): order(865)
				elif phase in [2, 7, 9]:
					lamps_on = not lamps_on
					play("light", -12)
			KEY_Z, KEY_X, KEY_C:
				if ev.physical_keycode == KEY_C and (duel.enabled or phase in [1, 2, 7]):
					order(93)
					return
				var idx = [KEY_Z, KEY_X, KEY_C].find(ev.physical_keycode)
				if phase == 5 and not duel.enabled and (idx == 2 or Input.is_physical_key_pressed(KEY_B)):
					position_choice = idx
					order(50 + idx)
				elif phase == 4: order(7 + idx)
			KEY_V: order(78 if phase == 2 else 53)
			KEY_H: order(54)
			KEY_J: order(55)
			KEY_E:
				if not duel.enabled: order(1)
				elif duel.flag.rules: order(94)
			KEY_Q: order(65 if duel.enabled else 2)
			KEY_F: order(60)
			KEY_ALT: order(62)
			KEY_W:
				var clock = tick
				tap_run = clock - tap_at <= roundi(0.31 * Engine.physics_ticks_per_second)
				tap_at = -1000 if tap_run else clock
			KEY_SHIFT:
				var now = Time.get_ticks_msec()
				if now - shift_press < 300: order(63); shift_press = -1000
				else: shift_press = now
			KEY_1, KEY_2, KEY_3: order(4 + ev.physical_keycode - KEY_1)
			KEY_B: order(10)
			KEY_T: order(64 if duel.enabled and duel.is_live() else 11)
			KEY_COMMA, KEY_PERIOD:
				sensitivity = clampf(sensitivity + (0.1 if ev.physical_keycode == KEY_PERIOD else -.1), 0.3, 2.0)
				quality.write()
				tell("Sensibilidad   %d %%" % roundi(sensitivity * 100), 1.3)
			KEY_L: quality.toggle()
@rpc("authority", "call_remote", "reliable", 4)
func signal23(ver: int, mark: Array):
	if ver != serial or busy: return
	squad.local_mark = mark
	play("light" if not mark[3] else "pick", -10)
func room_link_ready():

	if mode != "client" or not sala.active: return true
	var link = multiplayer.multiplayer_peer
	if not (link is ENetMultiplayerPeer) or link.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED: return false
	var host = link.get_peer(1)
	return host != null and host.get_state() == ENetPacketPeer.STATE_CONNECTED
func order(k):
	if pending or busy or not room_link_ready(): return
	if mode == "client": request.rpc_id(1, serial, k)
	else: order_queue.append([1, k])
@rpc("any_peer", "call_remote", "reliable", 0)
func request(ver: int, k: int):
	var id = multiplayer.get_remote_sender_id()
	if ver == serial and mode == "host" and roster.has(id) and order_queue.size() < 64 and (not sala.active or phase == 5): order_queue.append([id, k])
@rpc("authority", "call_remote", "reliable", 0)
func note(txt: String):
	tell(txt, 2.2)
	play("pick", -14)
func inform(id, txt):
	if id == local_id: note(txt)
	else: note.rpc_id(id, txt)
func announce(txt):
	note(txt)
	if mode == "host": note.rpc(txt)
func nearby(p):
	var loc = locations(p.slot)
	for i in loc.size():
		if loc[i].distance_to(p.body.position) < 3.5: return i
	return -1
func give(p, i):
	p.unlock = p.unlock | (1 << i)
	p.stock[i] += CAP[i] * 2
	p.weapon = i
	p.load = 0
func paired23(point, radius):
	if mode == "solo": return true
	var count = 0
	for o in peers.values():
		if o.dead <= 0 and o.body.position.distance_to(point) <= radius: count += 1
	return count >= 2
@rpc("authority", "call_remote", "reliable", 4)
func radio23(ver: int, j: int):
	if ver == serial and phase == 2 and not busy: amb23.listen(j)
func duelo299(id, p, k):
	return duel.enabled and rival.on and golpe.on and golpe.intercept(id, p, k)
func interact(id, k):
	if not roster.has(id): return
	var n = roster[id]
	if ecos.active and ecos.order(id, k): return
	if tren.active and tren.orden(id, k): return
	if phase == 0 and wild.active:
		if id == 1 and k == 25: wild.begin()
		return
	if phase == 0 and duel.enabled:
		if id == 1 and k == 25 and roster.size() >= (4 if war.cup >= 0 else 2): duel.begin()
		return
	if phase == 0 and id == 1 and k == 25 and roster.size() == 4:
		diary.active = true
		if not diary.from_room.is_empty():
			restore10(diary.from_room)
			diary.from_room = { }
		else: advance(1)
		return
	if phase == 3:
		if k in [21, 22] and not locked[n]:
			if team[n] == k - 21: team[n] = -1
			elif team.count(k - 21) < 2 or mode == "solo": team[n] = k - 21
		if k == 23 and team[n] >= 0:
			locked[n] = not locked[n]
			if mode == "solo" or (locked.count(true) == 4 and team.count(0) == 2 and team.count(1) == 2): advance(4)
		return
	if not peers.has(id): return
	var p = peers[id]
	if phase == 7 and wild.interact(id, p, k): return
	if k == 65:
		if duel.enabled and duel.is_live():
			if not armas.lanzar(id, p) and id == local_id: play("light", -20)
		return
	if k == 64:
		if duel.enabled and duel.is_live():
			if not gancho.lanzar(p) and id == local_id: play("light", -20)
		return
	if k >= 920 and k <= 923:
		pulsa.request(id, p, k - 920)
		return
	if duelo299(id, p, k): return
	if k == 865:
		if duel.enabled and (rival.on or sala.active): sector.switch_light(id, p)
		return
	if k == 99:
		if duel.enabled and (rival.on or sala.active) and sector.toggle(id, p): return
		if duel.enabled and rival.on and rival.toggle(id, p): return
		crossing.interact(p)
		return
	if k == 98:
		arsenal.throw_flash(p)
		return
	if k == 1 and phase == 1 and p.dead <= 0 and expedition.search(p, id): return
	if k == 93:
		if duel.enabled and war.rule in [7, 8]: return
		squad.mark(p)
		return
	if k == 94 and duel.enabled:
		squad.handoff(id, p)
		return
	if duel.enabled and duel.interact(id, k): return
	if phase == 5 and lives[n] == 0 and k in [50, 51, 52, 53, 54, 55]:
		issue_order(id, p, k - 50)
		return
	if p.dead > 0: return
	var near = nearby(p)
	if k == 1 and phase == 2:
		if archive02(p, id): return
		for j in 2:
			if p.body.position.distance_to(arena.CACHE22[j]) >= 2.66: continue
			if p.loot & (1 << (16 + j)): return
			p.loot |= 1 << (16 + j)
			if j == 0:
				p.stock[1] += 55
				p.stock[2] += 10
				p.stock[0] += 24
				inform(id, "TALLER   /   Munición de fusil, escopeta y pistola")
			else:
				p.kit += 1
				p.hp = mini(VIDA, p.hp + 40)
				inform(id, "FARMACIA   /   +40 de salud y un botiquín")
			if not cache_guard[j]:
				cache_guard[j] = true
				var pos = arena.CACHE22[j] + Vector3(4.0 if j == 0 else -4.0, 0.4, 8.0)
				mob(880 + j, pos, 1, 2, 1)
				mobs[880 + j].search = p.body.position
				mobs[880 + j].remember = 7.0
				announce("VIDAL    /    Esa puerta estaba soldada desde dentro…" if j == 0 else "ALMA   /   No era un hospital. Probaban la señal en nosotros.")
			return
	if k == 78 and phase == 2:
		lure10(id, p)
		return
	if k == 1 and phase == 1 and cache10(p):
		p.loot |= 1 << 15
		p.kit += 1
		p.stock[1] += 48
		grenades[n] += 1
		inform(id, "Radio de Vidal   /   +48 fusil, granada y botiquín")
		return
	if phase == 4 and not classic:
		var side = team[n]
		if near == 0 and k in [1, 7, 8, 9, 10]:
			if k == 1:
				var mask = 3 << (side * 2)
				if flags & mask == mask:
					flags |= 1 << (side + 6)
					inform(id, "Frecuencia segura   /   Ya podrán marcar A o B antes de salir")
				else: inform(id, "Enlaza ambas antenas antes de volver al mando")
			return
		if near in [4, 5] and k == 1:
			inform(id, "En el puente se entregará el mismo equipo a todos.")
			return
	elif k == 1 and phase == 4 and errand10(id, p): return
	if k in [70, 71, 72, 106, 107, 108, 109, 110]:
		var index = k - 67 if k < 100 else k - 100
		if p.unlock & (1 << index):
			p.weapon = index
			p.trigger_window = 0.0
			p.load = 0.0
		else: inform(id, "Busca los refugios especiales del bosque" if index >= 6 else "Pulsa M y busca el número " + str(index + 1) + " en el bosque")
		return
	if k == 73:
		pack_blade[n] = 1 - pack_blade[n]
		inform(id, "Hacha   /   Golpe lento y pesado" if pack_blade[n] else "Espada   /   Corte rápido")
		return
	if k == 74:
		grenade(id, p)
		return
	if phase == 2 and wave == 2 and k == 1:
		var booth = choice_at(p)
		if booth >= 0:
			if team.count(booth) >= 2 and team[n] != booth:
				inform(id, "Ese corredor está completo")
			else:
				team[n] = -1 if team[n] == booth else booth
				locked[n] = false
				announce(NAMES[n] + "   /   " + ("Sin elegir" if team[n] < 0 else TEAM[booth]))
			return
		if near == 2 and (mode == "solo" and team[0] >= 0 or team.count(0) == 2 and team.count(1) == 2):
			advance(3)
			return
	if k in [60, 61, 62, 63]:
		if k == 60: p.charge = 0.0
		if k == 61 and p.charge >= 0:
			p.bash = true
			p.charge = -1.0
			p.heavy = false
		if k in [62, 63]:
			p.desire = 2 if k == 62 else 4
			p.grace_step = 0.16
		return
	if k == 44:
		share(id, p)
		return
	if k in [50, 51, 52, 53, 54, 55] and phase == 5:
		issue_order(id, p, k - 50)
		return
	if k in [30, 31, 32, 33] and phase == 1 and roles[n] == 0:
		roles[n] = k - 29
		if k == 32: p.kit += 3
		inform(id, ROLES[k - 29] + "   ·   " + ["Recarga rápida", "Carrera veloz", "Tres botiquines extra", "Golpe reforzado"][k - 30])
		return
	if k in [4, 5, 6]:
		if p.unlock & (1 << (k - 4)):
			p.weapon = k - 4
			p.trigger_window = 0.0
			p.load = 0
		else: inform(id, "Busca esta arma en un arsenal")
	if k == 3: p.bash = true
	if k == 2:
		if p.kit == 0:
			inform(id, "Sin botiquines")
			return
		var best = p
		for o in peers.values():
			if phase in [8, 9] and o != p and (o.dead > 0 or not clear(p.body.position + Vector3.UP, o.body.position + Vector3.UP)): continue
			if (phase != 5 or (lives[o.slot] > 0 and not respawning[o.slot])) and team[o.slot] == team[n] and o != p and p.body.position.distance_to(o.body.position) < 3.8 and o.hp < VIDA:
				best = o
				if o.dead > 0: break
		if best.hp >= VIDA: return
		p.kit -= 1
		if best != p: support10[n] += 1
		best.hp = mini(VIDA, best.hp + 100)
		best.dead = 0
		best.rest = 5.0
		best.protect = 2
		best.body.collision_layer = 8
		inform(id, "Atendiste a " + NAMES[best.slot])
	if phase == 4:
		var f = team[n]
		if k == 11:
			locked[n] = not locked[n]
			return
		if near == 0 and k in [7, 8, 9, 10]:
			if k == 10 and troops[f].size() > 0:
				troops[f].pop_back()
				wallets[f] += 2
			elif k != 10 and wallets[f] >= 2 and troops[f].size() < 5:
				troops[f].append(k - 7)
				wallets[f] -= 2
				inform(id, "Se unió un " + UNITS[f][k - 7])
			elif k != 10: inform(id, "Sin créditos o ejército completo")
	if k == 1 and phase == 2 and wave != 2:
		var rec = amb23.near_tape(p)
		if rec >= 0:
			if stage_time >= amb23.until:
				radio23(serial, rec)
				if mode == "host": radio23.rpc(serial, rec)
			return
	if k == 1 and phase == 2 and flags & 3 == 3 and not flags & 8 and p.body.position.distance_to(arena.CABINA) < 2.58:
		if not paired23(arena.CABINA, 3.9):
			inform(id, "Cierre doble   /   Acérquense dos a la consola")
			return
		flags |= 8
		announce("VIDAL    /    La puerta de atrás no figura en los planos. Miren lo que protegían.")
		return
	if k == 1 and phase == 2 and p.body.position.distance_to(arena.ALMA) < 2.48:
		flags |= 4
		keepsake = true
		p.swing = 0.45
		announce("ALMA   /   «Si el escudo se apaga, papá sigue afuera. ¿Quién va a cuidarlo?»")
		return
	if k == 1 and phase == 1 and wave == 3 and p.body.position.distance_to(shard) < 3.6:
		take_shard(id)
		return
	if k == 1 and phase == 1:
		var house = ladder_at(p)
		if house != null:
			if p.act == 0 and spend(p, 18.0):
				p.act = 5
				p.duration = 1.32
				p.rest_move = 1.48
				p.climb_start = p.body.position
				p.climb_end = house + Vector3(3.48, 3.99, 1.35)
				p.body.velocity = Vector3.ZERO
				p.charge = -1.0
				p.lean = 0.0
				p.loud = 1.7
				if p.slot == slot: play("roll", -14)
			else: inform(id, "Recupera resistencia para subir")
			return
	if k != 1 or near < 0: return
	var bit = 1 << near
	if phase == 1 and near < 3:
		if near != number():
			inform(id, "Este puesto ya está asegurado" if near < number() else "Sigue la brújula hasta la ronda actual")
			return
		if wave == -1: start_round(near)
		elif refuel < 0 and wave < 3:
			for o in peers.values():
				for j in CAP.size(): o.stock[j] += CAP[j] * 2
			refuel = 0.0
			announce("Munición compartida")
	elif phase == 1 and near == 3:
		if flags & 7 != 7:
			inform(id, "Los tres guardianes protegen los fragmentos")
			return
		for o in peers.values():
			if o.body.position.distance_to(LOC[3]) > 7 or o.dead > 0:
				inform(id, "Reúne a todos a menos de 7 m de la puerta")
				return
		advance(2)
	elif phase == 2 and near < 2:
		if flags & bit: return
		if near == 1 and not flags & 1: return
		if seal > 0:
			inform(id, "Defiende la instalación")
			return
		if near == 1 and not paired23(MET[1], 6.0):
			inform(id, "Se necesitan dos personas junto al relé este")
			return
		seal = 12.0 if near == 0 else 16.0
		circuit = near
		outbreak(near)
		announce("El ruido los atrae. Mantente cerca del relé.")
		return
	elif phase == 4 and near in [4, 5]:
		if p.loot & bit: return
		if not flags & (1 << (team[n] * 2 + near - 4)):
			inform(id, "Completa primero la prueba " + ("oeste" if near == 4 else "este"))
			return
		p.loot |= bit
		if near == 4: p.kit += 2
		else: grenades[n] += 2
		inform(id, "Rescate   /   +2 botiquines" if near == 4 else "Suministros   /   +2 granadas")
		return
	elif phase == 2 and near == 2:
		if flags & 3 != 3: inform(id, "Conecta los dos relés primero")
		elif not flags & 8: inform(id, "Desbloquea el acceso en la cabina del jefe de estación")
		elif not mobs.is_empty(): inform(id, "Elimina a los Vacíos que quedan")
		elif wave < 0:
			if ecos.active:
				ecos.depart()
				return
			wave = 0
			timer = 6.5
			announce("Archivo recuperado   /   Escuchen a la estación")
		elif wave == 2: inform(id, "Elijan primero un corredor y vuelvan al núcleo.")
	elif phase == 4 and near in [1, 2]:
		var b = 1 << (team[n] * 2 + near - 1)
		if flags & b: return
		for m in mobs.values():
			if m.trial == b:
				inform(id, "Acierta a los dos blancos rojos")
				return
		flags |= b
		wallets[team[n]] += 2
		inform(id, "Prueba completada   +2 créditos" if classic else "Antena enlazada   /   Escucha la frecuencia")
	elif phase == 4 and near == 0:
		inform(id, "Z, X o C para reclutar   •   B para devolver")
	else:
		if p.loot & bit:
			inform(id, "Ya registraste este puesto")
			return
		p.loot |= bit
		p.kit += 1
		for i in CAP.size(): p.stock[i] += CAP[i] * 2
		if phase == 1 and near >= 8:
			var w = ARMORY[near - 8]
			give(p, w)
			grenades[n] += 1
			inform(id, TYPE[w] + " equipada   /   " + str(w + 1) + "   ·   Una granada extra")
			return
		if phase == 2 and near == 5: give(p, 5)
		if phase == 1 and near == 4: give(p, 2)
		if phase == 1 and near == 5: p.kit += 2
		if phase == 1 and near == 6: give(p, 1)
		if (phase == 1 and near == 7) or phase == 4:
			give(p, 1)
			give(p, 2)
		if phase == 1 and near == 4 + field_seed % 3 and not convoy:
			convoy = true
			for o in peers.values():
				o.kit += 1
				o.stock[1] += 24
			announce(NAMES[n] + " halló el convoy médico   /   +1 botiquín y 24 balas de fusil para cada uno")
		elif phase == 1:
			inform(id, ["Escopeta   /   Las patrullas protegen a sus familias.", "Botiquines   /   Mi hijo sigue dormido bajo la presa.", "Fusil   /   El escudo se está quedando sin energía.", "Inventario   /   Armas para evacuar el andén."][near - 4] + "   + equipo")
		else: inform(id, "Munición y botiquín recuperados")

func mob(idx, pos, kind, f, trial = 0):
	var b = arena.unit(kind, f, phase == 8 and trial == 1)
	b.position = pos
	b.set_meta("bot", idx)
	var hpmax = 1 if phase == 4 else ([88, 64, 87][kind] if f == 2 else [145, 85, 92][kind])
	if phase == 1 and idx == BOSS:
		hpmax = guardianes.vida(self, trial)
		arena.jefe(b, trial - 1)
	var tag = Label3D.new()
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 32
	tag.pixel_size = 0.007
	tag.outline_size = 9
	tag.position.y = 1.18
	tag.visibility_range_end = 29
	tag.modulate = Color(["65faff", "ffc67d", "ff7654"][f])
	b.add_child(tag)
	mobs[idx] = { "body": b, "hp": hpmax, "max": hpmax, "team": f, "kind": kind, "origin": pos, "dest": pos, "trial": trial, "cool": 1.25, "tag": tag, "dead": 0.0, "repath": 0.0, "route": [], "skill": 4.4, "mark": Vector3.ZERO, "radius": 0.0, "warn": 0.0, "swing": 0.0, "last_stand": false }
	prepare_hunter(idx, mobs[idx])
	if ecos.active and phase in [1, 2, 8]:
		if quality.active <= 1:
			for part in b.get_meta("rig").bones.get_children():
				if part is MeshInstance3D: part.lod_bias = 0.48 if quality.active == 0 else 0.76
		ecos.enemy.make(idx, mobs[idx])
	if phase == 9: tren.vestir(idx, mobs[idx])
	if phase == 7:
		var infected = mobs[idx]
		infected.hp = [102, 80, 265, 130, 91, 116, 65, 217, 370, 179][trial]
		infected.max = infected.hp
		infected.warcry = 0.0
		infected.remember = 0.0
		if trial in [2, 8]: b.scale = Vector3.ONE * (1.14 if trial == 2 else 1.32)
		if trial == 6:
			b.get_meta("rig").scale.y *= 0.46
			b.get_child(0).shape.height = 1.05
			b.get_child(0).position.y = -.45
		if trial == 7: b.get_meta("rig").helmet27(1)
		if trial >= 4:
			var band = arena.block(b, Vector3(0, 0.42, -.22), Vector3(0.49, 0.16, 0.16), ["517a74", "b7772c", "817055", "566071", "cf552b", "aa6cd1"][trial - 4])
		if trial == 3: b.get_meta("rig").body.rotation.x = -.34
	if phase == 2:
		var m = mobs[idx]
		m.max = ([117, 91, 182, 235, 815][trial]) * (2 if trial == 4 and mode == "host" else 1)
		m.hp = m.max
		m.remember = 0.0
		m.warcry = 0.0
		if idx == 614: expedition.decorate(m)
		if trial == 4:
			b.scale = Vector3.ONE * 1.39
			m.body.get_meta("rig").body.rotation.x = -.15
func populate():
	if phase == 2: outbreak(-1)
	if phase == 4:
		for f in 2:
			if mode == "solo" and f != team[0]: continue
			for j in 2:
				for k in 2:
					var pos = BASE[j + 1] + Vector3(f * 180 + k * 3 - 1.5, 1.55, -4)
					mob(f * 4 + j * 2 + k, pos, 1, 2, 1 << (f * 2 + j))
	if phase == 5:
		for f in 2:
			if troops[f].is_empty(): troops[f] = [0, 1, 2]
			for i in troops[f].size():
				var kind = troops[f][i]
				var pos = Vector3((132 - abs(i - 2)) * (1 if f == 0 else -1), 1.06, (i - 2) * 1.73)
				mob(f * 10 + i, pos, kind, f)
			for i in (5 if mode == "host" else 3):
				var key = 720 + 10 * f + i
				var pos = arena.free_place(ZONES[2 - f] + Vector3(6 if f == 0 else -6, 0, (i - 1) * 3))
				mob(key, pos, i % 2, 2, f)
				mobs[key].hp = 195 if i == 0 else 116
				mobs[key].max = mobs[key].hp

func remove_mob(k):
	var old = mobs[k].body
	old.collision_layer = 0
	if phase in [1, 2, 7, 8, 9] and old.has_meta("rig") and mobs[k].hp <= 0:
		old.get_meta("rig").fallen()
		if quality.active > 0 and cam.position.distance_squared_to(old.position) < 676.0:
			old.get_meta("rig").fall27((old.position - cam.position).normalized() * 2.5)
		old.remove_meta("bot")
		mobs[k].tag.hide()
		var fade = old.create_tween()
		fade.tween_interval(1.12)
		fade.tween_property(old, "position:y", old.position.y - 1.99, 0.77)
		fade.tween_callback(old.queue_free)
	else: old.queue_free()
	mobs.erase(k)
func hurt(p, amount):
	if phase == 4 or p.dead > 0 or p.protect > 0 or (duel.enabled and not duel.is_live()): return
	p.rest = 5.0
	if phase == 7:
		p.protect = 0.38
		if not wild.t.d.is_empty():
			var bag = wild.packs[p.slot]
			amount = roundi(amount * (0.72 if bag[24] else (0.85 if bag[63] else 1.0)))
			wild.t.alert(p, amount)
	if phase in [1, 2]:
		amount = roundi(amount * [0.68, 1.0, 1.13, 1.32][expedition.difficulty])
		p.protect = 0.23
		mando.damage(self, mini(amount, p.hp))
	if duel.enabled and rival.on: amount = rival.mitigate(p.slot, amount)
	p.hp = maxi(0, p.hp - amount)
	p.model.react()
	if p.slot == slot:
		ui.damage.color.a = 0.31
		play("hurt")
	if p.hp == 0:
		init_motion(p)
		p.dead = (30 if veteran else 9) if mode == "host" and phase != 5 else 4
		if phase == 5 and open_center:
			if duel.enabled: p.dead = 999.0 if duel.flag.rules == 2 and duel.downs[p.slot] >= 2 else war.life()
			elif mode == "host": p.dead = 15.0
			else: spend_life(p)
		if phase == 7: wild.fallen(p)
		p.body.collision_layer = 0
		p.load = 0
func hurt_mob(key, dmg):
	var m = mobs[key]
	if m.dead > 0 or m.get("yield292", false): return false
	if key == BOSS and phase == 1:
		if cubierta(): dmg = maxi(1, roundi(dmg * 0.12))
		elif m.get("open297", 0.0) > 0: dmg = roundi(dmg * 1.5)
	if phase == 1 and m.get("ward", 0.0) > stage_time: dmg = maxi(1, roundi(dmg * 0.7))
	m.hp = maxi(0, m.hp - dmg)
	if phase == 8 and m.hp == 0 and ecos.active: ecos.enemy.feast(key, m)
	if phase == 9: tren.herido(key, m)
	if phase == 1 and m.hp == 0: instinct.loss(key, m)
	if phase == 1 and m.hp == 0 and key != BOSS and m.job == 5: mando.command_lost(self, key, m)
	if m.body.has_meta("rig") and m.stun <= 0:
		m.body.get_meta("rig").react()
	if phase == 1 and m.hp > 0: m.look27 = stage_time + 2.0
	if phase == 1 and key != BOSS and m.hp > 0 and m.wind <= 0 and m.avoid <= 0 and m.job in [1, 3, 5]:
		m.avoid = 2.1
		m.evade = flank_point(m.body.position, m.search, m.side, 3.1)
		m.delay_move = 0.38
		m.repath = 0.0
	if key == BOSS and phase == 1 and not m.last_stand and m.hp <= m.max * 0.55 and m.hp > 0:
		escort(m)
	if m.hp <= 0:
		if phase == 4:
			m.trial = 0
			m.dead = 2.4
			m.body.collision_layer = 0
			m.body.hide()
		elif phase == 5 and m.team != 2:
			m.body.collision_layer = 0
			m.dead = 16
			if mode == "solo" and open_center and m.team != team[0]:
				rival_lives = maxi(0, rival_lives - 1)
				m.dead = 10.0
			m.body.hide()
		else:
			if phase == 1 and key == BOSS:
				for j in [ESCOLTA_A, ESCOLTA_B]:
					if mobs.has(j): remove_mob(j)
				shard = arena.free_place(m.body.position) - Vector3.UP * 1.06
				wave = 3
				announce("Guardián derrotado   /   Recoge el cristal dorado")
			remove_mob(key)
		return true
	return false
func report(w):
	var pcm = PackedByteArray()
	var size = int([0.36, 0.26, 0.58, 0.2, 0.76, 0.41][w] * 22050)
	pcm.resize(size * 2)
	var smooth = 0.0
	for i in size:
		var t = i / 22050.0
		var n = randf_range(-1.0, 1.0)
		smooth = lerpf(smooth, n, 0.19)
		var bass = sin(TAU * ([92, 122, 72, 182, 62, 83][w] * t + 1.5 * (1.0 - exp(-70 * t))))
		var v = (0.9 * bass + smooth * 1.55) * exp(-[17, 25, 10, 32, 7, 17][w] * t) + n * exp(-75 * t) + 0.34 * smooth * exp(-6 * t)
		if t > 0.072 and t < 0.105: v += 0.17 * n
		pcm.encode_s16(i * 2, int(tanh(1.55 * v) * 28000))
	var clip = AudioStreamWAV.new()
	clip.mix_rate = 22050
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = pcm
	return clip
func fire_weapon(id, p, melee):
	var w = p.weapon
	p.delay = (0.29 if roles[p.slot] == 4 else 0.41) if melee else PERIOD[w]
	if not melee:
		p.mags[w] -= 1
		arsenal.fired[p.slot][w] += 1
	var from = p.body.position + Vector3.UP * (0.99 if p.low else 1.55) + shoulder(p)
	var kit292 = bench292.kit(p)
	var silent292 = bench292.quiet(p)
	p.noise292 = 11.0 if silent292 or melee else (54.0 if int(kit292 / 3) % 3 == 1 else 42.0)
	p.loud = 0.34 if silent292 or melee else (2.04 if int(kit292 / 3) % 3 == 1 else 1.75)
	p.noise_point = from
	p.noise_tick = tick
	p.swing = 0.32
	if melee and p.heavy: p.delay = 0.68
	if melee and pack_blade[p.slot]: p.delay += 0.25
	p.report_id += 1
	var offset = p.shot_angle if not melee and id != local_id else Vector2(p.yaw, p.pitch)
	var axes = Basis(Vector3.UP, offset.x) * Basis(Vector3.RIGHT, offset.y)
	var skin = ""
	var normal = Vector3.ZERO
	var result = 0
	var endpoint = from - axes.z * (225.0 if w in [4, 10] else 105.0)
	var landed299 = false
	var damage01 = 0
	var critical01 = false
	var through02 = false
	if duel.enabled and rival.on and not melee: balance.add(p.slot, 0)
	var esp07 = p.get("esp", -1) if duel.enabled and not melee else -1
	var pellets = (11 if w == 7 else 9) if w in [2, 7] and not melee and esp07 != 2 else 1
	for j in pellets:
		var dir = -axes.z
		if not melee and phase == 5 and open_center:
			var speed = Vector2(p.body.velocity.x, p.body.velocity.z).length()
			var radius = ([0.0003, 0.00022, 0.008, 0.002, 8e-05, 0.0011, 0.00028, 0.013, 0.0006, 0.0015, 4e-05][w] + clampf(speed - 1.9, 0.0, 10.0) * (0.001 if w != 4 else 0.0027) + (0.029 if p.air else 0.0) + maxf(0.0, p.heat - 1.2) * 0.0029) * (0.64 if p.low else 1.0)
			if duel.enabled:
				var travel = clampf((speed - 1.0) / 7.0, 0.0, 1.25)

				if speed < 1.4 and not p.air: travel = 0.0
				var drag = maxf(0.0, p.heat - 1.35)
				radius = ([0.00032, 0.00021, 0.006, 0.0012, 8e-05, 0.0013, 0.00024, 0.011, 0.0004, 0.0014, 3e-05][w] + travel * armas.CORRER[w] + (armas.AIRE[w] if p.air else 0.0) + 0.0017 * drag) * (0.69 if p.low else 1.0)
				if esp07 == 2: radius = 0.0016 + travel * 0.004
				elif esp07 == 8: radius = maxf(radius, 0.017)
				dir += axes.x * sin(1.18 * p.heat) * drag * [0.0008, 0.0018, 0.0, 0.0011, 0.0, 0.0021, 0.0012, 0.0, 0.0018, 0.0014, 0.0][w]
				if not p.air and w in [1, 3, 5, 6, 8, 9]:
					radius *= 0.86 if p.heat < 1.5 else 1.0
					dir += axes.y * drag * [0.0, 0.00031, 0.0, -.00034, 0.0, 0.00081, 0.00042, 0.0, 0.0006, 0.00031, 0.0][w]
			if sala.active and not p.air and w in [1, 3, 5, 6, 8, 9]:

					if speed < 1.4 and p.heat < 1.55: radius *= 0.72
					elif p.heat > 3.2: dir += axes.y * 0.0013 * (p.heat - 3.2)
			var a = p.report_id * 2.39
			dir += (axes.x * sin(a) * radius + axes.y * (cos(a) * radius + maxf(0.0, p.heat - 1.3) * 0.0023))
			if j == 0: p.heat = minf(p.heat + [0.4, 0.93, 0.0, 0.73, 0.0, 1.1, 1.0, 0.18, 0.9, 0.65, 0.0][w], 6.0)
		elif not melee and w in [1, 3, 5, 6, 8, 9]:
			var drift23 = maxf(p.heat - .72, 0.0) * (0.61 if p.low else 1.0)
			if phase == 7: drift23 *= maxf(0.58, 1.0 - .02 * wild.t.level(p.slot, 2) - .18 * int(wild.packs[p.slot][50] > 0))
			dir += axes.x * sin(p.heat * 1.48) * drift23 * 0.0022 + axes.y * drift23 * (0.0015 if w == 3 else 0.002)
			p.heat = minf(p.heat + [0.0, 0.87, 0.0, 0.69, 0.0, 1.11, 0.96, 0.0, 1.18, 0.58, 0.0][w], 6.0)
		if not melee:
			dir = -axes.z + (dir + axes.z) * bench292.climb(kit292)
			if p.get("hand292", 0.0) > stage_time: dir += axes.x * sin(p.report_id * 1.9) * 0.007 + axes.y * 0.004
		if j > 0:
			var angle = j * TAU / float(pellets - 1)
			dir += (axes.x * cos(angle) + axes.y * sin(angle)) * (0.055 if j % 2 else 0.031) * (1.44 if w == 7 else 1.0)
		var transmission = 1.0
		var end = from + dir * (3.35 if melee else (225.0 if w in [4, 10] else 105.0))
		var hit = barriers292.trace(get_world_3d().direct_space_state, from, dir, from.distance_to(end), p.body.get_rid(), w, melee)
		if j == 0 and not melee: tactics292.pressure(p, from, end if hit.is_empty() else hit.position)
		if phase == 7 and wild.t.wild_shot(p, from, dir, from.distance_to(end if hit.is_empty() else hit.position)): continue
		if hit.is_empty(): continue
		if hit.collider.has_meta("tablon292"):
			var part292 = hit.collider.get_meta("tablon292")
			var ink292 = "glass299" if hit.collider.has_meta("cristal299") else ("steel" if barriers292.walls[int(part292 / 3)][2] else "timber")
			transmission = barriers292.damage(part292, w, melee)
			if j == 0:
				endpoint = hit.position; normal = hit.normal; skin = ink292
			if transmission <= 0.0: continue
			var behind292 = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(hit.position + dir * 0.022, end, 11, [p.body.get_rid(), hit.collider.get_rid()]))
			if behind292.is_empty(): continue
			if j == 0: effects27.impact(hit.position, hit.normal, ink292, quality.active)
			hit = behind292
		if hit.collider.has_meta("break24"):
			transmission *= crossing.punch(hit, w, melee)
			if j == 0:
				endpoint = hit.position
				normal = hit.normal
				skin = "steel" if crossing.glass[hit.collider.get_meta("break24")][2] else "timber"
			if transmission <= 0: continue
			hit = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(hit.position + dir * 0.018, end, 11, [p.body.get_rid(), hit.collider.get_rid()]))
			if hit.is_empty(): continue
		end = hit.position
		if j == 0 or (result == 0 and hit.collider.has_meta("bot")):
			endpoint = end
			normal = hit.normal
			skin = surface09(end)
		var dmg = (155 if roles[p.slot] == 4 else 96) if melee else [46, 31, 19 if from.distance_to(end) < 17 else 10, 24 if from.distance_to(end) < 22 else 13, 154, 39, 62, 22 if from.distance_to(end) < 11 else 8, 78, 21, 206][w]
		if not melee: transmission *= barriers292.attenuate(w, kit292, from.distance_to(end))
		if esp07 == 10 and transmission > 0.0: transmission = 1.0
		if melee and pack_blade[p.slot]: dmg = roundi(dmg * 1.43)
		if melee and p.heavy: dmg = roundi(dmg * 2.15)
		var b = hit.collider
		if b.has_meta("pieza13"):
			tren.disparo(p, b.get_meta("pieza13"))
			result = 1
			continue
		if phase == 7 and b.has_meta("player") and wild.t.rules[13]:
			var ally = peers.get(b.get_meta("player"))
			if ally and ally != p: hurt(ally, roundi(dmg * 0.55 * transmission))
		if phase == 7 and b.get_parent().has_meta("fort"):
			var fid = b.get_parent().get_meta("fort")
			if wild.t.d.built.has(fid) and wild.t.d.built[fid][0] == 3:
				wild.t.d.built[fid][3] = 0
				wild.t.change()
		if b.has_meta("blanco27") and duel.enabled and war.rule == 8:
			war.range_hit(b, end)
			result = 1
			skin = "steel"
			continue
		if b.has_meta("player") and phase == 5 and open_center:
			var enemy = peers.get(b.get_meta("player"))
			if enemy and war.enemy(enemy.slot, p.slot) and enemy.protect <= 0 and enemy.dead <= 0:
				var head = not melee and end.y - b.position.y > (0.92 if enemy.low else 1.45)
				var leg = not melee and end.y - b.position.y < (0.35 if enemy.low else 0.58)
				var arm = not melee and not head and not leg and absf((end - b.position).dot(b.basis.x)) > 0.255
				if not melee: tactics292.hit(enemy, 1 if head else (3 if leg else (2 if arm else 0)), true)
				var d = from.distance_to(end)
				if not melee:
					dmg = armas.dano(w, d, false) if duel.enabled else [35, 36, 17 if d < 14 else 8, 26 if d < 20 else 18, 98, 39, 49, 21 if d < 12 else 7, 64, 21 if d < 20 else 14, 114][w]
					if head: dmg = armas.dano(w, d, true) if duel.enabled else [93, 108, 32, 68, 169, 97, 123, 27, 131, 63, 185][w]
					elif leg: dmg = roundi(dmg * 0.72)
					elif arm: dmg = roundi(dmg * 0.87)
					if esp07 == 2: dmg = armas.dano_unica(d, head)
					if not duel.enabled: dmg = roundi(dmg * 1.58)
				elif duel.enabled: dmg = 112 if p.heavy else 58
				dmg = maxi(1, roundi(dmg * transmission * (war.power if duel.enabled else 1.0)))
				skin = "critical" if head else "flesh"
				if duel.enabled:
					war.hits[p.slot] += 1
					war.combat_until = stage_time + 3.8
					direction24(enemy, from)
					duel.flag.mark(p, enemy)
					squad.damage(p, enemy, dmg)
				var was299 = enemy.hp
				hurt(enemy, dmg)
				if sala.active:
					damage01 += maxi(0, was299 - maxi(enemy.hp, 0))
					critical01 = critical01 or head
					through02 = through02 or transmission < 0.999
				if duel.enabled and rival.on:
					balance.add(p.slot, 2, maxi(0, was299 - enemy.hp))
					if not melee and not landed299:
						landed299 = true
						balance.add(p.slot, 1)
				result = maxi(result, 1)
				if enemy.hp <= 0:
					if not melee: arsenal.score[p.slot][w] += 1
					p.kills += 1
					duel.kill(p, enemy, "Filo" if melee else TYPE[w], head)
					result = 2
		if b.has_meta("bot"):
			if phase == 5 and not open_center and b.position.x * p.body.position.x < 0: continue
			var k = b.get_meta("bot")
			if mobs.has(k) and mobs[k].team != team[p.slot] and mobs[k].dead <= 0:
				var headshot = end.y > b.position.y + (0.47 if k != BOSS else 1.16) and not melee
				if headshot: dmg = roundi(dmg * 1.55)
				skin = "critical" if headshot else ("steel" if phase == 4 else "flesh")
				result = maxi(result, 1)
				var foe = mobs[k]
				if not melee and phase != 4:
					var limb = 3 if end.y - b.position.y < -.39 else (2 if absf((end - b.position).dot(b.basis.x)) > 0.335 else 0)
					tactics292.hit(foe, 1 if headshot else limb)
					dmg = maxi(1, roundi(dmg * transmission * (0.86 if limb == 3 and not headshot else 1.0)))
				if phase == 7:
					foe.search = from
					wild.t.xp(p.slot, 2)
					if foe.trial == 7 and not headshot: dmg = roundi(dmg * 0.47)
					wild.director.damage(foe)
					if headshot: dmg = roundi(dmg * 1.52)
					if melee and p.heavy:
						foe.stun = 0.81
						foe.wind = 0.0
				if phase == 9: dmg = tren.golpe(foe, from, dmg, melee)
				if phase in [2, 8] and ecos.active: dmg = ecos.enemy.damage(foe, from, dmg, headshot)
				if phase == 1 and k != BOSS:
					foe.search = from
					foe.remember = 4.0
					if melee and p.heavy:
						foe.stun = 0.95
						foe.wind = 0.0
						foe.block = false
						foe.dash = 0.0
					elif foe.block and end.y < b.position.y + 0.43 and end.y > b.position.y - .61 and (-b.basis.z).dot((from - b.position).normalized()) > 0.31:
						dmg = maxi(2, roundi(dmg * 0.28))
						foe.tone = 0.35
						skin = "block"
				if b.has_meta("rig") and (melee or not foe.get("zone292", 0)): b.get_meta("rig").impact10 = 1 if headshot else (2 if melee or w in [2, 4] else 0)
				if hurt_mob(k, dmg):
					if phase != 4: p.kills += 1
					if not melee: arsenal.score[p.slot][w] += 1
					result = 2
	var mark = p.request09 if not melee else 0
	shot_fx(serial, id, p.report_id, mark, from, endpoint, result, melee, w, skin, normal, damage01, critical01, through02)
	if mode == "host": shot_fx.rpc(serial, id, p.report_id, mark, from, endpoint, result, melee, w, skin, normal, damage01, critical01, through02)
@rpc("authority", "call_remote", "reliable", 4)
func shot_fx(ver: int, id: int, number09: int, request_id: int, from: Vector3, end: Vector3, hit: int, melee: bool, w: int, skin: String, normal: Vector3, damage01: int = 0, critical01: bool = false, through02: bool = false):
	if ver != serial or busy or not is_instance_valid(arena) or not is_instance_valid(cam): return
	if number09 <= seen_shots.get(id, 0): return
	seen_shots[id] = number09
	var own = id == local_id
	var quiet292 = peers.has(id) and bench292.quiet(peers[id])
	if not melee:
		if not quiet292: amb23.startled(from)
		barriers292.acoustics(from, end, skin, quiet292)
	if duel.enabled and from.distance_squared_to(cam.position) < 625: war.combat_until = stage_time + 3.5
	if own:
		confirmed += 1
		last_contact = end
		if melee:
			special = 0.24
			play("edge", -8)
		elif mode == "client" and request_id > 0:


			for req in pending_shots.keys():
				if req <= request_id: pending_shots.erase(req)
		else: kick(w)
		if hit:
			if sala.active and damage01 > 0: visor09.confirm01(damage01, critical01, through02)
			visor09.ping(2 if hit == 2 else (3 if skin == "block" else (4 if skin == "critical" else 1)))
			play("down" if hit == 2 else ("rack" if skin == "block" else "hit"), -11)
			if skin == "critical": play("casco27", -10)
			if hit == 2 and not sala.active: tell("✓   Blanco" if phase == 4 else "✦   Baja confirmada", 0.66)
	elif from.distance_to(cam.position) < 96:
		if duel.enabled and peers.has(id) and not melee: peers[id].shot22 = stage_time
		var muted292 = not melee and quiet292
		cue("edge" if melee else ("w9" if muted292 else "w" + str(w)), from, -20 if muted292 else -7)
	if skin != "" and end.distance_to(cam.position) < 36:
		cue("flesh" if skin == "critical" else ("steel" if skin == "glass299" else skin), end, -9 if skin == "block" else -13)
		if not hit and not barriers292.near_panel(end): mark09(end, normal, skin)
	if not own and not melee and from.distance_to(cam.position) > 3.0:
		var pass_by = Geometry3D.get_closest_point_to_segment(cam.position, from, end)
		var gap = pass_by.distance_to(cam.position)
		if gap < 1.55:
			cue("snap", pass_by, -9)
			visor09.danger(from - cam.position, yaw, gap < 0.51)
	if from.distance_to(cam.position) > 100: return
	if not melee:
		var src = muzzle.global_position if own and is_instance_valid(muzzle) else from
		if src.distance_to(end) > 1: tracer(src, src.lerp(end, 0.72), "ffce65")
		if not quiet292: efectos07.disparo(src, (end - src).normalized(), w, own, quality.active)
	if skin != "" and end.distance_to(cam.position) < 60:
		effects27.impact(end, normal, skin, quality.active)
		efectos07.golpe(end, normal, skin, quality.active, end.distance_to(cam.position) < 14.0)
func tracer(a, b, c):
	if a.distance_to(b) < 0.1 or a.distance_to(cam.position) > 85: return
	effects27.line(a, b, c)
@rpc("authority", "call_remote", "unreliable", 4)
func bolt(a: Vector3, b: Vector3, f: int):
	if not is_instance_valid(arena): return
	tracer(a, b, ["55f3ff", "ffce65", "ffce65"][f])
	if b.distance_to(cam.position) < 8: play("shot", -22)
const BOSS = 400
const ESCOLTA_A = 390
const ESCOLTA_B = 391
func cubierta():
	return phase == 1 and (mobs.has(ESCOLTA_A) or mobs.has(ESCOLTA_B))
func escort(boss):
	boss.last_stand = true
	boss.skill = maxf(3.0, boss.skill)
	var center = DOMAINS[boss.trial - 1]
	for j in 2:
		var spot = arena.free_place(center + Vector3(7 if j else -7, 0, 1 + j * 2))
		mob(ESCOLTA_A + j, spot, j, 2)
		mobs[ESCOLTA_A + j].max = guardianes.escolta(self)
		mobs[ESCOLTA_A + j].hp = mobs[ESCOLTA_A + j].max
	announce("¡Escoltas!   /   Elimínalos para debilitar al guardián")

const GUARDIAN = ["Bren, el Quebrarrocas", "Nara, la Cazadora", "Vark, el último guardián"]
const COURTS = ["Aserradero", "Vado del río", "Santuario"]
const CACHES = [Vector3(-42, 0, 30), Vector3(42, 0, -30), Vector3(-42, 0, -30), Vector3(42, 0, 30)]
const DOMAINS = [Vector3(-14, 0, 52), Vector3(24, 0, 12), Vector3(-25, 0, -35)]
var shard = Vector3.ZERO
var prism
var circles = []
var last_signal = -1
var refuel = 0.0
func number():
	return int(bool(flags & 1)) + int(bool(flags & 2)) + int(bool(flags & 4))
func build_ring():
	var ring = Node3D.new()
	arena.add_child(ring)
	for j in 24:
		var a = TAU * j / 24
		var line = arena.block(ring, Vector3(sin(a), 0, cos(a)), Vector3(0.236, 0.055, 0.035), "ffce65")
		line.rotation.y = a
	ring.hide()
	return ring
var mando = preload("res://Director22.gd").new()
func start_round(n):
	if wave != -1 or phase != 1 or n != number(): return
	expedition.safe_until05 = stage_time + 12.0
	mando.reset()
	saved_convoy = convoy
	checkpoint = [null, null, null, null]
	for o in peers.values():
		checkpoint[o.slot] = [o.mags.duplicate(), o.stock.duplicate(), o.kit, o.kills, o.unlock, o.weapon, o.loot, grenades[o.slot]]
	wave = 0
	refuel = 0.0
	for p in peers.values():
		give(p, 1 if n == 0 else 2)
		p.stock[1] += 42 + 24 * n
		p.stock[0] += 12
		p.mags[0] = CAP[0]
		if n == 0: p.kit = maxi(1, p.kit)
	preparing = true
	timer = 5.0
	announce("Ronda %d   /   Tienen cinco segundos para tomar posición." % (n + 1))
func order_pack(n):
	var strength = [[10, 15, 20], [17, 24, 32], [24, 34, 44], [32, 46, 60]][clampi(peers.size() - 1, 0, 3)][n]
	strength = roundi(strength * [0.82, 1.0, 1.12, 1.23][expedition.difficulty])
	reserves = (strength + 1) / 2 if wave == 0 else strength / 2
	emitted = 0
	deploy(n)
func deploy(n):
	var available = mini(reserves, mini(13, 5 + peers.size() * 2) - mobs.size())
	if available <= 0: return
	var jobs = [[0, 1, 2, 3, 5, 6], [3, 1, 0, 4, 2, 5], [2, 0, 1, 5, 6, 3], [3, 0, 4, 1, 2, 6], [0, 6, 1, 3, 4, 2], [5, 0, 3, 4, 6, 1]][2 * n + wave]
	for j in available:
		var id = 1000 + 200 * n + wave * 80 + emitted
		var spawn = DOMAINS[n]
		var best_score = -INF
		for tries in 14:
			var angle = emitted * 2.4 + wave * PI + 0.57 * tries + field_seed % 13 * 0.15
			var candidate = arena.free_place(LOC[n] + Vector3(sin(angle), 0, cos(angle)) * (13.0 + emitted % 4 * 2.0))
			if candidate.distance_to(LOC[n]) > 26: continue
			var score = 30.0
			for player in peers.values():
				if player.dead > 0: continue
				var origin = player.body.position + Vector3.UP * 1.4
				var delta = candidate - origin
				var dist = delta.length()
				var seen = Vector3.FORWARD.rotated(Vector3.UP, player.yaw).dot(delta.normalized()) > 0.46 and clear(origin, candidate)
				score = minf(score, dist - (16 if seen else 0) - (32 if dist < 9 else 0))
			for other in mobs.values():
				if candidate.distance_squared_to(other.body.position) < 5.0: score -= 13
			if score > best_score:
				best_score = score
				spawn = candidate
			if score >= 12: break
		var job = expedition.choose(jobs[emitted % jobs.size()], emitted)
		mob(id, spawn, 2 if job == 4 else (1 if job in [1, 5] else 0), 2)
		guard_pack(id, job)
		mobs[id].cool = 1.05 + 0.1 * j
		mobs[id].flank = 0.0
		mobs[id].turn_cd = 0.0
		mobs[id].remember = 8.0
		emitted += 1
		reserves -= 1
	next_spawn = mando.cadence
func forest_update(dt):
	if wave < 0 or wave > 2: return
	var n = number()
	if preparing:
		timer = maxf(0.0, timer - dt)
		if timer <= 1e-05:
			timer = 0.0
			preparing = false
			order_pack(n)
			announce("¡Contacto!   /   Primera patrulla")
		return
	siege20(dt)
	if reserves > 0:
		next_spawn -= dt
		if mando.rest <= 0 and (mobs.is_empty() or (next_spawn <= 0 and mobs.size() <= maxi(2, peers.size() + (2 if mando.state == "asedio" else 1)))):
			deploy(n)
	if refuel >= 0: refuel += dt
	if refuel > 33:
		announce("La caja del puesto vuelve a tener munición.")
		refuel = -1.0

	if not mobs.is_empty() or reserves > 0 or mando.rest > 0.0: return
	if timer <= 0:
		timer = 5.2
		announce("Se acerca otra patrulla…" if wave == 0 else "Algo se mueve entre los árboles…")
	timer -= dt
	if timer <= 0:
		timer = 0
		wave += 1
		if wave == 1: order_pack(n)
		else:
			mob(BOSS, arena.free_place(DOMAINS[n] + Vector3(0, 0, 4)), 1 if n == 1 else 0, 2, n + 1)
			announce(GUARDIAN[n] + "   /   Observa su arma y esquiva")
func take_shard(id):
	var n = number()
	flags |= 1 << n
	wave = -1
	timer = 0.0
	shard = Vector3.ZERO
	for o in peers.values():
		o.stock[1] += 36
		o.kit += 1
	diary.save(self, true)
	var saved = " · Error al guardar" if diary.fault else (" · Guardado" if diary.active and not in_test else "")
	announce("Fragmento %d de 3" % (n + 1) + saved)
func travel(m, goal, dt, speed):
	if m.get("leg292", 0.0) > stage_time: speed *= 0.57
	var pos = m.body.position
	m.repath -= dt
	if m.repath <= 0:
		m.repath = (0.61 if pos.distance_to(goal) > 20.0 else 0.32) + float(m.body.get_meta("bot") % 4) * 0.04
		var stalled = pos.distance_to(m.get("progress", Vector3(0, -100, 0))) < 0.56 and pos.distance_to(goal) > 1.6
		m.progress = pos
		if stalled: m.grid_until = stage_time + 2.5
		var grid = stage_time < m.get("grid_until", -1.0)
		m.route = arena.path(pos, goal) if grid else arena.route_for(pos, goal)
		if m.route.size() > 1:
			var first = m.route[0]
			if not grid or Vector3(first.x, pos.y, first.y).distance_to(pos) < 0.8: m.route.remove_at(0)
	var dest = goal
	while not m.route.is_empty():
		var key = m.route[0]
		dest = Vector3(key.x, pos.y, key.y)
		if dest.distance_to(pos) > 0.19: break
		m.route.remove_at(0)
	dest.y = pos.y
	if dest.distance_to(pos) < 0.11: return
	var next = pos.move_toward(dest, speed * dt)
	if not clear(pos, next):
		m.grid_until = stage_time + 2.25
		m.repath = minf(m.repath, 0.12)
		return
	m.body.rotation.y = lerp_angle(m.body.rotation.y, atan2(pos.x - next.x, pos.z - next.z), 1.0 - exp(-13.0 * dt))
	if phase == 2: next.y = 1.06 + clampf((absf(next.x) - 23.0) * 0.22, 0.0, 0.66)
	m.body.position = (arena.tierra(next) + Vector3.UP * 1.06) if phase in [1, 7] else next
func clear(a, b):
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 4)).is_empty()
func quake22(point):
	shake20(point, serial)
	if mode == "host": shake20.rpc(point, serial)
func special_attack(m, focus, dt):
	var n = m.get("move297", m.trial - 1)
	var pos = m.body.position
	m.skill -= dt
	if m.dash > 0:
		var step = minf(dt, m.dash) * 20.0
		m.dash = maxf(0.0, m.dash - dt)
		if not clear(pos, pos + m.heading * (step + 0.85)):
			m.dash = 0.0
			if m.crushed.is_empty(): m.open297 = 2.35
		else: m.body.position = arena.tierra(pos + m.heading * step) + Vector3.UP * 1.06
		for p in peers.values():
			if p.dead > 0 or p.slot in m.crushed: continue
			var q = p.body.position + Vector3.UP * 0.83
			if q.distance_to(m.body.position) < 2.54 and clear(m.body.position, q):
				hurt(p, 79)
				m.crushed.append(p.slot)
		if m.dash <= 0:
			m.repath = 0.0
			quake22(arena.tierra(m.body.position))
		return true
	if m.warn > 0.0:
		spot(m, m.mark, dt)
		m.warn = maxf(0.0, m.warn - dt)
		if m.warn > 0: return true
		m.cool = 1.46
		m.swing = 0.48
		if n == 2:
			m.dash = 0.89
			m.crushed = []
			return true
		var impact = m.mark if n == 1 else arena.tierra(pos + m.heading * 2.0)
		quake22(impact)
		var hits297 = 0
		if n == 0: guardianes.romper(self, m)
		if n == 1:
			bolt(pos + Vector3.UP, m.mark, 2)
			if mode == "host": bolt.rpc(pos + Vector3.UP, m.mark, 2)
		for p in peers.values():
			var q = p.body.position + Vector3.UP * 0.85
			var v = q - (pos if n == 0 else m.mark)
			var ground = Vector3(v.x, 0, v.z)
			if ground.length() > m.radius or not clear(pos if n == 0 else m.mark + Vector3.UP, q): continue
			if n == 0 and (ground.normalized().dot(m.heading) < 0.61 or v.y > 1.12): continue
			hurt(p, 68 if n == 0 else 63)
			hits297 += 1
		if n == 0 and hits297 == 0: m.open297 = 1.48
		if m.trial == 2: guardianes.cambiar_flanco(self, m)
		return true
	if m.skill > 0 or not focus or not clear(pos, focus.body.position + Vector3.UP): return false
	var offset = focus.body.position - pos
	offset.y = 0
	n = guardianes.tecnica(m, offset.length())
	if offset.length() > [10.0, 32.0, 21.0][n]: return false
	m.move297 = n
	m.prev297 = m.get("focus297", 0)
	m.heading = offset.normalized() if offset.length() > 0.1 else Vector3.FORWARD
	m.radius = [9.6, 4.8, 17.8][n]
	m.mark = arena.tierra(guardianes.anticipar(self, m, focus) if n == 1 else pos + m.heading * m.radius)
	m.warn = 2.5
	m.skill = 10.0 if m.last_stand else 12.0
	if m.get("step27", 1) == 3:
		m.chain27 = not m.get("chain27", false)
		m.warn = 1.83 if m.chain27 else 1.52
		m.skill = 3.28 if m.chain27 else 8.4
	m.repath = 0.0
	return true
func battle_ai(k, m, dt):
	var pos = m.body.position
	var forest = phase == 1
	var boss = forest and k == BOSS
	if forest and not boss:
		hunt(k, m, dt)
		return
	var healing = m.kind == 2
	var objective = Vector3.ZERO if forest else goal_for(m, k)
	var target = null
	var target_key = -1
	var best = 300.0 if forest else (30.0 if healing else 40.0)
	for p in peers.values():
		if phase == 5 and not open_center and team[p.slot] != m.team: continue
		if p.dead > 0 or (team[p.slot] == m.team) != healing or (healing and p.hp >= VIDA): continue
		var d = pos.distance_to(p.body.position + Vector3.UP)
		if d < best and (forest or healing or clear(pos, p.body.position + Vector3.UP * (0.72 if p.low else 1.14))):
			best = d
			target = p
	if not forest:
		for j in mobs:
			var o = mobs[j]
			if not open_center and o.team != m.team and (o.team != 2 or o.trial != m.team): continue
			if j == k or o.dead > 0 or (o.team == m.team) != healing or (healing and o.hp >= o.max): continue
			var d = pos.distance_to(o.body.position)
			if d < best and (healing or clear(pos, o.body.position)):
				best = d
				target = o
				target_key = j
	if not forest:
		var command_now = commands[m.team]
		if command_now == 5 or (command_now == 3 and pos.distance_to(objective) > 11) or (command_now == 4 and target and target.body.position.distance_to(objective) > 10.0):
			target = null
		if command_now < 3 and pos.distance_to(objective) > 12 and best > 7.0 and open_center: target = null
		if not target and pos.distance_to(objective) < 1.35: return
	if boss:
		instinct.boss(m)
		if guardianes.recuperar(self, m, dt): return
		target = guardianes.elegir(self, m, dt, target)
		if target: best = pos.distance_to(target.body.position + Vector3.UP)
	if boss and special_attack(m, target, dt): return
	if not target and forest: return


	m.cool -= dt
	var pace = [5.7, 4.2, 4.6][m.kind]
	if forest: pace = [6.45, 4.85][m.kind] + number() * 0.32
	if boss: pace = [6.95, 5.45, 7.4][m.trial - 1]
	if target:
		var aim = target.body.position + (Vector3.UP * (0.75 if target.low else 1.14) if target_key < 0 else Vector3.ZERO)
		var reach = [2.55, 21.5, 13.0][m.kind] if not boss else [3.6, 29.0, 3.95][m.trial - 1]
		if best < reach and clear(pos, aim):
			m.body.rotation.y = atan2(pos.x - aim.x, pos.z - aim.z)
			if m.cool <= 0:
				m.cool = [1.07, 1.72, 1.6][m.kind]
				if forest and not boss: m.cool = 1.3 if m.kind == 0 else 1.91
				if boss: m.cool = [1.36, 1.6, 1.32][m.trial - 1] * (0.81 if m.last_stand else 1.0)
				var damage = [22, 14, 0][m.kind] if not boss else [29, 21, 32][m.trial - 1]
				if forest and not boss: damage = [16, 12][m.kind] + number()
				if healing: target.hp = mini(target.hp + 19, VIDA if target_key < 0 else target.max)
				elif target_key >= 0: hurt_mob(target_key, [35, 21, 0][m.kind])
				else: hurt(target, damage)
				m.swing = 0.32
				if m.kind != 0:
					bolt(pos, aim, m.team)
					if mode == "host": bolt.rpc(pos, aim, m.team)
				elif pos.distance_to(cam.position) < 7: play("melee", -12)
			return
		objective = aim
	travel(m, objective, dt, pace)
func think(dt):
	if phase in [1, 2]:
		mando.step(self, dt)
		instinct.pulse(dt)
	for k in mobs.keys():
		if not mobs.has(k): continue
		var m = mobs[k]
		if m.dead > 0:
			m.dead -= dt
			if m.dead <= 0:
				m.hp = m.max
				m.body.position = m.origin
				m.body.collision_layer = 2
				m.body.show()
			continue
		if phase == 4: continue
		m.swing = maxf(0.0, m.swing - dt)
		if phase == 2: hollow(k, m, dt)
		elif phase == 5 and m.team == 2: sentinel(k, m, dt)
		else: battle_ai(k, m, dt)
	if phase in [1, 2]: mando.separate(self)
func simulate(id, p, dt):
	var b = p.body
	p.protect -= dt
	if p.dead > 0:
		if phase == 5 and lives[p.slot] <= 0: return
		p.dead -= dt
		p.shoot = false
		p.bash = false
		p.jump = false
		if p.dead <= 0:
			if phase == 5 and open_center and not respawning[p.slot]:
				spend_life(p)
				return
			respawning[p.slot] = false
			b.position = spawnpoint(p.slot)
			b.collision_layer = 8
			b.velocity = Vector3.ZERO
			p.hp = VIDA
			p.stagger23 = 0.0
			p.stock[0] = maxi(p.stock[0], 12)
			if phase in [1, 2, 5, 8, 9]:
				p.mags = CAP.duplicate()
				p.stock[1] = maxi(p.stock[1], 24)
			p.protect = 3
			if phase == 7: wild.return_home(p)
		return
	p.age += dt
	if p.age > 0.35: p.dir = Vector2.ZERO
	p.rest -= dt
	p.heat = maxf(0.0, p.heat - ((13.4 if p.dir.length_squared() < 0.04 else 9.5) if p.delay < -.065 else 3.7) * dt)
	if sala.active and p.delay <= 0.016 and not p.shoot and p.dir.length_squared() < 0.04 and not p.air:
		p.heat = maxf(0.0, p.heat - 4.6 * dt)
	if phase != 7 and p.rest <= 0 and p.hp < (78 if phase in [1, 2] else VIDA) and tick % 9 == 0 and not duel.enabled and not (phase == 5 and open_center): p.hp += 1
	move_actor(p, dt)
	if p.act in [3, 5] or p.stagger23 > 0.18:
		p.shoot = false
		p.jump = false
		return
	p.model.rotation.y = p.yaw
	p.delay -= dt
	if duel.enabled: armas.avanzar(id, p)
	p.trigger_window = 0.11 if p.shoot else p.trigger_window - dt
	if phase == 4: p.stock[p.weapon] = CAP[p.weapon] * 6
	var w = p.weapon

	if w == 2 and p.shoot and p.load > 0.0 and p.mags[2] > 0 and p.delay <= 0:
		p.load = 0.0
		p.trigger_window = 0.12
	if phase == 7 and wild.t.d.tools[p.slot] and (p.shoot or p.bash) and p.delay <= 0:
		wild.t.tool_shot(p)
		p.shoot = false; p.bash = false
		return
	if p.bash and p.delay <= 0:
		p.load = 0
		fire_weapon(id, p, true)
		p.heavy = false
	elif p.load > 0:
		p.load -= dt
		if p.load <= 0:
			var count = mini(CAP[w] - p.mags[w], p.stock[w])
			if w == 2: count = mini(count, 1)
			p.stock[w] -= count
			p.mags[w] += count
			if w == 2 and p.mags[w] < CAP[w] and p.stock[w] > 0: p.load = reload_period(p)
	elif (p.reload or (p.shoot and p.mags[w] == 0)) and p.stock[w] > 0 and p.mags[w] < CAP[w]:
		p.load = reload_period(p)
	elif p.trigger_window > 0 and p.delay <= 0 and p.mags[w] > 0 and not (phase == 7 and wild.t.d.tools[p.slot]):
		fire_weapon(id, p, false)
		p.trigger_window = 0
	p.jump = false
	p.reload = false
	p.shoot = false
	p.bash = false

func update_phase(dt):
	stage_time += dt
	arsenal.tick(dt)
	if phase == 8:
		if ecos.turn.polling():
			ecos.turn.decide()
			return
		for id in peers: simulate(id, peers[id], dt)
		ecos.tick(dt)
		return
	if phase == 9:
		for id in peers: simulate(id, peers[id], dt)
		tren.paso(dt)
		return
	if phase == 7:
		wild.tick(dt)
		return
	if phase in [1, 2]: expedition.tick(dt)
	for j in seats(): slot_cool[j] -= dt
	if duel.enabled:
		for j in seats(): gear_timer[j] -= dt
		crossing.sample()
		duel.tick(dt)
		return
	if phase == 1 and rescue(dt): return
	for id in peers: simulate(id, peers[id], dt)
	if tick % 4 == 0: think(dt * 4)
	if phase == 1:
		arrows(dt)
		forest_update(dt)
	for j in seats(): gear_timer[j] -= dt
	if phase == 2:
		ringing10 = maxf(0.0, ringing10 - dt)
		metro_state(dt)
	if phase == 2 and wave >= 0 and wave < 2:
		timer -= dt
		if timer <= 0:
			wave += 1
			if wave == 1:
				timer = 6.5
			else: announce("Se requieren dos operadores por circuito.")
	if phase == 4:
		timer -= dt
		var ready = true
		for n in roster.values():
			if not locked[n]: ready = false
		ready_time = ready_time + dt if ready else 0.0
		if timer <= 0 or ready_time > 2:
			if classic:
				advance(5)
			else:
				duel.rewards = [bool(flags & 64), bool(flags & 128)]
				if mode == "solo": team = [team[0], 1 - team[0], team[0], 1 - team[0]]
				duel.story = true
				duel.flag.rules = duel.flag.preferred
				duel.enabled = true
				duel.begin(true)
	elif phase == 5: claim(dt)
func _physics_process(dt):
	if sala.active:
		sala.step(dt)
		if phase < 0: return
	if not (mode == "solo" and ui.pause.visible):
		var ease299 = EASE299[weapon299] if weapon299 >= 0 else 14.0
		rise *= exp(-ease299 * dt)
		torque *= exp(-(ease299 + 2.0) * dt)
	if mode == "menu": return
	if mode == "connecting":
		connect_time -= dt
		if connect_time < 0: failure()
		return
	if busy or phase < 0 or not room_link_ready(): return
	tick += 1
	if pending != paciente: paciencia(pending)
	if mode != "client":
		pending = (false in ack.values()) or (mode == "host" and roster.size() < (wild.number if phase == 7 else (war.expected if duel.enabled else cupo())) and phase not in [0, 6])
		if not pending and ui.loadbox.visible: release_load()
	if phase == 7 and wild.rescued: pending = false
	if not pending and not (mode == "solo" and ui.pause.visible):
		if duel.enabled and rival.on and phase == 5:
			rival.step(dt)
			if sector.applied > 0: sector.update_lights(sector.bits())
		while not order_queue.is_empty():
			var o = order_queue.pop_front()
			interact(o[0], o[1])
			if busy: return
		if peers.has(local_id):
			var dir = Vector2.ZERO
			if not ui.pause.visible and not (phase == 7 and wild.t.ui.panel.visible):
				dir = Vector2(int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)), int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W)))
			var low = Input.is_key_pressed(KEY_CTRL) and not ui.pause.visible
			var tilt = 0
			if phase in [1, 2, 5, 7, 9] and not ui.pause.visible and not Input.is_key_pressed(KEY_B): tilt = int(Input.is_physical_key_pressed(KEY_X)) - int(Input.is_physical_key_pressed(KEY_Z))
			var run = running_key()
			if sala.active and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or trigger or fire or ui.pause.visible): run = false
			if duel.enabled:
				var using = Input.is_physical_key_pressed(KEY_E) and not ui.pause.visible and duel.is_live()
				if using != use_pressed or (using and tick % 6 == 0): order(90 if using else 91)
				use_pressed = using
				if not duel.is_live(): fire = false
			var auto = trigger27(peers[local_id], dt)
			if phase == 7 and wild.t.ui.panel.visible: run = false; fire = false; auto = false; low = false
			if mode == "client":


				var code05 = int(dir.x + 1) + int(dir.y + 1) * 3 + 9 * int(run) + 18 * int(low) + 36 * (tilt + 1)
				var changed05 = code05 != last_move05
				var aim05 = Vector2(yaw, pitch)
				if changed05 or tick - next_move05 >= 6 or (tick - next_move05 >= 2 and aim05 != last_aim05):
					motion.rpc_id(1, serial, dir, yaw, pitch, run, low, tilt)
					last_move05 = code05
					next_move05 = tick
					last_aim05 = aim05
				transmit(peers[local_id], jump, fire or auto, reload_now, dt)
			else:
				peers[1].wants_low = low
				peers[1].tilt = tilt
				if fire or auto: ticket += 1
				take_input(1, dir, wrapf(yaw + torque, -PI, PI), clampf(pitch + rise, -1.43, 1.43), run, jump, fire or auto, reload_now)
				update_phase(dt)
			jump = false
			fire = false
			reload_now = false
	if mode == "host" and tick % (sala.rate() if sala.active else 3) == 0 and (sala.humans.size() > 1 if sala.active else roster.size() > 1) and not busy and phase != 6: broadcast()
var last_move05 = -1
var next_move05 = -30
var last_aim05 = Vector2.ZERO
var strafe05 = 0.0
var brake05 = 0.0
var headroom05: PhysicsShapeQueryParameters3D
func can_stand05(b):


	if headroom05 == null:
		var top = CapsuleShape3D.new()
		top.radius = 0.388
		top.height = 1.456
		headroom05 = PhysicsShapeQueryParameters3D.new()
		headroom05.shape = top
		headroom05.collision_mask = 1
	var center = b.get_child(0).position
	center.y = 1.13
	headroom05.transform = Transform3D(Basis.IDENTITY, b.to_global(center))
	return b.get_world_3d().direct_space_state.intersect_shape(headroom05, 1).is_empty()
func step05(b, remaining):


	var t = b.global_transform
	var up = Vector3.UP * 0.235
	if b.test_move(t, up): return
	t.origin += up
	if b.test_move(t, remaining): return
	t.origin += remaining
	var hit = KinematicCollision3D.new()
	if not b.test_move(t, Vector3.DOWN * 0.247, hit): return
	if hit.get_normal().y < 0.68 or hit.get_travel().y < -.231: return
	b.global_position = t.origin + hit.get_travel()
	b.apply_floor_snap()
func stance(p, low):
	if p.low == low: return
	p.low = low
	var shape = p.body.get_child(0)
	shape.shape.height = 1.18 if low else 1.86
	shape.position.y = shape.shape.height * 0.5
@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func motion(ver: int, dir: Vector2, az: float, el: float, run: bool, low: bool, tilt: int):
	var id = multiplayer.get_remote_sender_id()
	if mode == "host" and ver == serial and peers.has(id) and dir.is_finite() and is_finite(az) and is_finite(el):
		take_input(id, dir.limit_length(1.0), az, el, run, false, false, false)
		peers[id].wants_low = low
		peers[id].tilt = clampi(tilt, -1, 1) if phase in [1, 2, 5, 7, 9] else 0
func broadcast():
	var ps = { }
	for id in peers:
		var p = peers[id]
		ps[id] = [p.body.position, p.yaw, p.hp, p.dead, p.load, p.weapon, p.mags, p.stock, p.unlock, p.kit, p.loot, p.kills, p.low, p.act, p.lean, p.vigor, p.air, p.swing, p.charge, p.loud, p.pitch, p.heat, p.sprint, p.protect, p.stagger23, p.push23, p.get("zone292", 0), p.get("leg292", 0.0), p.get("hand292", 0.0), gancho.fila(p), armas.fila(p)]
	var ms = { }
	for k in mobs:
		var m = mobs[k]
		ms[k] = [m.body.position, m.body.rotation.y, m.team, m.kind, m.hp, m.dead, m.trial, m.max, m.warn, m.mark, m.radius, m.swing, m.job, m.wind, m.block, m.dash, m.rage, m.tone, m.get("throwing", false), m.get("dormant", false), m.get("ward", 0.0), m.body.get_meta("rig").impact10 if m.body.has_meta("rig") else 0, m.get("zone292", 0), m.get("yield292", false), m.get("role292", 0)]
		if phase == 1 and k == BOSS: ms[k].append_array([m.get("move297", m.trial - 1), m.get("open297", 0.0)])
	var packet = var_to_bytes([roster, pending, team, locked, flags, wave, timer, stage_time, wallets, troops, points, ps, ms, roles, shard, refuel, ownership, occupation, commands, captain, rally, wipe, field_seed, veteran, convoy, preparing, [reserves, circuit, seal, lives, respawning, open_center, grenades, pack_blade, elimination, rival_lives, contract10, ringing10, duel.pack(), warning20, arsenal.pack(), last24.pack(), crossing.pack(), expedition.pack(), wild.pack(), relatos(), barriers292.hp, pulsa.pack(), file02]])
	var payload = packet.compress(FileAccess.COMPRESSION_ZSTD)
	if payload.size() <= LIMIT23:
		snapshot.rpc(serial, tick, packet.size(), payload)
	else:
		var total = ceili(float(payload.size()) / LIMIT23)
		for j in total:
			part23.rpc(serial, tick, packet.size(), j, total, payload.slice(j * LIMIT23, (j + 1) * LIMIT23))



const LIMIT23 = 1136
var fragments23 = { }
func assemble23(seq, length, j, total, part):
	if length < 1 or length > 65536 or total < 2 or total > 58 or j < 0 or j >= total: return null
	if part.size() > LIMIT23 or part.is_empty() or (j < total - 1 and part.size() != LIMIT23): return null
	if not fragments23.has(seq):
		if fragments23.size() >= 3:
			var first = fragments23.keys().min()
			if first > seq: return null
			fragments23.erase(first)
		fragments23[seq] = { "count": total, "length": length, "chunks": { } }
	var group = fragments23[seq]
	if group.count != total or group.length != length: return null
	group.chunks[j] = part
	if group.chunks.size() < total: return null
	var data = PackedByteArray()
	for i in total: data.append_array(group.chunks[i])
	fragments23.erase(seq)
	return data
@rpc("authority", "call_remote", "unreliable", 3)
func part23(ver: int, seq: int, length: int, j: int, total: int, part: PackedByteArray):
	if busy or ver != serial or seq <= last_seq or mode != "client": return
	var data = assemble23(seq, length, j, total, part)
	if data != null: snapshot(ver, seq, length, data)
@rpc("authority", "call_remote", "unreliable", 3)
func snapshot(ver: int, seq: int, length: int, packed: PackedByteArray):
	if busy or ver != serial or seq <= last_seq or mode != "client": return
	if length < 1 or length > 65536: return
	var d = bytes_to_var(packed.decompress(length, FileAccess.COMPRESSION_ZSTD))
	if not d is Array or d.size() != 27: return
	last_seq = seq
	if not fragments23.is_empty():
		for key in fragments23.keys():
			if key <= seq: fragments23.erase(key)
	roster = d[0]
	pending = d[1]
	team = d[2]
	locked = d[3]
	flags = d[4]
	wave = d[5]
	timer = d[6]
	stage_time = d[7]
	wallets = d[8]
	troops = d[9]
	points = d[10]
	roles = d[13]
	shard = d[14]
	refuel = d[15]
	ownership = d[16]
	occupation = d[17]
	commands = d[18]
	captain = d[19]
	rally = d[20]
	wipe = d[21]
	field_seed = d[22]
	if phase == 1 and is_instance_valid(arena) and not arena.has_meta("radio10"): arena.cache_site(site10())
	veteran = d[23]
	convoy = d[24]
	preparing = d[25]
	var stage_state = d[26]
	reserves = stage_state[0]
	circuit = stage_state[1]
	seal = stage_state[2]
	lives = stage_state[3]
	respawning = stage_state[4]
	open_center = stage_state[5]
	grenades = stage_state[6]
	pack_blade = stage_state[7]
	elimination = stage_state[8]
	rival_lives = stage_state[9]
	contract10 = stage_state[10]
	ringing10 = stage_state[11]
	duel.unpack(stage_state[12])
	warning20 = stage_state[13]
	arsenal.read(stage_state[14])
	last24.read(stage_state[15])
	crossing.read(stage_state[16])
	expedition.read(stage_state[17])
	if stage_state.size() > 18: wild.read(stage_state[18])
	if stage_state.size() > 19: relatar(stage_state[19])
	if stage_state.size() > 20: barriers292.read(stage_state[20])
	if stage_state.size() > 21: pulsa.read(stage_state[21])
	if stage_state.size() > 22: file02 = stage_state[22]
	if not pending and ui.loadbox.visible: release_load()
	if not is_instance_valid(arena): return
	for id in peers.keys():
		if not d[11].has(id):
			if sala.active:
				var to = roster.find_key(peers[id].slot)
				if to != null and not peers.has(to) and d[11].has(to):
					peers[to] = peers[id]
					peers[to].body.set_meta("player", to)
					peers.erase(id)
					continue
			peers[id].body.queue_free()
			peers.erase(id)
	for id in d[11]:
		if not peers.has(id): make_player(id, roster[id])
		var p = peers[id]
		var a = d[11][id]
		p.zone292 = a[26]; p.leg292 = a[27]; p.hand292 = a[28]
		if p.hp > a[2]: p.model.wound292(p.zone292)
		if id == local_id and p.hp > a[2]:
			ui.damage.color.a = 0.3
			play("hurt")
		p.dest = a[0]
		p.yaw = a[1]
		p.hp = a[2]
		p.dead = a[3]
		p.load = a[4]
		p.weapon = a[5]
		p.mags = a[6]
		if id == local_id and (p.mags[p.weapon] == 0 or p.dead > 0 or p.load > 0): pending_shots.clear()
		p.stock = a[7]
		p.unlock = a[8]
		p.kit = a[9]
		p.loot = a[10]
		p.kills = a[11]
		stance(p, a[12])
		p.act = a[13]
		p.lean = a[14]
		p.vigor = a[15]
		p.air = a[16]
		p.swing = a[17]
		p.charge = a[18]
		p.loud = a[19]
		p.pitch = a[20]
		p.heat = a[21]
		p.sprint = a[22]
		p.protect = a[23]
		p.stagger23 = a[24]
		p.push23 = a[25]
		if a.size() > 29: gancho.leer(p, a[29])
		if a.size() > 30: armas.leer(p, a[30])
	for k in mobs.keys():
		if not d[12].has(k):
			mobs[k].hp = 1 if mobs[k].get("yield292", false) else 0
			remove_mob(k)
	for k in d[12]:
		var a = d[12][k]
		if not mobs.has(k): mob(k, a[0], a[3], a[2], a[6])
		var m = mobs[k]
		m.dest = a[0]
		if m.hp > a[4] and m.body.has_meta("rig"):
			var body23 = m.body.get_meta("rig")
			body23.impact10 = a[21]
			body23.wound292(a[22])
		m.role292 = a[24]
		if phase == 1 and k == BOSS and a.size() >= 27:
			m.move297 = a[25]
			m.open297 = a[26]
		if a[23] and not m.get("yield292", false):
			m.yield292 = true
			m.body.collision_layer = 0
			m.body.get_meta("rig").surrender292()
		if phase == 1 and (m.job != a[12] or (not m.has("role_until") and (k >= 1000 or k in [780, 781, 782, 783]))): guard_pack(k, a[12])
		if m.wind <= 0 and a[13] > 0 and m.body.position.distance_to(cam.position) < 14: cue("growl" if phase in [2, 7] else ("tension" if m.job in [1, 4, 5] else "edge"), m.body.position, -9.0)
		m.wind = a[13]
		m.block = a[14]
		m.dash = a[15]
		m.rage = a[16]
		m.tone = a[17]
		m.throwing = a[18]
		m.dormant = a[19]
		m.ward = a[20]
		m.body.rotation.y = a[1]
		m.hp = a[4]
		m.dead = a[5]
		m.trial = a[6]
		m.max = a[7]
		m.warn = a[8]
		m.mark = a[9]
		m.radius = a[10]
		m.swing = a[11]
func page_update():
	if phase == 0:
		var lines = []
		for n in 4: lines.append(NAMES[n] + "    ·    " + ("Conectado" if n in roster.values() else "Cupo libre"))
		ui.roster.text = "\n".join(lines)
		ui.state_line.text = ("Estricta   /   " if veteran else "Familiar   /   ") + "Tu color es " + NAMES[slot] + "    /    " + str(roster.size()) + " de 4"
		if mode == "host" and not diary.from_room.is_empty(): ui.quote.text = "Continuar desde " + diary.title(diary.from_room) + ". Únanse en el mismo orden para recuperar sus equipos."
		if mode == "host": ui.state_line.text += "    /    IP    " + ips
		ui.confirm.disabled = mode != "host" or roster.size() != 4 or pending
		ui.confirm.text = "Empezar expedición" if mode == "host" else "El anfitrión inicia la partida"
		if wild.active: wild.lobby()
		if ecos.active: ecos.lobby()
		if tren.active: tren.sala()
		if duel.enabled:
			ui.quote.text = war.TITLES[war.rule].to_upper() + "     /     %d PV     ·     Daño %d %%" % [war.health, roundi(war.power * 100)]
			ui.confirm.disabled = mode != "host" or roster.size() < 2 or pending
			if mode == "host": ui.confirm.text = "Iniciar duelo" if roster.size() > 1 else "Esperando a un rival"
			if war.cup >= 0:
				ui.quote.text = "Tres mapas, tres parejas. Gana el primero en llegar a 10 bajas o quien lidere a los 2:30.\nVictoria   +3     ·     Empate   +1     ·     Derrota   0     /     Vuelves en 2,5 s."
				ui.confirm.disabled = mode != "host" or roster.size() < 4 or pending
				if mode == "host": ui.confirm.text = "Iniciar serie" if roster.size() == 4 else "Esperando  ·  %d de 4" % roster.size()
			if rival.on:
				ui.quote.text = "Copa Rivalidad    /    Tres mapas de Sabotaje, tres parejas. El primero en ganar cinco rondas se lleva el mapa." if war.cup >= 0 else "Sabotaje    /    Rivalidad     ·     $950 iniciales    ·    75 s de acción    ·    Bomba de 35 s"
			if golpe.on: ui.quote.text = "Golpe y fuga    /    Maletín central    ·    Planta y defiende 30 s    ·    Gana tres rondas" + ("    ·    Torneo de tres mapas" if golpe.circuit else "")
			ui.mapname.text = maps25.NAMES[maps25.current]
			for j in 4: lines[j] = ("Individual" if war.rule == 7 else TEAM[j % 2]) + "     /     " + NAMES[j] + ("   ·   Humano" if j in roster.values() else ("   ·   Libre" if war.cup >= 0 else "   ·   " + war.BOTS[war.skills[j]]))
			ui.roster.text = "\n".join(lines)
			ui.state_line.text = "Eres " + NAMES[slot] + "     ·     " + ("Individual" if war.rule == 7 else TEAM[slot % 2]) + ("     /     IP    " + ips if mode == "host" else "")
	elif phase == 3:
		for f in 2:
			var names = []
			for n in roster.values():
				if team[n] == f: names.append(NAMES[n] + (" ✓" if locked[n] else ""))
			ui.choice[f].text = ("◆   " if team[slot] == f else "") + ("    ".join(names) if not names.is_empty() else ("Sin asignar" if mode == "solo" else "Dos plazas libres"))
			ui.selectors[f].text = "Quitar selección" if team[slot] == f else "Elegir " + TEAM[f]
			ui.selectors[f].disabled = locked[slot] or (mode != "solo" and team[slot] != f and names.size() >= 2)
		ui.confirm.text = "Cambiar elección" if locked[slot] else "Confirmar elección"
		ui.confirm.disabled = team[slot] < 0
		ui.state_line.text = "Elige tu base para la práctica" if practice else ("Elige tu facción para el ensayo individual" if mode == "solo" else "Eres " + NAMES[slot] + "    /    Se necesitan dos por bando    /    %d de 4 confirmados" % locked.count(true))
	else:
		if ecos.active: return
		ui.quote.text = ["El escudo se enciende. Nadie muere en el valle esta noche. Desde la cápsula 312 llega un susurro. «Papá, ¿ya es primavera?»", "Se abren 312 cápsulas. Alma ve a su padre por primera vez en once inviernos. Detrás de ellos la tormenta cruza la presa."][victor]
		var lines = PackedStringArray()
		for row in summary10:
			if not classic:
				lines.append("%s    /    %d bajas    ·    %d caídas" % [NAMES[row[0]], row[1], row[3]])
				continue
			lines.append("%s    /    %d bajas    ·    %d ayudas    ·    %d vidas" % [NAMES[row[0]], row[1], row[2], row[3]])
		ui.roster.text = "\n".join(lines)
		if keepsake: ui.quote.text += ["\nEn la radio de su padre aún parpadea una luz verde.", "\nEn su bolsillo, la radio de su padre deja de emitir."][victor]
		ui.state_line.text = ("Por eliminación" if elimination else "Por dominio del núcleo") + "    /    Arca  %d s    ·    Ruptura  %d s" % [points[0], points[1]]
		if not classic: ui.state_line.text = ("Bajas" if duel.flag.rules else "Rondas") + "    /    Arca  %d    ·    Ruptura  %d" % points
func extra_length292(o):
	return (preload("res://Forja292.gd").TIP[o.weapon] + [0.03, 0.1, 0.24][int(bench292.kit(o) / 3) % 3]) * 0.79
func outfit(w):
	if display_weapon == w: return
	display_weapon = w
	if is_instance_valid(extra): extra.queue_free()
	extra = preload("res://Arma.gd").new()
	gun.add_child(extra)
	muzzle = extra.mount(arena, w, bench292.slots[slot][w], true, record23.PAINT[record23.finish] if record23.finish else "")
	if phase in [1, 2, 7, 8, 9]:
		for m in extra.get_children():
			if m is MeshInstance3D and m.mesh in extra.gloves.values():
				m.material_override = m.mesh.surface_get_material(0).duplicate()
				m.material_override.set_shader_parameter("badge", Color(central291.TONE[central291.palette]))
func objectives(p):
	var loc = locations(slot)
	var i = 0
	var text = MSG[phase]
	var near = nearby(p)
	var box = ""
	var target_pos = Vector3.ZERO
	var name_goal = "Núcleo"
	var f = team[slot]
	ui.plano.visible = phase in [1, 2, 5] and Input.is_physical_key_pressed(KEY_M) and not ui.pause.visible
	if ui.plano.visible: ui.plano.queue_redraw()
	ui.title.text = CHAPTER[phase].to_upper() + "   /   " + NAMES[slot].to_upper()
	ui.hint.text = "M   Mapa   ·   W ×2   Correr   ·   Ctrl   Bajar\nE   Usar    Q   Curar    Esc   Controles"
	if phase == 1:
		i = number()
		ui.score.text = "Fragmentos    %d / 3" % i
		ui.title.text = ("RONDA  %d   /   " % (i + 1) + COURTS[i].to_upper()) if i < 3 else "LA PRESA   /   ACCESO LIBRE"
		if i == 3:
			text = "Los tres fragmentos encajan. Reúnanse en la compuerta y ábranla con E."
		elif wave < 0:
			text = "Explora sin enemigos. M abre el mapa. Pulsa E en el puesto del " + COURTS[i].to_lower() + " para empezar."
		elif preparing:
			text = "Toma posición. La primera patrulla llega en %d s." % ceili(timer)
		elif wave < 2:
			text = "Patrulla %d de 2   /   %d en pie. Sal al claro y usa los troncos para esquivar las flechas." % [wave + 1, mobs.size()]
			ui.score.text = "Oleada %d / 2   ·   %d restantes" % [wave + 1, mobs.size() + reserves]
			if mobs.is_empty(): text = "Vienen refuerzos. Recarga tu arma."
		elif wave == 2:
			text = ["Bren golpea a su alrededor. Corre fuera del círculo rojo.", "Nara marca tu posición con una lluvia de flechas. Mantente en movimiento.", "Vark puede alcanzar tu posición a distancia. Sal del área marcada y contraataca."][i]
		else:
			text = "El guardián dejó caer un fragmento. Busca el cristal dorado y recógelo con E."
			if p.body.position.distance_to(shard) < 3.6: box = "E   ·   Recoger fragmento"
		if near >= 0 and box == "":
			if near >= 4: box = "E   ·   " + labels()[near] + ("   +   Convoy médico" if near == 4 + field_seed % 3 and not convoy else "")
			elif near == 3: box = "E   ·   Abrir compuerta" if i == 3 else "Requiere tres fragmentos"
			elif near == i and wave == -1: box = "E   ·   Iniciar ronda %d" % (i + 1)
			elif near == i and wave in [0, 1, 2]: box = "E   ·   Reponer munición" if refuel < 0 else "Munición en %d s" % ceili(33 - refuel)
			elif near > i: box = "Completa la ronda anterior"
	elif phase == 2:
		while i < 2 and flags & (1 << i): i += 1
		ui.score.text = "Relés   %d / 2   ·   %d Vacíos" % [i, mobs.size()]
		ui.hint.text = "U   Linterna   ·   M   Plano\nY   Granada   ·   Ctrl   Sigilo"
		if i == 1: text = "Cruza la enfermería. Enciende el generador del andén este. Evita disparar si puedes."
		if seal > 0:
			box = "Defiende el relé   ·   %d s" % ceili(seal)
			text = "Quédate a menos de 11 m del relé para alimentarlo. El ruido atrae a los Vacíos."
		if i == 2:
			text = "La misma corriente alimenta las cápsulas y el escudo. Activen el núcleo para escuchar el último mensaje."
			if not mobs.is_empty():
				text = "El Primer Despierto y su horda bloquean el núcleo. Sigue la brújula para cazarlos."
			if wave == 0: text = "«Aquí la doctora Vidal. Los elfos y los orcos del bosque vinieron a rescatar a sus hijos. Fuimos nosotros quienes los encerramos aquí»."
			if wave == 1: text = "«Solo queda energía para una cosa. Si despertamos a los 312, el valle perderá el escudo que lo protege de la tormenta»."
			if wave == 2: text = "Camina al pasillo azul para proteger el valle o al naranja para abrir las cápsulas. Pulsa E allí y vuelve al núcleo."
		if near >= 0 and seal <= 0:
			box = "E   ·   " + labels()[near]
			if near == 2: box = ("E   ·   Activar el núcleo" if wave < 0 else ("E   ·   Reunir al equipo y decidir" if wave == 2 else ""))
			if near < 2 and flags & (1 << near): box = ""
	elif phase == 4 and not classic:
		var connected = (flags >> (2 * f)) & 3
		var radio = bool(flags & (1 << (6 + f)))
		i = 0 if connected == 3 else (2 if connected & 1 else 1)
		ui.title.text = TEAM[f].to_upper() + "   /   " + ("EL ESCUDO" if f == 0 else "LA SEÑAL")
		ui.score.text = "%02d:%02d    ·    %d / 2 antenas" % [ceili(timer) / 60, ceili(timer) % 60, int(connected & 1) + int(connected >> 1)]
		ui.hint.text = "Listos    %d / %d      ·      T   " % [locked.count(true), roster.size()] + ("Volver a preparar" if locked[slot] else "Ir al puente") + "\n1–0 y −   Probar armas    /    R   Recargar"
		text = ["VIDAL   /   «El escudo sigue en pie, pero perdimos el enlace. Sin él combatiremos a ciegas».", "ALMA   /   «Oigo la voz de papá. Las otras cápsulas siguen en silencio. Reconecten las dos antenas»."][f]
		if connected > 0: text = ["«Se han cortado las sirenas del valle. El último pulso vendrá del puente».", "«Ya me oyen. Falta que me escuchen en la otra orilla»."][f]
		if near in [1, 2]:
			box = "Antena enlazada" if connected & (1 << (near - 1)) else "Derriba los dos blancos rojos y pulsa E aquí"
		elif near == 3: box = "E   ·   Reponer munición"
		elif near in [4, 5]: box = "Zona segura   /   Prueba tus armas con la rueda del ratón"
		else: box = "Opcional   /   Destruye los dos blancos de cada antena y enlázala con E"
		if connected == 3:
			box = "E    /    Abrir el canal privado" if near == 0 else "Regresa a la sala de mando"
			text = "El canal les permitirá marcar el primer objetivo durante la preparación de cada ronda."
		if radio:
			text = ["VIDAL   /   «Si el escudo cae, la tormenta alcanzará sus casas. Protejan el valle».", "ALMA   /   «Quiero ver el cielo. Aunque sea por un instante»."][f]
			box = "Radio segura   /   V marca A y B marca B al elegir armas"
		if ready_time > 0: box = "Se abren las compuertas…"
	elif phase == 4:
		ui.title.text = TEAM[f].to_upper() + "   /   PREPARACIÓN"
		ui.score.text = "%02d:%02d    ·    %d créditos" % [ceili(timer) / 60, ceili(timer) % 60, wallets[f]]
		ui.hint.text = "Ejército   %d / 5     ·     Listos   %d / %d\nT   " + ("Seguir preparando" if locked[slot] else "Listo para la guerra")
		ui.hint.text = ui.hint.text % [troops[f].size(), locked.count(true), roster.size()]
		if near == 0:
			var arr = []
			for j in 3: arr.append(["Z", "X", "C"][j] + "   " + UNITS[f][j] + " ×" + str(troops[f].count(j)))
			text = "    /    ".join(arr) + "\nCada unidad cuesta 2 créditos. B devuelve la última unidad."
			box = "Zona segura   ·   1–0 y −   Cambiar arma   ·   R   Recargar"
		elif near in [1, 2]:
			box = "Prueba cobrada   ·   Sigue practicando" if flags & (1 << (f * 2 + near - 1)) else "E   ·   Cobrar tras acertar a los dos blancos"
		elif near == 3: box = "E   ·   Abastecerse"
		elif near >= 4:
			box = "E   ·   " + ("Retirar dos botiquines" if near == 4 else "Retirar dos granadas")
			text = "Completa y cobra la prueba de este costado antes de retirar tu recompensa individual."
		else:
			text = "Zona segura   /   Prueba las once armas con la rueda. Acierta a ambos blancos de cada lado y cobra con E. Munición de reserva ilimitada."
			for j in [1, 2]:
				if not flags & (1 << (f * 2 + j - 1)) and p.body.position.z < 13: i = j; break
			if p.body.position.z < -10 and i == 0 and (p.loot & 8) == 0: i = 3
		if near < 0 and i == 0:
			for j in [4, 5]:
				if flags & (1 << (f * 2 + j - 4)) and not p.loot & (1 << j): i = j; break
		if ready_time > 0: box = "Preparando la batalla…"
	else:
		ui.title.text = TEAM[f].to_upper() + "   /   " + ("GUERRA" if open_center else POST[2 - f].to_upper())
		ui.hint.text = "Z X   Asomarse   ·   Y   Granada\nM   Plano   ·   B + Z X C   Órdenes"
		if near >= 0: box = "E   ·   Suministros"
		if not open_center:
			target_pos = ZONES[2 - f]
			name_goal = "Núcleo " + POST[2 - f]
			ui.score.text = "Centinelas   " + str(enemies_at(f))
			text = "Elimina a los centinelas y ocupa el círculo cinco segundos. Las vidas cuentan al abrirse el centro."
			if enemies_at(f) > 0:
				var best = 999.0
				for unit in mobs.values():
					if unit.team != 2 or unit.trial != f: continue
					var d = p.body.position.distance_to(unit.body.position)
					if d < best:
						best = d
						target_pos = unit.body.position
						name_goal = "Centinela"
			if ownership[1 - f] == f:
				text = "Tu núcleo está activo. Avanza hacia la barrera. La plaza se abrirá al encenderse el otro núcleo."
				target_pos = Vector3.ZERO
				name_goal = "Barrera"
			ui.orders.text = "Oeste   %d %%    /    Este   %d %%" % [int(occupation[0] * 20), int(occupation[1] * 20)]
		else:
			ui.score.text = "Vidas   %d / 5    ·    %d granadas" % [lives[slot], grenades[slot]]
			text = "Ocupa el centro 90 s acumulados o agota las vidas rivales. Q permite reanimar durante 15 s."
			ui.orders.text = "Arca   %d s    /    90    /    %d s   Ruptura" % points
			if mode == "solo": ui.orders.text += "   ·   Rival ×" + str(rival_lives)
			if p.body.position.length() < 6: box = "Disputa el núcleo central"
			target_pos = ZONES[commands[f] if commands[f] < 3 else 0]
			name_goal = POST[commands[f] if commands[f] < 3 else 0]
	ui.orders.visible = phase == 5
	if phase != 5:
		target_pos = loc[i]
		name_goal = labels()[i]
	if phase == 1 and wave >= 0:
		if wave == 3:
			target_pos = shard
			name_goal = "Fragmento"
		elif not mobs.is_empty():
			var best = 10000.0
			for m in mobs.values():
				var dist = p.body.position.distance_to(m.body.position)
				if dist < best:
					best = dist
					target_pos = m.body.position
			name_goal = GUARDIAN[i] if wave == 2 else "Guardia"
			if cubierta():
				name_goal = "Escolta"
				text = "La escolta reduce el daño al guardián. Sigue el rombo para encontrarla y romper la protección."
				var a = mobs.get(ESCOLTA_A)
				var b = mobs.get(ESCOLTA_B)
				target_pos = a.body.position if a else b.body.position
				if b and b.body.position.distance_to(p.body.position) < target_pos.distance_to(p.body.position): target_pos = b.body.position
	if near >= 0 and p.loot & (1 << near): box = "Puesto registrado"
	if phase == 1:
		if preparing:
			ui.score.text = "Enemigos en   %d s" % ceili(timer)
			text = "Sal de la cabaña. Busca la escalera en el costado derecho."
			box = "Toma posición    ·    %d" % ceili(timer)
			target_pos = DOMAINS[i]
			name_goal = "Claro"
		if ladder_at(p) != null: box = "E   ·   Subir al tejado"
		if p.act == 5: box = ""
	if phase == 2 and p.body.position.distance_to(arena.ALMA) < 2.48:
		box = "E   ·   Escuchar a Alma    /    Cápsula 312"
		if flags & 4: text = "La niña de la radio sigue aquí. Si la despiertas, su padre quedará al otro lado de la presa sin protección."
	if phase == 2:
		if i == 2 and not mobs.is_empty():
			var best = 999.0
			for unit in mobs.values():
				var d = unit.body.position.distance_to(p.body.position)
				if d < best:
					target_pos = unit.body.position
					best = d
					name_goal = VACIOS[unit.trial]
		if i == 2 and not flags & 8:
			target_pos = arena.CABINA
			text = "Entra en la cabina del jefe de estación. Abre la puerta trasera con la consola de la derecha."
			name_goal = "Cabina 04"
			if p.body.position.distance_to(arena.CABINA) < 2.58: box = "E   ·   Desbloquear puerta oculta" if mode == "solo" else "E   ·   Abrir en pareja"
		if wave == 2:
			var booth = choice_at(p)
			ui.score.text = "Arca  %d    /    Ruptura  %d" % [team.count(0), team.count(1)]
			if booth >= 0: box = "E   ·   " + ("Quitar elección" if team[slot] == booth else "Elegir " + TEAM[booth])
			if team[slot] >= 0:
				text = TEAM[team[slot]] + "   /   Vuelve al núcleo central. Cuando todos tengan bando, pulsa E para confirmar."
			else:
				name_goal = "Corredores"
				target_pos = Vector3(0, 0, -12)
	ui.orient(yaw, target_pos - p.body.position, name_goal)
	ui.subtitle.text = text
	ui.card.visible = phase in [2, 4] or stage_time < 10 or near >= 0 or (phase == 1 and (wave != -1 or i == 3 or ui.tab.visible))
	report_scene()
	if stage_time < radio_until and near < 0 and (phase != 1 or wave < 0 or wave == 2):
		ui.subtitle.text = historia
		ui.card.show()
	if phase == 5 and (not open_center or stage_time < 21 or ui.tab.visible): ui.card.show()
	if not ui.tab.visible and stage_time > radio_until and stage_time > 11 and near < 0 and wave != 2 and not preparing and phase in [1, 4, 5]: ui.card.hide()
	ui.subtitle.visible = ui.card.visible
	ui.trim10(p)
	ui.cue10.text = ""
	if phase == 1 and wave < 0 and not (p.loot & (1 << 15)):
		var meters = roundi(p.body.position.distance_to(site10()))
		if meters < 18 and meters > 3: ui.cue10.text = "Señal de Vidal    /    %d m" % meters
		if cache10(p): box = "E   ·   Recuperar la radio de Vidal"
	if phase == 2 and wave < 0 and not flags & 2:
		if ringing10 > 0: ui.cue10.text = "Señuelo activo    ·    %d s" % ceili(ringing10)
		elif contract10[slot] < 2 and seal <= 0: ui.cue10.text = "V    Lanzar lata    ·    %d" % [2 - contract10[slot]]
	if phase == 4 and classic:
		var job = contract10[slot]
		var basepos = p.body.position - Vector3(team[slot] * 180, 0, 0)
		if job == 0 and basepos.distance_to(DELIVERY) < 2.95: box = "E   ·   Aceptar el encargo de la enfermera"
		elif job == 1:
			name_goal = "Intendencia"
			target_pos = DEPOT + Vector3(team[slot] * 180, 0, 0)
			ui.orient(yaw, target_pos - p.body.position, name_goal)
			ui.cue10.text = "Lleva el antídoto al intendente   ·   +2 créditos de equipo"
			if basepos.distance_to(DEPOT) < 2.95: box = "E   ·   Entregar antídoto"
		elif job == 0 and near < 0: ui.cue10.text = "Encargo opcional   /   Visita a la enfermera del lado oeste"
		if job == 2 and basepos.distance_to(DEPOT) < 2.95: box = "Entrega completada"
	if phase == 2:
		for j in 2:
			if p.body.position.distance_to(arena.CACHE22[j]) < 2.66:
				box = "Registro abierto" if p.loot & (1 << (16 + j)) else ("E   ·   Abrir armero" if j == 0 else "E   ·   Abrir botiquín")
	ui.prompt.text = box
	ui.task.text = ""
	if phase == 1 and wave == -1 and stage_time > 16.0 and stage_time < 25.0:
		ui.task.text = "M   Armas en el mapa   •   Y   Granada   •   F5   Espada o hacha"
	if phase == 1 and not preparing and wave in [0, 1] and stage_time < 40.0:
		ui.task.text = "Esquiva con Alt   •   Mantén F para romper un bloqueo"
	if phase == 1 and p.act != 5 and ladder_at(p) == null and roles[slot] == 0 and stage_time > 3 and (stage_time < 16 or ui.tab.visible) and wave == -1:
		ui.task.text = "Elige un rol   /   F1 Asalto     F2 Exploración     F3 Apoyo     F4 Defensa"
	if phase == 4 and (not classic or near != 0):
		ui.task.text = "T   ·   Todos listos para adelantar la guerra" if not locked[slot] else "Listo   ·   Esperando al resto"
	if p.mags[p.weapon] == 0: ui.task.text = "R   ·   Recargar" if p.stock[p.weapon] > 0 else "Sin munición   ·   Cambia de arma con 1–3 o golpea con F"
	for j in arena.icons.size():
		var hide = bool(p.loot & (1 << j))
		if phase == 1 and j < 3 or phase == 2 and j < 2: hide = bool(flags & (1 << j))
		if phase == 4 and j in [1, 2]: hide = bool(flags & (1 << (f * 2 + j - 1)))
		if phase == 4 and not classic and j in [4, 5]: hide = true
		arena.icons[j].visible = not hide
		var dist = loc[j].distance_to(p.body.position)
		arena.icons[j].get_child(-2).visible = dist > 3.6
		arena.icons[j].get_child(-2).pixel_size = clampf(dist * 0.00092, 0.001, 0.006)
func _process(dt):
	mix09.update(-1 if ecos.active and phase in [1, 2, 8] else 1 if phase in [7, 9] else phase if not (phase == 1 and weather_id == 3) and mode not in ["menu", "connecting"] else -1, (phase == 1 and wave >= 0 and wave < 3) or (phase == 7 and (wild.night() or wild.director.siege())) or (phase == 2 and seal > 0) or (phase == 5 and open_center and (not duel.enabled or war.combat_until > stage_time or duel.phase == duel.CARGA)), dt)
	if mode in ["menu", "connecting"] or phase < 0 or busy: return
	barriers292.mix()
	if pending and phase not in [0, 6]:
		ui.loadbox.show()
		if phase == 7:
			ui.mapname.text = "Valle Cero    /    Esperando al grupo    ·    Esc para salir"
			return
		var expected27 = war.expected if duel.enabled else cupo()
		ui.mapname.text = "Esperando reconexión   ·   %d de %d   ·   Esc para salir" % [roster.size(), expected27] if roster.size() < expected27 and mode != "solo" else (maps25.NAMES[maps25.current] if duel.enabled else CHAPTER[phase])
		return
	if phase in [0, 3, 6]:
		page_update()
		return
	if not peers.has(local_id): return
	var p = peers[local_id]
	var frustum01 = cam.get_frustum() if phase in [1, 2, 5, 7, 8, 9] else []
	for id in peers:
		var o = peers[id]
		if mode == "client":
			o.body.position = o.dest if o.body.position.distance_to(o.dest) > 2 else o.body.position.lerp(o.dest, 1 - exp(-28 * dt))
		o.model.rotation.y = PI / 2 if o.act == 5 else o.yaw
		var corr10 = suave.desfase(o)
		o.model.position = corr10
		var visible01 = id != local_id and (phase != 4 or team[o.slot] == team[slot])
		var distance01 = o.body.position.distance_squared_to(cam.position)
		if visible01 and not frustum01.is_empty() and distance01 > 49.0:


			var centre01 = o.body.position + Vector3.UP
			for plane01 in frustum01:
				if plane01.distance_to(centre01) > 3.2:
					visible01 = false
					break
		o.model.visible = visible01
		o.model.distance_far = distance01 > (400.0 if sala.active and quality.active <= 1 else [676.0, 1089.0, 1849.0, 3025.0, 4900.0][quality.active])
		o.model.set_active(visible01)
		if o.load > 0 and not o.has_load:
			if id == local_id: play("bolt", -13)
			elif o.body.position.distance_to(p.body.position) < 21: cue("bolt", o.body.position, -15.0)
		if o.has_load and o.load <= 0 and o.dead <= 0:
			if id == local_id: play("rack", -11)
			else: cue("rack", o.body.position, -16.0)
		o.has_load = o.load > 0
		if id != local_id and o.dead <= 0 and not o.air:
			var dist = o.body.position.distance_to(o.step_origin)
			if dist < 2.0: o.foley += dist if not (rival.on and o.low) else 0.0
			o.step_origin = o.body.position
			if o.foley > (2.24 if o.sprint else 1.84) and not (rival.on and o.low):
				o.foley = 0.0
				if cam.position.distance_squared_to(o.body.position) < 1156.0:
					var ally299 = duel.enabled and not war.enemy(o.slot, p.slot)
					var db = -32.0 if o.low else (-12.0 if o.sprint else -16.0)
					cue(duel.surface(o.body.position) if duel.enabled else ("grass" if phase == 1 else "stone"), o.body.position, db - (4.0 if ally299 else 0.0))
		o.model.low = o.low
		o.model.motion = 0 if o.act == 6 else o.act
		o.model.interacting = duel.runner == o.slot if duel.enabled else (phase == 2 and o.swing > 0.05 and near_site(o))
		o.model.jump = o.air
		o.model.look_pitch = o.pitch
		o.model.weapon_class = arsenal.BASE[o.weapon]
		if visible01:
			if phase in [1, 2, 5, 7, 8, 9]:
				var tone292 = suits291[o.slot] if phase != 5 else (o.slot if duel.enabled and war.rule == 7 else team[o.slot])
				o.model.gear292(tone292, bench292.slots[o.slot][11])
			o.model.arm292(o.weapon, bench292.kit(o))
			if o.has("flash22"):
				o.flash22.position.z = extra_length292(o)

		o.model.reload_time = o.load
		o.model.strike = o.swing
		if id != local_id and quality.active > 0 and not o.model.dead and o.dead > 0 and cam.position.distance_squared_to(o.body.position) < 900.0:
			o.model.fall27(Vector3.BACK.rotated(Vector3.UP, o.yaw) * 2.6)
		if o.dead <= 0 and o.model.dead and o.model.inertia27: o.model.inertia27.active = false
		o.model.dead = o.dead > 0
		o.model.rotation.z = -o.lean * 0.19
		o.tag.visible = phase != 5 or (not war.enemy(o.slot, slot) and (o.dead <= 0 or not duel.enabled))
		if duel.enabled and id != local_id and o.has("shot22"):
			var age = stage_time - o.shot22
			o.flash22.visible = age < 0.103 and o.dead <= 0 and not bench292.quiet(o)
			if war.enemy(o.slot, slot) and o.dead <= 0:
				var chest = o.body.position + Vector3.UP * (0.79 if o.low else 1.29)
				var dir = chest - cam.position
				var aim = -cam.global_basis.z.dot(dir.normalized())
				var shown = dir.length_squared() < 4096 and aim > (0.68 if age < 0.84 else 0.976)
				o.tag.visible = shown and clear(cam.position, chest) and not duel.obscured(cam.position, chest)
				o.tag.modulate = Color("ffb05a" if team[o.slot] else "71f3ff")
				o.tag.visibility_range_end = 64.0
				o.tag.pixel_size = clampf(dir.length() * 0.00026, 0.003, 0.014)
				if (rival.on or sala.active) and age > 0.85 and sector.shadow(chest) and dir.length_squared() > 196.0: o.tag.hide()
		if duel.enabled and o.tag.visible:
			if not war.enemy(o.slot, slot): o.tag.pixel_size = clampf(cam.position.distance_to(o.body.position) * 0.00046, 0.0022, 0.008)
			if rival.on and duel.phase >= duel.CORTE: o.tag.hide()
		o.tag.position = corr10 + Vector3.UP * ((1.48 if o.low else 2.13) if o.dead <= 0 else 1.01)
		if o.dead > 0: o.tag.text = NAMES[o.slot] + ("   +   Q" if not duel.enabled else "")
		else: o.tag.text = NAMES[o.slot] + "  " + str(o.hp) if not war.enemy(o.slot, slot) else ("◆" if duel.enabled else TEAM[team[o.slot]])
	for m in mobs.values():
		var dist299 = m.body.position.distance_squared_to(p.body.position)
		m.body.visible = m.dead <= 0 and dist299 < 52900.0
		if mode == "client":
			m.body.position = m.dest if m.dest.distance_to(m.body.position) > 3 else m.body.position.lerp(m.dest, 1 - exp(-28 * dt))
		if m.body.has_meta("rig"):
			var rig = m.body.get_meta("rig")
			rig.distance_far = dist299 > (1225.0 if phase == 7 and quality.active <= 1 else 2401.0)
			rig.strike = m.swing
			rig.strong = m.job == 6
			rig.throwing = m.get("throwing", false)
			rig.winding = m.wind > 0 or m.warn > 0
			rig.charging = m.dash > 0
			rig.guarding = m.block
			rig.smooth(m.body.position, dt)
			var in_view = dist299 < 100.0 or cam.is_position_in_frustum(m.body.position) or (dist299 < 625.0 and cam.is_position_in_frustum(m.body.position + Vector3.UP))
			if phase in [2, 7]: rig.rotation.x = lerpf(rig.rotation.x, -.63 if m.get("dormant", false) else 0.0, minf(1.0, dt * 6.0))
			if phase in [1, 2, 5, 7, 8, 9] and in_view and rig.distance_far:
				if tick % 9 == int(m.body.get_meta("bot")) % 9 or not m.has("behind"):
					m.behind = not clear(cam.position, m.body.position + Vector3.UP * 0.52) and not clear(cam.position, m.body.position)
				if m.behind: in_view = false
			rig.set_active(m.body.visible and in_view)
		var near299 = m.body.position.distance_squared_to(cam.position)
		m.tag.visible = phase != 4 and near299 < 361.0 and m.body.visible
		if m.tag.visible:
			m.tag.pixel_size = clampf(sqrt(near299) * 0.001, 0.001, 0.006)
			if phase not in [2, 8, 9] and (m.get("tag_hp299", -1) != m.hp or phase != 7):
				m.tag.text = (FOE[m.job] if m.team == 2 else UNITS[m.team][m.kind]) + "  " + str(m.hp)
				m.tag_hp299 = m.hp
		if phase == 2:
			m.tag.text = ("El Celador" if m.body.get_meta("bot") == 613 else ("El Ciego" if m.body.get_meta("bot") == 614 else VACIOS[m.trial])) + "   " + str(m.hp) if m.wind <= 0 else "¡ATRÁS!"
			m.tag.visible = (m.wind > 0 or m.hp < m.max) and m.body.position.distance_to(cam.position) < 8 and clear(cam.position, m.body.position)
		if phase == 7:
			m.tag.text = ("¡ESQUIVA!" if m.wind > 0 else wild.ENEMIES[m.trial] + "   " + str(m.hp))
			m.tag.visible = (m.wind > 0 or m.hp < m.max) and m.body.position.distance_to(cam.position) < 13.0 and clear(cam.position, m.body.position)
		if phase == 8:
			m.tag.visible = m.tag.visible and cam.is_position_in_frustum(m.body.position) and clear(cam.position, m.body.position)
			m.tag.text = ("Vigía del Consejo" if m.trial == 1 else "Vacío") + "   " + str(m.hp)
			if m.wind > 0.0:
				m.tag.text = "¡A CUBIERTO!" if m.trial == 1 else "¡ESQUIVA!"
			if m.trial == 1 and m.wind <= 0.0:
				m.tag.text = tactics292.DUTY[m.get("role292", 0)] + "   /   " + str(m.hp)
				if m.get("yield292", false): m.tag.text = "SE RINDE"
			m.tag.modulate = Color("8ff9d6" if m.get("yield292", false) else ("ffba57" if m.wind > 0.0 else "fb8073"))
		if m.has("type03"): ecos.enemy.label(m)
		if phase == 9: m.tag.visible = false
		if phase == 5 and m.team == 2: m.tag.text = "Centinela  " + str(m.hp)
		if phase == 1 and m.team == 2:
			m.tag.visible = m.body.position.distance_to(cam.position) < 14 and (m.wind > 0 or m.tone > 0 or m.hp < m.max) and clear(cam.position, m.body.position)
			m.tag.modulate = Color("ffcd72" if m.wind > 0 or m.dash > 0 else ("69e8ff" if m.block or m.rage > 0 else "ffc3a5"))
			if m.wind > 0: m.tag.text = "¡ESQUIVA!" if m.kind == 0 else "¡FLECHA!"
			if m.tone > 0: m.tag.text = "BLOQUEO"
			elif m.get("ward", 0.0) > stage_time: m.tag.text = "✦  " + m.tag.text
	ui.guard.hide()
	if phase == 1:
		prism.visible = wave == 3
		show_siege20(p)
		if wave == 3:
			prism.position = shard + Vector3.UP * (1.16 + 0.12 * sin(stage_time * 4))
			prism.rotation.y += dt * 2.4
		circles[0].hide()
		if mobs.has(BOSS):
			var jefe = mobs[BOSS]
			jefe.tag.hide()
			ui.guard.show()
			ui.health_bar.size.x = 454.0 * jefe.hp / jefe.max
			ui.health_bar.color = Color("55edff") if cubierta() else Color("ff7750")
			ui.guard_name.text = GUARDIAN[jefe.trial - 1] + "     ·     " + str(ceili(100.0 * jefe.hp / jefe.max)) + " %"
			if cubierta():
				ui.guard_name.text = "Escudo del guardián   ·   Elimina las escoltas"
				for j in [ESCOLTA_A, ESCOLTA_B]:
					if mobs.has(j):
						mobs[j].tag.text = "Escolta   " + str(mobs[j].hp)
						mobs[j].tag.modulate = Color("55edff")
			if jefe.get("open297", 0.0) > 0 and not cubierta():
				ui.health_bar.color = Color("ffce58")
				ui.guard_name.text = "VULNERABLE    +50 % de daño    ·    " + "%.1f s" % jefe.open297
			if jefe.warn > 0:
				var n = jefe.get("move297", jefe.trial - 1)
				var ring = circles[0]
				ring.show()
				var src = jefe.body.position
				var along = jefe.mark - src
				along.y = 0.0
				along = along.normalized()
				var across = along.cross(Vector3.UP)
				for j in 24:
					var line = ring.get_child(j)
					var t = float(j / 2 + 1) / 12.0
					var side = 1 if j % 2 else -1
					var vector = along * 17.8 * t + across * 2.44 * side
					if n == 0: vector = along.rotated(Vector3.UP, side * 0.91) * 9.6 * t
					if n == 1: vector = along.rotated(Vector3.UP, j * TAU / 24.0) * jefe.radius
					line.position = arena.tierra((jefe.mark if n == 1 else src) + vector) + Vector3.UP * 0.125
					line.rotation.y = atan2(along.x, along.z) + (side * 0.91 if n == 0 else 0.0)
					line.scale = Vector3(0.51, 1.4 + 0.8 * sin(stage_time * 11.0 + j), 11.0 if n != 1 else 4.0)
					line.visible = n == 1 or t < 0.22 + (2.5 - jefe.warn) * 0.9
				if last_signal != 1: cue("tension", src, -5.0)
				last_signal = 1
				ui.guard_name.text = ["MARTILLO   ·   Sal del cono", "DESCARGA   ·   Aléjate del impacto", "EMBESTIDA   ·   Esquiva de lado"][n] + "   %.1f s" % jefe.warn
			else: last_signal = 0
	if phase == 5 and not duel.enabled:
		arena.shield.visible = not open_center
		for j in 2:
			if beacon_cache[j] != ownership[j]:
				beacon_cache[j] = ownership[j]
				arena.set_beacon_owner(j, ownership[j])
	if phase == 1:
		var next_weather = 2 if expedition.storm > stage_time and number() < 2 else number()
		if next_weather != weather_id:
			weather_id = next_weather
			arena.weather(weather_id)
		arena.precipitation.position = p.body.position + Vector3.UP * 10.0
		if weather_id in [1, 2]:
			var outside = true
			for loc in arena.REFUGIOS:
				if absf(loc.x - p.body.position.x) < 4.2 and absf(loc.z - p.body.position.z) < 3.65: outside = false
			arena.precipitation.visible = outside and quality.active > 0
	for ring in arena.waves: ring.rotation.y += dt * 1.4
	flash = maxf(0, flash - dt)
	special = maxf(0, special - dt)
	if flash <= 0: ui.aim.modulate = Color.WHITE
	var aiming = p.act not in [2, 3, 4, 5] and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not ui.pause.visible and p.load <= 0 and p.dead <= 0
	ads = lerpf(ads, 1.0 if aiming else 0.0, 1 - exp(-(ADS299[p.weapon] * (0.88 if p.sprint else 1.09) if aiming else 30.0) * dt))
	eye = lerpf(eye, 0.71 if p.act == 1 or p.stagger23 > 0.084 else (0.99 if p.low else 1.55), 1.0 - exp(-20 * dt))
	var moving = not ui.pause.visible and (Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_S))
	var running = running_key() and not p.low and moving and not (sala.active and (aiming or trigger))
	var speed05 = (1.0 if running else 0.57) if moving else 0.0
	if sala.active and mode != "client" and p.dead <= 0 and not ui.pause.visible:

		speed05 = minf(speed05, Vector2(p.body.velocity.x, p.body.velocity.z).length() * 0.098)
	speed_fx = lerpf(speed_fx, speed05, 1 - exp(-(21.0 if sala.active and speed05 < speed_fx else 12.0) * dt))
	var prior = stride
	if not ui.pause.visible and p.dead <= 0 and (mode == "client" or p.body.is_on_floor()):
		stride += dt * 14.0 * speed_fx * (0.63 if p.low else 1.0)
	if int(prior / PI) != int(stride / PI) and p.act != 1:
		var surface = duel.surface(p.body.position) if duel.enabled or phase == 9 else (wild.world.foot(p.body.position) if phase == 7 else "stone")
		if phase == 1:
			var pt = p.body.position
			surface = "water" if absf(pt.z - arena.curso(pt.x)) < 1.85 else ("branch" if absf(pt.x - 2.5 * sin(pt.z * 0.085)) > 2.3 else "foot")
		if surface == "branch" or surface == "foot": surface = "wood" if p.body.position.y > 2.0 else "grass"
		if not (rival.on and p.low): play(surface, -27 if p.low else (-22 if duel.enabled else -18))
	land_kick = lerpf(land_kick, 0.0, 1.0 - exp(-11 * dt))
	drift = drift.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
	lean_cam = lerpf(lean_cam, p.lean, 1.0 - exp(-24 * dt))
	tilt_cam = lerpf(tilt_cam, 0.075 if p.act == 1 else (0.052 if p.act == 2 else (-.05 if p.act == 6 else 0.0)), 1.0 - exp(-12 * dt))
	cam.position = p.body.position + suave.desfase(p) + Vector3.UP * (eye - land_kick * (0.12 if visor09.reduced else 1.0)) + Vector3.RIGHT.rotated(Vector3.UP, yaw) * p.lean * 0.365
	cam.rotation = Vector3(clampf(pitch + rise, -1.43, 1.43), yaw + torque, (-lean_cam * 0.17 + tilt_cam) * (0.14 if visor09.reduced else 1.0))
	cam.fov = lerpf(float(quality.fov) + (0.0 if visor09.reduced else speed_fx * 5.0), bench292.zoom(p.weapon, bench292.kit(p)), ads)
	outfit(p.weapon)
	if visor09.point != (ads > 0.78) or visor09.focused != (ads > 0.78 and bench292.kit(p) % 3 == 2):
		visor09.point = ads > 0.78
		visor09.focused = visor09.point and bench292.kit(p) % 3 == 2
		ui.aim.visible = not visor09.point and visor09.style291 == 2
		visor09.queue_redraw()
	ui.aim.visible = not visor09.point and visor09.style291 == 2
	visor09.motion(p, dt, self)
	var punch = sin(special / 0.24 * PI)
	var bob = speed_fx * (1.0 - ads) * (0.0015 if visor09.reduced else 0.012)
	var reload_anim = sin(clampf(p.load / reload_period(p), 0.0, 1.0) * PI)
	gun.scale = Vector3.ONE * 0.32
	var lower = clampf(p.charge * 2.4, 0.0, 1.0) if p.act not in [3, 5] else 1.0
	gun.position = 0.32 * Vector3(0.19 * (1 - ads) + sin(stride) * bob - .17 * punch, lerpf(-.186, -.115, ads) + sin(stride * 2) * bob * 0.58 - reload_anim * 0.1, -.41 + ads * 0.053 + recoil * 0.063 - .22 * punch)
	gun.rotation = Vector3(0.074 * (1 - ads) + recoil * 0.073 - .56 * reload_anim, 0.104 * (1.0 - ads), 0.8 * punch - .65 * reload_anim)
	gun.rotation += Vector3(drift.y - .46 * lower, drift.x, -drift.x * 0.6 - tilt_cam)
	gun.position.y -= lower * 0.029 + land_kick * 0.06
	var breath10 = sin(stage_time * 1.89) * (0.00038 if visor09.reduced else 0.0023) * (1.0 - ads) * (1.0 - speed_fx)
	gun.position.y += breath10
	gun.rotation.z += breath10 * 2.6
	gun.rotation.y += 0.076 * reload_anim + 0.024 * recoil
	run23 = lerpf(run23, 1.0 if running and recoil < 0.16 and p.load <= 0 else 0.0, 1.0 - exp(-dt * 15.0))
	gun.rotation += Vector3(-.125, 0.15, 0.182) * run23 * speed_fx
	gun.position += Vector3(0.006 * sin(stride * 0.5), -.011, 0.012) * run23
	if p.load <= 0 or p.load > reload_period(p) * 0.91: latch23 = 0
	if p.load > 0:
		var t10 = 1.0 - clampf(p.load / reload_period(p), 0.0, 1.0)
		if p.weapon == 2:
			gun.rotation.x += 0.4 * reload_anim
			gun.rotation.z += 0.45 * reload_anim
			gun.position.y += 0.023 * reload_anim
		gun.rotation.x += 0.17 * sin(t10 * TAU * 1.6) * reload_anim
		gun.position.x += 0.011 * reload_anim
		var latch = int(t10 > 0.21) + int(t10 > 0.675) + int(t10 > 0.87)
		if latch > latch23:
			latch23 = latch
			if p.weapon != 2: play(["", "light", "reload", "rack"][latch], -15)
			elif latch == 2: play("reload", -18)
		gun.rotation.x += 0.083 * sin(PI * smoothstep(0.674, 0.77, t10))
	if ads > 0.0:
		var settle = ads * ads * (1.0 - reload_anim)
		gun.rotation = gun.rotation.lerp(Vector3(0.014 * recoil, 0, 0), settle)
		gun.position = gun.position.lerp(0.32 * Vector3(0, -.115, -.369 + recoil * 0.027), settle)
	var float23 = 0.0007 * ads * (1.0 - reload_anim)
	if p.weapon not in [4, 10]: gun.position += float23 * Vector3(sin(stride) * speed_fx, sin(stage_time * 2.0) + 0.65 * speed_fx * sin(stride * 2.0), 0)
	if spring299 > 0.0001:
		var viewkick = spring299 * (0.23 if visor09.reduced else 1.0)
		gun.rotation.z += viewkick * sway299 * 1.52
		gun.position.z += 0.007 * viewkick
		spring299 *= exp(-24.0 * dt)
	if sala.active and not visor09.reduced:


		var lateral05 = float(int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A))) * speed_fx
		strafe05 = lerpf(strafe05, lateral05, 1.0 - exp(-14.0 * dt))
		brake05 = lerpf(brake05, speed_fx, 1.0 - exp(-8.0 * dt))
		var mix05 = (1.0 - ads) * (1.0 - reload_anim)
		var lag05 = clampf(brake05 - speed_fx, -.35, 0.35)
		gun.position += Vector3(-.008 * strafe05, -.012 * lag05, -.013 * lag05) * mix05
		gun.rotation += Vector3(0.068 * lag05, 0.026 * strafe05, -.068 * strafe05) * mix05
	if p.load > 0 and not visor09.reduced:
		var stage = 1.0 - clampf(p.load / reload_period(p), 0.0, 1.0)
		var raise_hand = smoothstep(0.02, 0.26, stage) * (1.0 - smoothstep(0.73, 0.99, stage))
		var click = sin(PI * smoothstep(0.63, 0.73, stage))
		gun.position += Vector3(-.028, 0.024, -.012) * raise_hand + Vector3(0, 0.004, -.004) * click
		gun.rotation += Vector3(0.18, -.087, 0.093) * raise_hand + Vector3(0.026, 0, -.051) * click
	if p.weapon == 1 and p.load > 0 and extra.panel:  # el fusil nuevo es mas largo: se inclina menos para no tapar la vista
		gun.rotation += Vector3(0.62, 0.10, 0.28) * reload_anim
		gun.position += Vector3(-.006, -.004, -.022) * reload_anim
	arsenal.animate(p, dt)
	var strike = p.charge > 0.0 or special > 0.001
	extra.visible = not strike
	for index in 2: melee_models[index].visible = strike and index == pack_blade[slot]
	if strike:
		var sweep = 1.0 - special / 0.24 if special > 0 else 0.0
		gun.position = Vector3(0.069 - .115 * sweep, -.066 + 0.025 * punch, -.14 - .039 * punch)
		gun.rotation = Vector3(-.51 - punch * 0.63, -.21, 0.19 + sweep * 1.06)
	ui.meter.size.x = 195.0 * p.vigor / 100.0
	ui.meter.color = Color("ffb15b" if p.vigor < 27.0 else "78ded4")
	ui.effort.text = "GOLPE FUERTE" if p.charge > 0.1 else (MOVES[p.act] if p.act != 0 else "")
	if p.dead <= 0 and p.act == 0:
		if p.get("leg292", 0.0) > stage_time: ui.effort.text = "PIERNA   /   Lentitud"
		elif p.get("hand292", 0.0) > stage_time: ui.effort.text = "BRAZO   /   Pulso inestable"
	extra.cycle_reload(1.0 - clampf(p.load / reload_period(p), 0.0, 1.0), recoil)
	extra.al_ojo(ads)
	if not strike and p.load <= 0:
		var bend = clampf(p.body.velocity.dot(cam.global_basis.x) * 0.008, -.055, 0.055)
		if not visor09.reduced: gun.rotation.z -= bend * (1.0 - ads)
		if p.weapon in [2, 10] and p.delay > 0.0:
			var cycle = 1.0 - clampf(p.delay / PERIOD[p.weapon], 0.0, 1.0)
			var back = sin(smoothstep(0.13, 0.87, cycle) * PI)
			gun.position += Vector3(0.002, -.009, 0.018) * back * (1.0 - ads)
			gun.rotation += Vector3(0.036, 0.012, 0.09) * back * (1.0 - ads)
	muzzle.visible = recoil > 0.125 and flash > 0.08 and not bench292.quiet(p)
	recoil *= exp(-19 * dt)
	ui.aim.pivot_offset = Vector2(640, 360)
	ui.aim.scale = Vector2.ONE * (1.0 - ads * 0.55 + recoil * 0.48 + ((0.55 * speed_fx + 0.12 * p.heat) if phase == 5 else 0.0))
	if phase == 1 and weather_id < 2 and not ui.pause.visible:
		nature_clock -= dt
		if nature_clock < 0:
			nature_clock = randf_range(3.0, 8.0)
			play("bird", -25)
	if phase == 2:
		if (arena.relay_mask >= 0 and arena.relay_mask != (flags & 3)) or (flags & 8 and arena.open20 == 0.0): play("door", -9)
		arena.relay_state(flags & 3)
		arena.slide_doors(flags, dt, stage_time)
		lamp.visible = lamps_on and p.dead <= 0
		beat -= dt
		if beat <= 0 and not in_test:
			beat = randf_range(6.0, 12.0)
			play("rumble", -19)

	if phase == 2 and wave != last_wave:
		last_wave = wave
		arena.reveal(wave)
		play("echo", -5)
	gun.visible = p.dead <= 0
	news_time -= dt
	ui.damage.color.a = maxf(0, ui.damage.color.a - dt * 0.8)
	if p.hp > 0 and p.hp < (0.23 * war.health if duel.enabled else 42.0) and stage_time > heartbeat27 and not ui.pause.visible:
		heartbeat27 = stage_time + 1.35
		play("latido27", -19)
	ui.hp.text = "%d    +%d" % [p.hp, p.kit]
	ui.weapon.text = "%s   /   %s" % [arsenal.KEYCAP[p.weapon], TYPE[p.weapon].to_upper()]
	if burst27 and p.weapon in [1, 3, 5, 9]: ui.weapon.text += "   ×3"
	if is_instance_valid(extra) and extra.panel: extra.municion(float(p.mags[1]) / CAP[1])
	ui.ammo.text = ("%d / %d  +" % [p.mags[2], p.stock[2]] if p.weapon == 2 else "Recargando") if p.load > 0 else "%02d   /   %d" % [p.mags[p.weapon], p.stock[p.weapon]]
	ui.notice.text = news if news_time > 0 else ""
	if wipe > 0: ui.notice.text = "Brigada caída   ·   Vuelta al puesto en %d" % ceili(wipe)
	elif phase == 5 and not duel.enabled and lives[slot] == 0:
		ui.notice.text = "Sin vidas   /   Observa al aliado y dirige con B + Z, X o C"
		for ally in peers.values():
			if team[ally.slot] == team[slot] and ally != p:
				cam.position = ally.body.position + suave.desfase(ally) + Vector3.UP * 1.59
				cam.rotation = Vector3(0, ally.yaw, 0)
				ally.model.hide()
	elif phase == 5 and p.dead > 0 and open_center and not duel.enabled and not respawning[slot]: ui.notice.text = "Necesitas reanimación con Q   /   %d s" % ceili(p.dead)
	elif p.dead > 0: ui.notice.text = ("Pide ayuda con Q   /   %d s" if phase == 1 and mode != "solo" else "Reapareces en %d") % ceili(p.dead)
	elif phase == 1 and p.hp < 45 and p.kit > 0 and news_time <= 0: ui.notice.text = "Q   ·   Usar botiquín"
	ui.tab.visible = Input.is_key_pressed(KEY_TAB)
	if ui.tab.visible and not duel.enabled:
		var lines = []
		lines.append("Y   Granadas   " + str(grenades[slot]) + "      F5   " + ("Hacha" if pack_blade[slot] else "Espada"))
		for o in peers.values():
			if phase == 4 and team[o.slot] != team[slot]: continue
			lines.append(NAMES[o.slot] + "  ·  " + ROLES[roles[o.slot]] + "  ·  " + str(o.hp) + " salud  ·  " + str(o.kills) + " bajas" + ("   /   " + str(lives[o.slot]) + " vidas" if phase == 5 and open_center else ""))
		ui.tab.text = "\n".join(lines)
	if phase == 7:
		wild.view.draw(p, dt)
		if not wild.rescued: wild.t.draw(p, dt)
		else: wild.t.red293.close_radio()
		if noche.on: noche.draw(p, dt)
	elif phase == 8: ecos.hud(p)
	elif phase == 9: tren.panel(p)
	elif not duel.enabled: objectives(p)
	if phase == 5:
		duel.notifications()
		if duel.enabled:
			duel.hud(p)
			record23.view(p)
	squad.draw(p)
	last24.draw(p)
	arsenal.draw(p, dt)
	crossing.draw(p)
	if duel.enabled:
		war.draw(p)
		gancho.dibujar(p)
		armas.dibujar(p)
	if duel.enabled and rival.on:
		rival.ui.draw(p)
		liga.draw(p, dt)
		if golpe.on: golpe.draw(p)
		balance.draw(p, dt)
		sector.draw(p, dt)
	expedition.draw(p)
	amb23.update(p, dt)
	if phase != 1 or weather_id < 3: ambience10(p, dt)
	if tren.active: tren.dibujar(p, dt)
	if ecos.active: ecos.draw(p, dt)
	elif duel.enabled: ecos.remember_match()
	if sala.active and duel.enabled:
		sala.menu.board(dt)
		if not rival.on: sector.draw(p, dt)
		pulsa.draw(p, dt)

		if p.dead <= 0 and p.load <= 0 and p.mags[p.weapon] <= maxi(1, int(CAP[p.weapon] * 0.2)):
			if p.stock[p.weapon] > 0: ui.weapon.text = "R    /    RECARGAR"
			elif p.mags[p.weapon] == 0 and p.weapon != 0 and p.mags[0] > 0: ui.weapon.text = "1    /    PISTOLA"
		if p.load > 0 and p.weapon != 2: ui.ammo.text = "%.1f s" % maxf(0.1, p.load)
		if p.dead <= 0 and p.act == 0 and p.low and not Input.is_key_pressed(KEY_CTRL) and ui.effort.text == "": ui.effort.text = "COBERTURA BAJA"

func add_atmosphere():
	if in_test: return
	var wav = AudioStreamWAV.new()
	var samples = PackedByteArray()
	var count = 44100
	samples.resize(count * 2)
	var wind = 0.0
	for i in count:
		var x = float(i) / count * TAU
		wind = lerpf(wind, randf_range(-1.0, 1.0), 0.043)
		var pad = 0.21 * sin(x * 222) + 0.15 * sin(x * 332) + 0.093 * sin(x * 444 + sin(x))
		var sample = (wind * (1.45 + 0.68 * sin(x)) + pad * 0.14) if phase == 1 else pad + wind * 0.44
		samples.encode_s16(i * 2, clampi(int(sample * 15214), -32000, 32000))
	wav.data = samples
	wav.mix_rate = 11025
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = count
	var speaker = AudioStreamPlayer.new()
	amb23.ambient = speaker
	speaker.stream = wav
	speaker.volume_db = -22.0 if phase == 2 else -17.0
	arena.add_child(speaker)
	speaker.play()


const ZONES = [Vector3.ZERO, Vector3(-94, 0, 0), Vector3(94, 0, 0)]
const POST = ["Central", "Oeste", "Este"]
const TACTIC = ["Tomar núcleo", "Ir al oeste", "Ir al este", "Seguir", "Defender", "Reagrupar"]
var beacon_cache = [-7, -7]
var ownership = [-1, -1]
var occupation = [0.0, 0.0]
var commands = [0, 0]
var captain = [0, 0]
var rally = [Vector3.ZERO, Vector3.ZERO]
var slot_cool = [0.0, 0.0, 0.0, 0.0]
var wipe = 0.0
var historia = ""
var remember = -1
var radio_until = 0.0
var weather_id = -1
var field_seed = 0
var position_choice = 0
var pulse = 0.0
var temp_limit = [0.0, 0.0]
var veteran = false
var checkpoint = []
var convoy = false
var saved_convoy = false
var cache_guard = [false, false]
func reset_extra():
	cache_guard = [false, false]
	mando.reset()
	flanks.clear()
	warning20 = []
	lastpulse20 = -1.0
	tempo20 = 0.0
	source20 = -1
	close_slots.clear()
	intel.clear()
	reserves = 0
	next_spawn = 0.0
	circuit = -1
	seal = 0.0
	beat = 0.0
	lamps_on = true
	gear_timer = fill01(0.0)
	if phase == 1 or phase == 2: grenades = [2, 2, 2, 2]
	if phase == 4: grenades = [3, 3, 3, 3]
	if phase == 5:
		lives = fill01(5)
		respawning = fill01(false)
		open_center = false
		elimination = false
		rival_lives = 5
	tap_at = -1000
	tap_run = false
	preparing = false
	shafts.clear()
	shift_press = -1000
	land_kick = 0.0
	lean_cam = 0.0
	tilt_cam = 0.0
	drift = Vector2.ZERO
	beacon_cache = [-7, -7]
	ownership = [-1, -1]
	occupation = [0.0, 0.0]
	commands = [0, 0]
	captain = [0, 0]
	rally = [Vector3.ZERO, Vector3.ZERO]
	slot_cool = fill01(0.0)
	wipe = 0.0
	remember = -1
	radio_until = 0.0
	weather_id = -1
	position_choice = 0
	pulse = 0.0
	temp_limit = [0.0, 0.0]
	checkpoint = []
	convoy = false
	if mode != "client": field_seed = randi_range(0, 99999)
func teammate(n):
	for p in peers.values():
		if p.slot == n: return p
	return null
func share(id, p):
	var best = null
	var d = 4.6
	for o in peers.values():
		var dist = o.body.position.distance_to(p.body.position)
		if o != p and o.dead <= 0 and team[p.slot] == team[o.slot] and dist < d:
			best = o
			d = dist
	if not best:
		inform(id, "Acércate a un compañero a menos de 4,6 m")
		return
	var amount = mini(CAP[p.weapon], p.stock[p.weapon])
	if amount <= 0:
		inform(id, "No te queda munición de reserva")
		return
	p.stock[p.weapon] -= amount
	best.stock[p.weapon] += amount
	inform(id, "Entregaste %d cartuchos a " % amount + NAMES[best.slot])
	for uid in peers:
		if peers[uid].slot == best.slot: inform(uid, "Recibiste %d cartuchos de " % amount + TYPE[p.weapon])
func issue_order(id, p, k):
	var f = team[p.slot]
	if f < 0 or slot_cool[p.slot] > 0: return
	slot_cool[p.slot] = 0.38
	commands[f] = k
	captain[f] = p.slot
	rally[f] = p.body.position
	temp_limit[f] = 5.5 if k == 5 else 0.0
	for m in mobs.values():
		if m.team == f:
			m.route = []
			m.repath = 0.0
	for uid in peers:
		if team[peers[uid].slot] == f: inform(uid, NAMES[p.slot] + "   /   " + TACTIC[k])
func goal_for(m, k):
	var f = m.team
	var order_id = commands[f]
	if not open_center: order_id = 2 - f
	var point = Vector3.ZERO
	if order_id < 3: point = ZONES[order_id]
	elif order_id == 3 or order_id == 5:
		var leader = teammate(captain[f])
		point = leader.body.position if leader and leader.dead <= 0 else rally[f]
	else: point = rally[f]
	var angle = (k % 10) * 2.4
	return point + Vector3(sin(angle) * 2.45, 1.06, cos(angle) * 2.45)
func spend_life(p):
	var n = p.slot
	lives[n] = maxi(0, lives[n] - 1)
	respawning[n] = true
	p.dead = 10.0 if lives[n] > 0 else 9999.0
	announce(NAMES[n] + "   /   " + (str(lives[n]) + " vidas restantes" if lives[n] else "Fuera de combate"))
func enemies_at(f):
	var alive = 0
	for m in mobs.values():
		if m.team == 2 and m.trial == f: alive += 1
	return alive
func claim(dt):
	for f in 2:
		if temp_limit[f] > 0:
			temp_limit[f] -= dt
			if temp_limit[f] <= 0 and commands[f] == 5: commands[f] = 3
	if not open_center:
		for p in peers.values():
			var signum = 1 if team[p.slot] == 0 else -1
			if p.body.position.x * signum < 8.0: p.body.position.x = signum * 8.0
		for f in 2:
			var j = 1 - f
			if ownership[j] != -1 or enemies_at(f) > 0: continue
			var inside = false
			for p in peers.values():
				if team[p.slot] == f and p.dead <= 0 and p.body.position.distance_to(ZONES[j + 1]) < 5.3: inside = true
			if mode == "solo" and f != team[0]:
				for m in mobs.values():
					if m.team == f and m.dead <= 0 and m.body.position.distance_to(ZONES[j + 1]) < 5.3: inside = true
			if inside:
				occupation[j] = minf(5.0, occupation[j] + dt)
				if occupation[j] >= 4.999:
					ownership[j] = f
					announce(TEAM[f] + " encendió el núcleo " + POST[j + 1])
		if not -1 in ownership:
			open_center = true
			commands = [0, 0]
			announce("¡Centro abierto!   /   5 vidas por persona   ·   Domina 90 segundos")
			for p in peers.values():
				p.hp = VIDA
				p.dead = 0.0
				p.body.collision_layer = 8
				p.protect = 3.0
				p.kit = maxi(2, p.kit)
				p.stock[1] += 72
			for m in mobs.values():
				m.origin.x = 62 if m.team == 0 else -62
				m.repath = 0.0
		return
	var occupied = [false, false]
	var alive = [0, 0]
	for p in peers.values():
		var f = team[p.slot]
		alive[f] += lives[p.slot]
		if p.dead <= 0 and p.body.position.length() < 6.0: occupied[f] = true
	if mode == "solo":
		alive[1 - team[0]] = rival_lives
		for m in mobs.values():
			if m.team != team[0] and m.dead <= 0 and m.body.position.length() < 6.0: occupied[m.team] = true
	for i in 2:
		if alive[1 - i] <= 0 and alive[i] > 0:
			elimination = true
			victor = i
			advance(6)
			return
		if occupied[i] and not occupied[1 - i]:
			points[i] = minf(90.0, points[i] + dt)
			if points[i] >= 89.999:
				points[i] = 90.0
				victor = i
				advance(6)
				return
	if alive == [0, 0]:
		elimination = true
		victor = 0 if points[0] >= points[1] else 1
		advance(6)
func rescue(dt):
	if not veteran or wave not in [0, 1, 2]: return false
	if wipe > 0:
		wipe -= dt
		if wipe > 0: return true
		for k in mobs.keys(): remove_mob(k)
		wave = -1
		timer = 0.0
		wipe = 0.0
		preparing = false
		reserves = 0
		convoy = saved_convoy
		refuel = 0.0
		for o in peers.values():
			o.dead = 0.0
			init_motion(o)
			o.hp = VIDA
			o.protect = 3.0
			o.body.position = LOC[number()] + Vector3((o.slot - 1.5) * 0.72, 0.06, 2.0)
			o.body.collision_layer = 8
			o.body.velocity = Vector3.ZERO
			if checkpoint.size() == 4 and checkpoint[o.slot] != null:
				var kit = checkpoint[o.slot]
				o.mags = kit[0].duplicate()
				o.stock = kit[1].duplicate()
				o.kit = kit[2]
				o.kills = kit[3]
				o.unlock = kit[4]
				o.weapon = kit[5]
				o.loot = kit[6]
				grenades[o.slot] = kit[7]
				o.load = 0.0
		announce("El puesto está listo   ·   Pulsen E para volver a intentarlo")
		return true
	for p in peers.values():
		if p.dead <= 0: return false
	wipe = 3.0
	return true
func transmission(key, txt, duration = 6.0):
	if key == remember: return
	remember = key
	historia = txt
	radio_until = stage_time + duration
func report_scene():
	if phase == 1:
		var part = number()
		if wave < 0:
			transmission(100 + part, [
				"RADIO 04   /   «Papá, ¿me oyes? Sigue el río. Marqué el convoy médico en tu mapa [M]».",
				"BRIGADA   /   «El escudo aguanta. En el fragmento de Bren hay una lista de niños. ¿Por qué figuran como material de carga?»",
				"NARA   /   «Es mi hija la que escuchan en la radio. Me prometieron que la despertarían en primavera. Han pasado once inviernos».",
				"RADIO 04   /   «Soy Alma. Cápsula 312. Si me están oyendo, ya tienen las tres llaves. Abran la presa»."
			][part], 7.8)
		elif wave == 2: transmission(201 + part, ["BREN   /   «Nadie vuelve a llevarse a mi gente».", "NARA   /   «Si apagan el escudo, la tormenta cruzará el valle».", "VARK   /   «La llave abre la puerta. Lo que hay detrás los va a dividir»."][part], 3.5)
	if phase == 5 and not duel.enabled: transmission(500, "ÚLTIMA SEÑAL   /   «Solo un circuito soportará la descarga. No dejen que la otra brigada llegue al emisor».", 6.0)

var shift_press = -1000
var land_kick = 0.0
var lean_cam = 0.0
var tilt_cam = 0.0
var drift = Vector2.ZERO
const MOVES = ["", "DESLIZAMIENTO", "ESQUIVA", "TREPAR", "IMPULSO", "ESCALERA", "GANCHO"]
func init_motion(p):
	p.stagger23 = 0.0
	p.push23 = Vector3.ZERO
	p.body.floor_snap_length = 0.32
	p.merge({ "leg292": 0.0, "hand292": 0.0, "zone292": 0, "vigor": 100.0, "recover": 0.0, "act": 0, "duration": 0.0, "rest_move": 0.0, "vector": Vector3.ZERO, "climb_start": Vector3.ZERO, "climb_end": Vector3.ZERO, "tilt": 0.0, "lean": 0.0, "wants_low": false, "kick": 0.0, "charge": -1.0, "heavy": false, "air": false, "dodge": 0.0, "previous": 0.0, "swing": 0.0, "alert": 0.0, "alert_pos": Vector3.ZERO, "loud": 0.0, "step_timer": 0.0, "desire": 0, "grace_step": 0.0, "impulso": 0.0, "volaba": false, "gancho": null, "gancho_borde": null, "gancho_paso": null, "gancho_listo": 0.0, "gancho_traba": 0.0, "esp": -1, "esp_cola": 0, "esp_listo": 0.0 }, true)
func spend(p, amount):
	if p.vigor < amount: return false
	p.vigor -= amount
	p.recover = 1.18
	return true
func shoulder(p):
	return Vector3.RIGHT.rotated(Vector3.UP, p.yaw) * p.lean * 0.365
func trace_wall(a, b):
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 5))
func ledge(p, forward):
	var b = p.body
	var start = b.position
	var knee = start + Vector3.UP * 0.51
	var face = trace_wall(knee, knee + forward * 1.24)
	if face.is_empty() or absf(face.normal.y) > 0.4: return false
	var top = face.position + forward * 0.13
	top.y = start.y + 2.18
	var edge = trace_wall(top, top - Vector3.UP * 1.93)
	if edge.is_empty() or edge.normal.y < 0.85: return false
	var height = edge.position.y - start.y
	if height < 0.43 or height > 2.1 or (height > 1.52 and not p.sprint): return false
	var rise = Vector3.UP * (height + 0.058)
	if b.test_move(b.transform, rise): return false
	var step = edge.position + Vector3.UP * 0.058 + forward * 0.44
	var shelf = trace_wall(step + Vector3.UP * 0.08, step - Vector3.UP * 0.25)
	if not shelf:
		step += forward * 0.66
		var base = trace_wall(step, step - Vector3.UP * (height + 1.2))
		if not base or base.normal.y < 0.79: return false
	if b.test_move(Transform3D(b.basis, start + rise), step - (start + rise)): return false
	if not spend(p, 25.0 if height > 1.52 else 18.0): return false
	p.act = 3
	p.climb_span = 0.52 if height > 1.52 else 0.41
	p.duration = p.climb_span
	p.rest_move = 0.59
	p.climb_start = start
	p.climb_end = step
	b.velocity = Vector3.ZERO
	p.grace = 0.0
	p.buffer = 0.0
	return true
func near_site(p):
	for site in [MET[0], MET[1], arena.ALMA]:
		if p.body.position.distance_to(site) < 3.6: return true
	return false
func ladder_at(p):
	var pos = p.body.position
	for h in arena.REFUGIOS:
		var d = pos - h
		if d.y < 1.35 and d.x > 4.18 and d.x < 6.48 and absf(d.z - 1.35) < 1.26: return h
	return null
func move_actor(p, dt):
	if crossing.ride(p): return
	var b = p.body
	if p.stagger23 > 0:
		p.stagger23 = maxf(0.0, p.stagger23 - dt)
		var strength = smoothstep(0.09, 0.54, p.stagger23) * 8.6
		b.velocity = Vector3(strength * p.push23.x, b.velocity.y - dt * 23.0, strength * p.push23.z)
		b.move_and_slide()
		return
	p.recover -= dt
	p.rest_move -= dt
	p.duration -= dt
	p.alert -= dt
	p.loud -= dt
	p.swing -= dt
	p.grace_step -= dt
	if p.recover <= 0: p.vigor = minf(100.0, p.vigor + 24.0 * dt)
	if p.duration <= 0: p.act = 0
	if p.age > 0.35:
		p.wants_low = false
		p.tilt = 0.0
		p.sprint = false
	var forward = Vector3.FORWARD.rotated(Vector3.UP, p.yaw)
	var axis = Vector3(p.dir.x, 0, p.dir.y).rotated(Vector3.UP, p.yaw)
	var grounded = b.is_on_floor()
	p.grace = 0.11 if grounded else p.grace - dt
	p.buffer = 0.14 if p.jump else p.buffer - dt
	var run_speed = 13.4 if roles[p.slot] == 2 else 11.6
	var lateral = Vector2(b.velocity.x, b.velocity.z).length()
	var recien = grounded and p.volaba
	p.volaba = not grounded
	p.impulso = 0.3 if not grounded else p.impulso - dt
	if p.act == 6:
		stance(p, false)
		gancho.avanzar(p, dt)
		return
	if p.desire != 0 and p.grace_step <= 0: p.desire = 0
	if p.act == 1 and ((not p.wants_low and p.duration < 0.36) or axis.dot(p.vector) < -.32):
		p.act = 0
		p.duration = 0.0
	var blocked05 = p.low and p.act != 1 and (not p.wants_low or p.desire != 0) and not can_stand05(b)
	if p.act == 0 and p.rest_move <= 0 and p.grace > 0 and not blocked05:
		if p.desire == 2 and spend(p, 27.0):
			p.act = 2
			p.load = 0.0
			p.trigger_window = 0.0
			p.duration = 0.245
			p.rest_move = 0.66
			p.vector = axis.normalized() if axis.length() > 0.2 else -forward
		elif p.desire == 4 and axis.length() > 0.1 and spend(p, 32.0):
			p.act = 4
			p.duration = 0.52
			p.rest_move = 1.0
			p.vector = axis.normalized()
		elif p.wants_low and (not p.low or recien) and lateral > 7.2 and axis.length() > 0.2 and spend(p, 22.0):
			p.act = 1
			p.duration = 0.53
			p.rest_move = 0.83
			p.vector = Vector3(b.velocity.x, 0, b.velocity.z).normalized()
		elif p.buffer > 0 and not p.wants_low and p.dir.y < -.3:
			ledge(p, forward)
		if p.act != 0:
			p.desire = 0
			p.loud = 0.55
			if p.slot == slot: play("roll", -14)
	elif p.act == 0 and not grounded and p.buffer > 0 and p.dir.y < -.3 and p.rest_move <= 0:
		# Trepar tambien en pleno salto
		if ledge(p, forward) and p.slot == slot: play("roll", -14)
	if p.act == 1 and p.buffer > 0 and grounded and can_stand05(b):
		# Salto desde el deslizamiento: conserva el impulso, con tope
		var v07 = Vector2(b.velocity.x, b.velocity.z).limit_length(13.4)
		b.velocity.x = v07.x
		b.velocity.z = v07.y
		p.act = 0
		p.duration = 0.0
		p.rest_move = 0.2
		p.grace = 0.11
		p.impulso = 0.3
	var duck = (p.wants_low and p.act == 0) or p.act == 1
	if blocked05: duck = true
	stance(p, duck)
	if p.act == 5:
		var t = clampf(1.0 - p.duration / 1.32, 0.0, 1.0)
		var lip = p.climb_end + Vector3.RIGHT * 1.85
		var next = p.climb_start.lerp(lip, smoothstep(0.0, 0.19, t))
		next.y = lerpf(p.climb_start.y, lip.y, smoothstep(0.12, 0.83, t))
		next = next.lerp(p.climb_end, smoothstep(0.76, 0.995, t))
		if b.move_and_collide(next - b.position): p.act = 0
		p.grace = 0.0
		p.buffer = 0.0
		p.air = false
		return
	if p.act == 3:
		var t = clampf(1.0 - p.duration / p.get("climb_span", 0.41), 0.0, 1.0)
		var next = p.climb_start.lerp(p.climb_end, smoothstep(0.42, 0.97, t))
		next.y = lerpf(p.climb_start.y, p.climb_end.y, smoothstep(0.0, 0.42, t))
		if b.move_and_collide(next - b.position): p.act = 0
		p.air = false
		return
	var lean_to = 0.0 if p.act != 0 or (p.sprint and axis.length() > 0.1) else clampf(p.tilt, -1.0, 1.0)
	p.lean = move_toward(p.lean, lean_to, dt * 7.8)
	if absf(p.lean) > 0.001:
		var origin = b.position + Vector3.UP * (0.99 if p.low else 1.55)
		if not clear(origin, origin + shoulder(p) * 1.33): p.lean = 0.0
	var pace = 3.7 if p.low else (run_speed if p.sprint else 6.578)
	if phase == 5:
		pace = 3.45 if p.low else (10.25 if p.sprint else 6.302)
		if p.act == 0 and p.shoot and p.sprint: pace = 6.302
		if duel.enabled: pace *= armas.PESO[p.weapon]
	if duel.enabled and duel.flag.rules and p.slot in duel.flag.carrier: pace *= 0.86
	if phase == 7: pace *= wild.t.speed(p.slot)
	if p.get("leg292", 0.0) > stage_time: pace *= 0.72
	var move = axis * pace
	var accel = dt * (114 if grounded else 42)
	if duel.enabled and grounded and p.act == 0:
		var reversing = b.velocity.x * move.x + b.velocity.z * move.z < -.25
		accel = dt * (202.0 if reversing else (127.0 if p.sprint else 149.0))
	if grounded and axis.length_squared() < 0.0025: accel = dt * (211.0 if duel.enabled else 145.0)
	if p.act == 1:
		if axis.length() > 0.2 and axis.dot(p.vector) > 0.1: p.vector = p.vector.lerp(axis.normalized(), dt * 2.5).normalized()
		move = p.vector * lerpf(5.8, 14.4, p.duration / 0.53)
	if p.act == 2: move = p.vector * 14.4
	if p.act == 4:
		if axis.length() > 0.2: p.vector = p.vector.lerp(axis.normalized(), dt * 5.0).normalized()
		move = p.vector * 16.2
	if p.act != 0: accel = dt * 183.0
	if p.act == 0 and lateral > pace + 0.3 and axis.length() > 0.1 and p.impulso > 0.0 and (not grounded or p.grace_step <= 0.0):
		# Por encima de la carrera el impulso se gira y se gasta poco a poco, no se corta
		var h07 = Vector2(b.velocity.x, b.velocity.z) + Vector2(axis.x, axis.z) * dt * 34.0
		h07 = h07.limit_length(maxf(pace, lateral - (1.7 if not grounded else 15.0) * dt))
		b.velocity.x = h07.x
		b.velocity.z = h07.y
	else:
		b.velocity.x = move_toward(b.velocity.x, move.x, accel)
		b.velocity.z = move_toward(b.velocity.z, move.z, accel)
	b.velocity.y -= 23 * dt
	if not blocked05 and p.buffer > 0 and p.grace > 0 and p.act not in [1, 2]:
		b.velocity.y = 8.45
		p.grace = 0
		p.buffer = 0
	var vy = b.velocity.y
	var origin05 = b.position
	var stride05 = Vector3(b.velocity.x, 0.0, b.velocity.z) * dt
	b.move_and_slide()
	if grounded and vy <= 0 and b.is_on_wall() and axis.length_squared() > 0.09 and p.act in [0, 1] and b.get_meta("player", 0) > 0:
		var remainder05 = stride05 - (b.position - origin05)
		remainder05.y = 0
		if remainder05.dot(stride05) > 0.001 and remainder05.length_squared() <= stride05.length_squared() + 0.0001:
			step05(b, remainder05)
	p.air = not b.is_on_floor() and absf(vy) > 2.0
	if b.is_on_floor() and vy < -4.0:
		p.loud = 0.45
		if p.slot == slot:
			land_kick = minf(0.11, -vy * 0.009)
			play("grass" if phase == 1 else "stone", -13)
	if b.is_on_wall() and p.act != 0: p.act = 0
	if phase == 5:
		var coll = b.get_child(0)
		var off = shoulder(p) * 0.52
		coll.position.x = off.x
		coll.position.z = off.z
	if b.position.y < (-8.0 if duel.enabled else -3.0): b.position = spawnpoint(p.slot)
	if p.sprint and lateral > 8: p.loud = 0.3
	if p.charge >= 0.0:
		p.charge += dt
		if p.charge >= 0.42:
			p.charge = -1.0
			p.bash = true
			p.heavy = spend(p, 24.0)

const FOE = ["Cazador", "Arquero", "Portaescudo", "Asesino", "Chamán", "Comandante", "Orco pesado"]
var shafts = []
func prepare_hunter(k, m):
	m.merge({ "assigned": -1, "post": 0, "fled": false, "job": m.kind, "remember": 4.0, "search": m.origin, "wind": 0.0, "focus": -1, "aimpoint": Vector3.ZERO, "delay_move": 0.0, "avoid": 0.0, "flank": 0.0, "stun": 0.0, "block": false, "tone": 0.0, "investigate": 0, "side": -1 if k % 2 else 1, "last_shot": -1.0, "warcry": 0.0, "rage": 0.0, "evade": Vector3.ZERO, "dash": 0.0, "heading": Vector3.ZERO, "anchor": m.origin, "last_distance": 0.0, "lost": 0.0, "seen": false })
	if phase == 1 and k != BOSS:
		m.search = LOC[mini(number(), 2)] + Vector3.UP
func guard_pack(k, job):
	var m = mobs[k]
	m.job = job
	m.role_until = 0.0
	m.listened = -1001
	m.max = [126, 94, 178, 110, 124, 94, 202][job] + number() * 7
	m.hp = m.max
	m.flank = 1.5 if job == 3 else 0.0
	m.avoid = 1.1 + k % 4 * 0.37
	m.warcry = 1.7
	m.block = job == 2
	m.body.get_meta("rig").variant(job)
func watch(m, p):
	return p.body.position + Vector3.UP * (0.74 if p.low else 1.13) + shoulder(p)
func spot(m, goal, dt):
	var d = goal - m.body.position
	if absf(d.x) + absf(d.z) > 0.08: m.body.rotation.y = lerp_angle(m.body.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-13.0 * dt))
func telegraph(m, where):
	m.wind = [0.39, 0.48, 0.53, 0.32, 0.61, 0.45, 0.76][m.job] / clampf(instinct.difficulty(), 0.78, 1.18)
	m.aimpoint = where
	m.block = false
	if m.job in [1, 5]:
		for p in peers.values():
			if p.dead <= 0 and p.body.position.distance_to(where) < 2.2:
				m.aimpoint += Vector3(p.body.velocity.x, 0, p.body.velocity.z).limit_length(8.0) * clampf((0.24 + m.body.position.distance_to(where) * 0.021) * instinct.difficulty(), 0.16, 0.69)
				break
	if m.body.position.distance_to(cam.position) < 14:
		cue("growl" if phase in [2, 7] else ("tension" if m.job in [1, 4, 5] else "edge"), m.body.position, -9.0)
func fire_arrow(src, target, damage):
	var line = (target - src).normalized()
	var dest = src + line * minf(src.distance_to(target) + 4.0, 31.0)
	var wall = trace_wall(src, dest)
	if not wall.is_empty(): dest = wall.position
	var duration = maxf(0.07, src.distance_to(dest) / 32.0)
	shafts.append([src, dest, duration, 0.0, damage])
	flying(src, dest, duration, serial)
	if mode == "host": flying.rpc(src, dest, duration, serial)
@rpc("authority", "call_remote", "unreliable", 4)
func flying(a: Vector3, b: Vector3, t: float, ver: int):
	if not is_instance_valid(arena) or ver != serial or phase != 1 or a.distance_to(b) < 0.08: return
	var arrow = arena.block(arena, a, Vector3(0.037, 0.037, 0.97), "ffce65")
	arrow.look_at(b, Vector3.UP if absf((a - b).normalized().y) < 0.96 else Vector3.RIGHT)
	var flight = arrow.create_tween()
	flight.tween_property(arrow, "position", b, t)
	flight.tween_callback(arrow.queue_free)
	if b.distance_to(cam.position) < 14: cue("shot", a, -14.0)
func arrows(dt):
	for i in range(shafts.size() - 1, -1, -1):
		var s = shafts[i]
		var a = s[0].lerp(s[1], s[3] / s[2])
		s[3] = minf(s[3] + dt, s[2])
		var b = s[0].lerp(s[1], s[3] / s[2])
		if a.distance_squared_to(b) > 1e-06:
			var hit = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 8))
			if hit and hit.collider.has_meta("player"):
				var id = hit.collider.get_meta("player")
				if peers.has(id): hurt(peers[id], s[4])
				shafts.remove_at(i)
				continue
		if s[3] >= s[2]: shafts.remove_at(i)
func flank_point(pos, goal, side, dist):
	var v = (goal - pos).normalized().cross(Vector3.UP) * side * dist
	var q = arena.free_place(pos.lerp(goal, 0.42) + v)
	if clear(pos, q): return q
	q = arena.free_place(pos.lerp(goal, 0.35) - v)
	return q if clear(pos, q) else goal
func hunt(k, m, dt):
	var pos = m.body.position
	var job = m.job
	var ranged = job in [1, 4, 5]
	m.cool -= dt
	m.remember -= dt
	m.avoid -= dt
	m.stun -= dt
	m.rage -= dt
	m.tone -= dt
	m.warcry -= dt
	m.flank -= dt
	if m.stun > 0: return
	if m.wind > 0:
		m.wind -= dt
		spot(m, m.aimpoint, dt)
		if m.wind <= 0:
			m.swing = 0.31
			m.cool = ([1.02, 1.49, 1.28, 1.21, 2.1, 1.78, 1.59][job]) * (0.77 if m.rage > 0 else 1.0)
			if m.get("throwing", false):
				fire_arrow(pos + Vector3.UP * 0.27, m.aimpoint, 12 + number())
				m.cool = 2.65
				m.throwing = false
			elif ranged:
				fire_arrow(pos + Vector3.UP * 0.27, m.aimpoint, [0, 14, 0, 0, 11, 10, 0][job] + number())
			else:
				for p in peers.values():
					if p.dead > 0: continue
					var dest = watch(m, p)
					var reach = 3.65 if job == 6 else 2.96
					if pos.distance_to(dest) > reach or dest.distance_to(m.aimpoint) > (2.42 if job == 6 else 1.82): continue
					if (m.aimpoint - pos).normalized().dot((dest - pos).normalized()) < 0.14 and pos.distance_to(dest) > 1.1: continue
					if clear(pos, dest):
						if job == 6 and p.protect <= 0 and p.act != 5:
							p.stagger23 = 0.54
							p.push23 = (dest - pos).normalized()
							p.act = 0
							p.vigor = maxf(0.0, p.vigor - 18.0)
						direction24(p, pos)
						hurt(p, [21, 0, 18, 17, 0, 0, 33][job] + number())
		return
	var target = null
	var nearest = 48.0
	var rank = 60.0
	var sound_range = 50.0
	var sound_pos = null
	for p in peers.values():
		if p.dead > 0: continue
		var eye_pos = watch(m, p)
		var dist = eye_pos.distance_to(pos)
		var cost = dist + (10.0 if m.assigned >= 0 and m.assigned != p.slot and dist > 3.0 else 0.0)
		if cost < rank and instinct.sees(m, p, eye_pos, dist) and clear(pos + Vector3.UP * 0.26, eye_pos):
			rank = cost
			nearest = dist
			target = p
		if p.noise_tick > m.get("listened", -1001) and tick - p.noise_tick < 90 and instinct.hearing(m, p.noise_point, minf(p.get("noise292", 42.0), sound_range)):
			m.listened = p.noise_tick
			sound_range = pos.distance_to(p.noise_point)
			sound_pos = p.noise_point
		elif dist < sound_range and not p.low and dist < (18 if p.sprint else 8) and p.body.velocity.length() > 2.0:
			sound_range = dist
			sound_pos = eye_pos
	m.seen = target != null
	if target:
		if job in [0, 3] and nearest > 5.9 and stage_time >= m.get("turn_cd", 0.0):
			m.side *= -1
			m.flank = 3.35
			m.turn_cd = stage_time + 5.65
			m.role_until = 0.0
		m.search = watch(m, target)
		m.remember = 4.2
		var last = intel.get(target.slot, { })
		if last.is_empty() or stage_time - last.at > 0.55:
			intel[target.slot] = { "point": m.search, "at": stage_time, "source": pos, "caller": k }
		if job == 5 and m.warcry <= 0:
			mando.rally23(self, m)
			m.warcry = 6.0
			for o in mobs.values():
				if not o.seen and o.body.position.distance_to(pos) < 25:
					o.search = m.search
					o.remember = 4.0
			if pos.distance_to(cam.position) < 20: cue("alarm", pos, -13.0)
	elif sound_pos != null:
		m.search = sound_pos
		m.remember = 3.4
	elif nearby_report(m, pos, k):
		pass
	elif m.remember <= 0 or m.search.distance_to(pos) < 1.15:
		m.investigate += 1
		m.remember = 3.2
		var angle = m.investigate * 2.39 + k
		var q = LOC[mini(2, number())] + Vector3(sin(angle) * 6, 1, 3.0 + cos(angle) * 6)
		m.search = arena.free_place(q)
		m.repath = 0.0
	var pace = [6.84, 4.85, 5.76, 7.24, 4.12, 5.82, 4.82][job] + number() * 0.25
	if m.rage > 0: pace *= 1.14
	instinct.hunt(k, m, dt, target, nearest)
	pace *= clampf(instinct.difficulty(), 0.89, 1.15)
	mando.manoeuvre(self, k, m, target, nearest)
	if m.get("type03", 0) == 1: ecos.enemy.track(m, target, nearest, dt)
	if target and ranged and m.hp * 3 <= m.max and not m.fled and nearest < 16.0:
		mando.retreat(self, m)
	if m.delay_move > 0:
		m.delay_move -= dt
		travel(m, m.evade, dt, pace * 1.24)
		if target: spot(m, m.search, dt)
		return
	if job == 4 and m.warcry <= 0:
		var ally = null
		for o in mobs.values():
			if o != m and o.hp < o.max and pos.distance_to(o.body.position) < 14 and clear(pos, o.body.position):
				if not ally or o.hp < ally.hp: ally = o
		if ally:
			ally.hp = mini(ally.hp + 19, ally.max)
			ally.ward = stage_time + 3.0
			ally.rage = 2.9
			m.warcry = 4.2
			m.swing = 0.36
			bolt(pos, ally.body.position, 0)
			if mode == "host": bolt.rpc(pos, ally.body.position, 0)
			return
	m.block = job in [2, 6] and m.cool < 0.7 and nearest > 3.3
	if m.dash > 0:
		m.dash -= dt
		if nearest > 2.3: travel(m, m.anchor, dt, 12.8)
		else: m.dash = 0.0
		if m.dash <= 0: telegraph(m, m.anchor)
		return
	if target and not ranged and m.search.y - pos.y > 2.6 and nearest < 19.0:
		spot(m, m.search, dt)
		if m.cool <= 0:
			m.throwing = true
			telegraph(m, m.search)
			m.wind = 0.85
		return
	if target and job == 0 and nearest > 4.4 and nearest < 9.8 and m.avoid <= 0 and m.cool < 0.35:
		if not reserve_contact(k, target.slot): return
		m.dash = 0.53
		m.anchor = m.search
		m.repath = 0.0
		m.avoid = 5.1
		return
	if target and nearest < ([2.43, 22.0, 2.4, 2.45, 16.0, 18.0, 3.1][job]):
		spot(m, m.search, dt)
		if m.cool <= 0:
			if ranged and guardianes.relevo(self, k, m, target): return
			if ranged or reserve_contact(k, target.slot):
				telegraph(m, m.search)
			else:
				m.evade = flank_point(pos, m.search, m.side, 3.6)
				m.delay_move = 0.35
				m.repath = 0.0
		elif ranged and m.avoid <= 0 and (nearest < 7.0 or m.cool > 0.35):
			m.evade = flank_point(pos, pos + (m.search - pos).normalized() * (1.0 if nearest > 7 else -6.0), m.side, 3.15)
			m.side *= -1
			m.delay_move = 0.55
			m.repath = 0.0
			m.avoid = 2.6
		return
	var goal = m.search
	var cover = null

	if not target and ranged and job != 4 and m.remember > 0 and number() < 3:
		var home = LOC[number()]
		if absf(m.search.x - home.x) < 4.3 and absf(m.search.z - home.z) < 3.9:
			var rear = home + Vector3(m.side * 0.67, 1.06, -6.2)
			if rear.distance_to(pos) > 1.2:
				travel(m, rear, dt, pace)
				return
	if target and ranged:
		for partner in mobs.values():
			if partner.job == 2 and partner.block and partner.body.position.distance_to(pos) < 11.0:
				cover = partner.body.position
				break
	var act = director.choose({ "alarma": false, "morder": false, "buscar": false, "cobertura": cover != null, "flanco": target != null and job in [0, 3] and nearest > 6.0 and m.flank > 0 and reserve_flank(k, target.slot, job), "perseguir": true }, dt)
	if act == "cobertura": goal = cover + (cover - m.search).normalized() * 1.75 + Vector3.RIGHT * m.side * 1.2
	if act == "flanco":
		if stage_time >= m.get("role_until", 0.0):
			m.turn = flank_point(pos, m.search, m.side, 5.3 if job == 3 else 3.7)
			m.role_until = stage_time + 0.68
		goal = m.turn
	elif target and job == 2 and nearest > 6.0 and nearest < 16.0:

		for ally in mobs.values():
			if ally.job == 1 and ally.body.position.distance_squared_to(pos) < 49 and ally.body.position.distance_to(m.search) > nearest:
				goal = m.search.lerp(ally.body.position, 0.18)
				break
	if target and act == "perseguir" and job in [0, 3, 6] and nearest > 3.7:
		goal = mando.angle(m, goal)
		if mando.state == "asedio": pace *= 1.075
	travel(m, goal, dt, pace)


func cue(key, where, vol):
	if not in_test and is_instance_valid(cam) and (key.begins_with("w") or key in ["growl", "branch", "steel", "stone", "grass", "foot"]):
		if cam.position.distance_squared_to(where) > 25.0 and not clear(cam.position, where):
			vol -= 7.0
			if key.begins_with("w") and key != "w9": mix09.emit("muro27", where, vol + 2.0)
	mix09.emit(key, where, vol)
const ARMORY = [3, 2, 4, 1, 5, 4]
const VACIOS = ["Errante", "Desgarrado", "Lamentador", "Deformado", "Primer Despierto"]
var director
var flanks = { }
var close_slots = { }
var intel = { }
var reserves = 0
var emitted = 0
var next_spawn = 0.0
var lamp
var tren = preload("res://Tren13.gd").new()
func relatos(): return { "t13": tren.d } if tren.active else ecos.pack()
func relatar(v):
	if v.has("t13"): tren.recibir(v.t13)
	else:
		if tren.active and mode == "client": tren.apagar()
		ecos.receive(v)
func cupo(): return tren.cuantos() if tren.active else (ecos.count() if ecos.active else 4)
var lamps_on = true
var seal = 0.0
var circuit = -1
var beat = 0.0
var lives = [5, 5, 5, 5]
var respawning = [false, false, false, false]
var open_center = false
var elimination = false
var rival_lives = 5
var grenades = [2, 2, 2, 2]
var pack_blade = [0, 0, 0, 0]
var gear_timer = [0.0, 0.0, 0.0, 0.0]
var thrown = 0
func grenade(id, p):
	var n = p.slot
	if grenades[n] <= 0 or gear_timer[n] > 0 or p.act in [3, 5]: return
	if duel.enabled: p.protect = 0.0
	if phase == 4:
		inform(id, "Reserva tus granadas para la guerra")
		return
	grenades[n] -= 1
	gear_timer[n] = 2.0
	p.loud = 2.4
	p.noise_point = p.body.position + Vector3.UP
	p.noise_tick = tick
	var origin = p.body.position + Vector3.UP * (0.91 if p.low else 1.33)
	var vel = Vector3.FORWARD.rotated(Vector3.RIGHT, p.pitch).rotated(Vector3.UP, p.yaw) * 17.0 + Vector3.UP * 4.4
	var path = PackedVector3Array([origin])
	for i in 24:
		var pos = path[-1]
		vel.y -= 1.25
		var hit = trace_wall(pos, pos + vel * 0.055)
		if hit:
			path.append(hit.position + hit.normal * 0.17)
			break
		path.append(pos + vel * 0.055)
	throw_fx(path, serial)
	if mode == "host": throw_fx.rpc(path, serial)
	var seq = serial
	var rnd = duel.round_id
	await get_tree().create_timer((path.size() - 1) * 0.055 + 0.32, false, true).timeout
	if seq != serial or not is_instance_valid(arena): return
	if duel.enabled and (rnd != duel.round_id or not duel.is_live()): return
	var center = path[-1]
	for k in mobs.keys():
		var m = mobs[k]
		if m.team == team[n] or m.dead > 0: continue
		if phase == 5 and not open_center and m.body.position.x * origin.x < 0: continue
		var d = center.distance_to(m.body.position)
		if d < 7.7 and clear(center, m.body.position):
			if hurt_mob(k, roundi(260.0 - 24 * d)): p.kills += 1
	if phase == 5 and open_center:
		for o in peers.values():
			var q = o.body.position + Vector3.UP
			if o.dead <= 0 and o.protect <= 0 and war.enemy(o.slot, n) and center.distance_to(q) < 7.0 and clear(center, q):
				var blast = roundi((122.0 - center.distance_to(q) * 16.0) if duel.enabled else (184.0 - center.distance_to(q) * 19.0))
				if duel.enabled:
					blast = maxi(1, roundi(blast * war.power))
					duel.flag.mark(p, o)
					squad.damage(p, o, blast)
				var life299 = o.hp
				hurt(o, blast)
				if duel.enabled and rival.on: balance.add(n, 2, maxi(0, life299 - o.hp))
				if o.dead > 0:
					p.kills += 1
					duel.kill(p, o, "Granada", false)
@rpc("authority", "call_remote", "reliable", 4)
func throw_fx(path: PackedVector3Array, seq: int):
	if serial != seq or not is_instance_valid(arena): return
	var ball = arena.cone(arena, path[0], 0.104, 0.094, 0.16, "ffce65")
	var flight = ball.create_tween()
	for j in range(1, path.size()): flight.tween_property(ball, "position", path[j], 0.055)
	flight.tween_interval(0.32)
	flight.tween_callback(func():
		cue("boom", path[-1], -1.0)
		var burst = OmniLight3D.new()
		burst.light_energy = 13.0
		burst.omni_range = 11.0
		burst.light_color = Color("ff8848")
		arena.add_child(burst)
		burst.position = path[-1]
		var fade = burst.create_tween()
		fade.tween_property(burst, "light_energy", 0.0, 0.33)
		fade.tween_callback(burst.queue_free))
	flight.tween_property(ball, "scale", Vector3(22, 2, 22), 0.105)
	flight.tween_callback(ball.queue_free)
func choice_at(p):
	for i in 2:
		if p.body.position.distance_to(Vector3(-8 if i == 0 else 8, 0, -12)) < 3.0: return i
	return -1
func outbreak(index):
	var entries = [[[0, 3, 89], [1, -4, 85], [2, 5, 77]], [[0, -5, 91], [3, 6, 82], [1, -3, 98]], [[1, 4, 61], [2, -4, 41], [0, 7, 51], [3, -8, 48]], [[1, 5, 20], [0, -5, 17], [4, 0, 9]]][index + 1]
	for j in range(entries.size() + 2 * (peers.size() - 1)):
		var entry = entries[j % entries.size()]
		var type = entry[0] if j < entries.size() else j % 3
		var pos = arena.free_place(Vector3(entry[1] + (j / entries.size()) * 1.6, 0, entry[2]))
		var key = 500 + (index + 1) * 20 + j
		mob(key, pos, [1, 1, 2, 0, 0][type], 2, type)
		var m = mobs[key]
		m.dormant = index == -1 and j % 3 != 1
		if index >= 0:
			m.remember = 18.0
			m.search = (MET[index] if index < 2 else Vector3(0, 0, 25)) + Vector3.UP
func metro_state(dt):
	if seal <= 0: return
	var near_relay = false
	for p in peers.values():
		if p.dead <= 0 and p.body.position.distance_to(MET[circuit]) < 11: near_relay = true
	if not near_relay: return
	seal = maxf(0.0, seal - dt)
	if seal > 0: return
	flags |= 1 << circuit
	announce(["VIDAL   /   «Quedan 312 en suspensión. La última es Alma».", "ARCA   /   «Desviamos su energía al escudo. Ganamos once años»."][circuit])
	for uid in peers:
		var o = peers[uid]
		o.stock[1] += 48
		o.kit += 1
	if circuit == 1:
		if mobs.has(614): remove_mob(614)
		expedition.shatter()
		outbreak(2)
	else:
		var watcher = arena.free_place(Vector3(5, 0, 66))
		mob(613, watcher, 0, 2, 3)
		var pursuer = mobs[613]
		pursuer.hp = 321
		pursuer.max = 321
		pursuer.remember = 11.0
		pursuer.search = MET[0] + Vector3.UP
		pursuer.cool = 2.4
		mob(614, arena.free_place(Vector3(-.3, 0, 57)), 2, 2, 3)
		mobs[614].cool = 2.7
		howl(watcher, serial)
		if mode == "host": howl.rpc(watcher, serial)
		for j in 3:
			var key = 601 + j
			mob(key, arena.free_place(Vector3(-7 + 6 * j, 0, 61 - j * 6)), 1, 2, j % 2)
	circuit = -1
func hollow(k, m, dt):
	if m.stun > 0:
		m.stun -= dt
		return
	if m.get("type03", 0) == 2:
		ecos.enemy.listen(m, dt)
		return
	if k == 614:
		expedition.blind(m, dt)
		return
	var pos = m.body.position
	if m.get("dormant", false):
		var awake = m.hp < m.max or seal > 0 or m.remember > 0
		var contact = false
		for person in peers.values():
			if person.dead > 0: continue
			var dist = pos.distance_to(person.body.position)
			var noise = tick - person.noise_tick < 110 and pos.distance_to(person.noise_point) < person.get("noise292", 36.0)
			if dist < 2.15: contact = true
			if noise or dist < (1.75 if person.low else (13.0 if person.sprint else 4.1)):
				m.search = person.noise_point if noise else person.body.position + Vector3.UP
				awake = true
				break
		if not awake: return
		m.dormant = false
		m.remember = 5.0
		m.cool = 0.44 if contact else 0.86
		howl(pos, serial)
		if mode == "host": howl.rpc(pos, serial)
	if k == 613 and stage_time >= m.get("listen23", 0.0):
		m.listen23 = stage_time + 5.0
		var min_dist = 32.0
		for person in peers.values():
			var dist = pos.distance_to(person.body.position)
			if person.dead <= 0 and dist < min_dist and person.body.position.z > 28.0:
				min_dist = dist
				m.search = person.body.position + Vector3.UP
				m.remember = 5.0
		if min_dist < 26:
			howl(pos, serial)
			if mode == "host": howl.rpc(pos, serial)
	m.cool -= dt
	m.remember -= dt
	m.warcry -= dt
	if m.wind > 0:
		m.wind -= dt
		if m.wind <= 0:
			m.swing = 0.38
			m.cool = 1.24
			for o in peers.values():
				var pt = watch(m, o)
				if o.dead > 0 or pos.distance_to(pt) > (4.1 if m.trial == 4 else 2.95) or m.aimpoint.distance_to(pt) > 2.8: continue
				if clear(pos, pt): hurt(o, [21, 17, 20, 33, 46][m.trial])
		return
	var sight = null
	var d = 100.0
	for o in peers.values():
		if o.dead > 0: continue
		var pt = watch(m, o)
		var r = pos.distance_to(pt)
		if (pos.z > 72) != (pt.z > 72) and not flags & 1: continue
		if (pos.z > 28) != (pt.z > 28) and not flags & 2: continue
		if r < d and r < (6 if o.low else (31 if m.trial == 4 else 17)) and clear(pos, pt):
			sight = o
			d = r
		elif o.noise_tick > m.get("heard", -1001) and tick - o.noise_tick < 110 and pos.distance_to(o.noise_point) < o.get("noise292", 37.0):
			m.search = o.noise_point
			m.heard = o.noise_tick
			m.remember = 7.0
		elif o.sprint and not o.low and r < 13 and o.body.velocity.length() > 4:
			m.search = pt
			m.remember = 2.0
	if sight:
		m.search = watch(m, sight)
		m.remember = 6.0
	var task = director.choose({ "alarma": m.trial == 2 and sight != null and m.warcry <= 0, "morder": d < (3.34 if m.trial == 4 else 2.38), "buscar": not sight and m.remember <= 0, "cobertura": false, "flanco": false, "perseguir": true }, dt)
	if task == "alarma":
		m.warcry = 9.0
		m.swing = 0.51
		for unit in mobs.values():
			if unit.body.position.distance_to(pos) < 25:
				unit.remember = 7.0
				unit.search = m.search
		howl(pos, serial)
		if mode == "host": howl.rpc(pos, serial)
	elif task == "morder":
		spot(m, m.search, dt)
		if m.cool <= 0:
			m.wind = [0.48, 0.28, 0.48, 0.72, 0.8][m.trial]
			cue("growl", pos, -12.0)
			m.aimpoint = m.search
	elif task == "buscar":
		if m.remember < -4.0:
			m.search = arena.free_place(m.origin + Vector3(sin(k + stage_time) * 3.0, 0, cos(k + stage_time) * 3.0))
			m.remember = 1.5
	else:
		var intercept = m.search
		if sight and m.trial in [1, 3] and d > 5.5:
			var q = m.search + sight.body.velocity.limit_length(6.0) * 0.43
			var side = (q - pos).normalized().cross(Vector3.UP) * m.side
			if clear(pos, q + side * 2.6): intercept = q + side * 2.6
		var speed = (7.45 if pos.distance_to(m.search) > 12 else 5.75) if k == 613 else [2.96, 7.45, 4.1, 3.78, 5.95][m.trial]
		travel(m, intercept, dt, speed * clampf(instinct.difficulty(), 0.89, 1.13))
@rpc("authority", "call_remote", "unreliable", 4)
func howl(where: Vector3, seq: int):
	if seq == serial and is_instance_valid(arena): cue("growl", where, -2.0)
func sentinel(k, m, dt):
	var f = 0 if m.origin.x > 0 else 1
	var best = 36.0
	var target = null
	for p in peers.values():
		var dist = p.body.position.distance_to(m.body.position)
		if p.dead <= 0 and team[p.slot] == f and dist < best:
			best = dist
			target = p
	var other = -1
	for i in mobs:
		var o = mobs[i]
		if o.team != f or o.dead > 0: continue
		var dist = o.body.position.distance_to(m.body.position)
		if dist < best:
			best = dist
			target = o
			other = i
	m.cool -= dt
	if target == null:
		if m.body.position.distance_to(m.origin) > 3.0: travel(m, m.origin, dt, 4.0)
		return
	var pt = target.body.position if other >= 0 else watch(m, target)
	if best < (2.55 if m.kind == 0 else 20.0) and clear(m.body.position, pt):
		spot(m, pt, dt)
		if m.cool <= 0:
			m.swing = 0.42
			m.cool = 1.45
			var harm = 24 if m.kind == 0 else 14
			if other >= 0: hurt_mob(other, harm)
			else: hurt(target, harm)
			if m.kind != 0:
				bolt(m.body.position, pt, 2)
				if mode == "host": bolt.rpc(m.body.position, pt, 2)
	else: travel(m, pt, dt, 4.43)

var melee_models = []
func forge():
	melee_models = []
	for axe in [false, true]:
		var edge = Node3D.new()
		gun.add_child(edge)
		melee_models.append(edge)
		edge.visible = false
		arena.cone(edge, Vector3.UP * 0.04, 0.022, 0.019, 0.37, "654134", 12)
		for rib in 7: arena.cone(edge, Vector3.UP * (rib * 0.023 - .09), 0.024, 0.024, 0.017, "202d33", 10)
		arena.cone(edge, Vector3.DOWN * 0.135, 0.021, 0.032, 0.034, "d7a859", 10)
		arena.block(edge, Vector3(0, -.05, 0.013), Vector3(0.092, 0.123, 0.083), "30373d").rotation.x = -.34
		arena.block(edge, Vector3(0.016, -.126, 0.061), Vector3(0.103, 0.112, 0.146), "293843").rotation.x = -.6
		if axe:
			arena.block(edge, Vector3.UP * 0.212, Vector3(0.135, 0.087, 0.062), "526575")
			arena.block(edge, Vector3(-.102, 0.21, 0), Vector3(0.11, 0.122, 0.044), "899ba4").rotation.z = 0.11
			arena.block(edge, Vector3(-.162, 0.212, 0), Vector3(0.023, 0.178, 0.017), "dae6e7").rotation.z = 0.11
			arena.cone(edge, Vector3.UP * 0.268, 0.023, 0.018, 0.019, "d7a859", 10)
		else:
			arena.block(edge, Vector3.UP * 0.089, Vector3(0.208, 0.023, 0.04), "c99351")
			arena.cone(edge, Vector3.UP * 0.32, 0.042, 0.023, 0.44, "adbec7", 4).scale.z = 0.34
			arena.cone(edge, Vector3.UP * 0.587, 0.023, 0.001, 0.094, "edf9ff", 4).scale.z = 0.34
			arena.block(edge, Vector3(0, 0.288, 0.011), Vector3(0.007, 0.353, 0.004), "386376")

var mix09 = preload("res://Mezcla.gd").new()
var visor09 = preload("res://Visor.gd").new()
var rise = 0.0
var torque = 0.0
var ticket = 0

const PULSE299 = [0.95, 1.18, 1.5, 0.82, 1.25, 1.64, 0.97, 1.72, 1.19, 0.59, 1.8]
const ADS299 = [30.0, 25.0, 21.0, 29.0, 16.0, 18.0, 22.0, 20.0, 26.0, 30.0, 15.0]
const EASE299 = [17.0, 15.0, 10.5, 19.0, 10.0, 12.0, 14.0, 9.0, 12.0, 20.0, 8.6]
const TURN299 = [0.0026, 0.0052, -.0048, -.0031, 0.003, 0.0073, 0.0048, 0.006, -.0041, 0.0021, -.0053]
const SERIES299 = [0.3, 0.72, 0.88, 0.35, -.63, -1.0, -.45, 0.31]
var pattern299 = 0
var last299 = -10.0
var weapon299 = -1
var sway299 = 0.0
var spring299 = 0.0
var pending_shots = { }
var seen_shots = { }
var gate_time = 0.0
var confirmed = 0
var last_contact = Vector3.ZERO
var decals = []
const PERIOD = [0.19, 0.098, 0.55, 0.067, 0.91, 0.127, 0.235, 0.19, 0.347, 0.075, 1.38]
const RELOAD = [0.93, 1.04, 1.34, 0.99, 1.39, 1.58, 1.15, 1.59, 1.27, 1.04, 1.93]
func play(key, vol = -8):
	mix09.local(key, vol)
func reload_period(p):
	return (0.64 if sala.active and pulsa.fast(p.slot) else 1.0) * (0.31 if p.weapon == 2 else RELOAD[p.weapon]) * (0.625 if roles[p.slot] == 1 else 1.0) * bench292.factor(bench292.kit(p))
func kick(w):
	var silent = bench292.quiet(peers[local_id])
	play("w9" if silent else "w" + str(w), -13.8 if silent else -6.8)
	if duel.enabled and w != 0: play("steel" if team[slot] == 0 else "wood", -22.0)
	recoil = [0.77, 0.5, 1.34, 0.29, 1.75, 0.81, 1.05, 1.75, 1.38, 0.24, 2.03][w]
	var factor = bench292.climb(bench292.slots[slot][w]) * (1.0 - ads * 0.46) * (0.74 if peers[local_id].low else 1.0)
	factor *= 0.92 + minf(peers[local_id].heat, 6.0) * 0.071
	rise = minf(0.067, rise + [0.022, 0.014, 0.046, 0.009, 0.051, 0.022, 0.026, 0.06, 0.041, 0.008, 0.066][w] * factor)
	if weapon299 != w or stage_time - last299 > maxf(0.31, PERIOD[w] * 1.5) or stage_time < last299: pattern299 = 0
	weapon299 = w
	last299 = stage_time
	var sweep = SERIES299[pattern299 % 8]
	sweep *= [0.75, 1.0, 0.65, 0.62, 0.36, 1.33, 1.14, 0.86, 1.21, 0.49, 0.46][w] * (0.48 if pattern299 < 2 else 1.08)
	pattern299 += 1
	torque = clampf(torque + TURN299[w] * sweep * factor, -.015, 0.015)
	spring299 = clampf(spring299 + PULSE299[w] * (1.0 - .7 * ads), 0.0, 2.6)
	sway299 = TURN299[w] * (1.8 + sweep)
	flash = 0.135
	if quality.active >= 1 and is_instance_valid(muzzle):
		effects27.shell(cam)
	if stage_time >= tail27 and not silent:
		tail27 = stage_time + 0.19
		var inside27 = phase == 2 or (duel.enabled and maps25.current == 2)
		play("nave27" if inside27 else "campo27", -17.0 if w in [2, 4, 5, 7, 10] else -22.0)
func transmit(p, j, held, refill, dt):
	gate_time = maxf(0.0, gate_time - dt)
	for req in pending_shots.keys():
		if tick - pending_shots[req] > 30: pending_shots.erase(req)
	var reserve_last = p.mags[p.weapon] > 0 and p.mags[p.weapon] <= pending_shots.size()
	var shooting = held and not reserve_last and gate_time <= 0.0001 and p.dead <= 0 and (p.load <= 0 or (p.weapon == 2 and p.mags[2] > 0)) and p.act not in [3, 5]
	var az = wrapf(yaw + torque, -PI, PI)
	var el = clampf(pitch + rise, -1.43, 1.43)
	if shooting:
		ticket += 1
		gate_time = PERIOD[p.weapon] if p.mags[p.weapon] > 0 else 0.22
		if p.mags[p.weapon] > 0:
			pending_shots[ticket] = tick
			kick(p.weapon)
			if pending_shots.size() > 30: pending_shots.erase(pending_shots.keys()[0])
	if j or shooting or refill:
		control09.rpc_id(1, serial, j, shooting, refill, az, el, ticket, p.weapon)
@rpc("any_peer", "call_remote", "reliable", 2)
func control09(ver: int, j: bool, shot: bool, refill: bool, az: float, el: float, num: int, w: int):
	var id = multiplayer.get_remote_sender_id()
	if mode != "host" or ver != serial or busy or pending or not peers.has(id) or not is_finite(az) or not is_finite(el): return
	var p = peers[id]
	if shot:
		if num <= p.last_request or w != p.weapon: return
		p.last_request = num
		p.request09 = num
		p.shot_angle = Vector2(az, el)
	take_input(id, p.dir, az, el, p.sprint, j, shot, refill)
func surface09(pos):
	if phase == 7: return "grass" if pos.y - arena.altura(pos) < 0.3 else "timber"
	if duel.enabled and duel.surface(pos) == "wood": return "timber"
	if duel.enabled and maps25.propio: return "steel" if duel.surface(pos) == "steel" else "wall"
	if duel.enabled: return "steel" if pos.x < -9 or pos.z > 11.0 else "wall"
	if phase == 1:
		for q in arena.REFUGIOS:
			if absf(pos.x - q.x) < 4.28 and absf(pos.z - q.z) < 3.96: return "timber"
		if pos.z < -74: return "steel"
		return "timber" if pos.y > 0.54 else "wall"
	if phase == 2: return "steel" if absf(pos.x) < 6.1 else "wall"
	if phase == 4: return "steel" if pos.x < 90 else "timber"
	return "steel" if pos.x > 35 else "wall"
func mark09(pt, normal, skin):
	if normal.length_squared() < 0.7 or quality.active == 0 or skin in ["grass", "glass299", "flesh", "critical"]: return
	# Un tiro que da en alguien protegido no deja marca flotando en el aire
	for o in peers.values():
		var d07 = pt - o.body.position
		if Vector2(d07.x, d07.z).length_squared() < 0.36 and d07.y > -.2 and d07.y < 2.1: return
	var radius = 0.027 if skin == "steel" else (0.055 if skin == "wall" else 0.041)
	var piece = arena.cone(arena, pt + normal * 0.005, radius, radius * 0.82, 0.008, "43291b" if skin == "timber" else ("101f23" if skin == "steel" else "4d4946"), 8)
	if skin == "timber": piece.scale.z = 1.63
	piece.basis = Basis(Quaternion(Vector3.UP, normal.normalized()))
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	decals.append(piece)
	if decals.size() > 32: decals.pop_front().queue_free()

func nearby_report(m, pos, k):
	if m.remember > 2.4: return false
	for v in intel.values():
		if v.caller == k or stage_time - v.at > 0.85 or v.at <= m.get("last_news", -1.0) or v.source.distance_squared_to(pos) > 289: continue
		m.last_news = v.at
		m.search = v.point
		m.remember = 2.65
		m.repath = 0.0
		return true
	return false
func reserve_flank(k, n, job):
	var claim = flanks.get(n, { })
	if claim.is_empty() or claim.until < stage_time or not mobs.has(claim.owner) or (job == 3 and claim.kind != 3):
		flanks[n] = { "owner": k, "until": stage_time + 2.6, "kind": job }
	return flanks[n].owner == k
func reserve_contact(k, n):
	if not close_slots.has(n): close_slots[n] = { }
	var slots = close_slots[n]
	for other in slots.keys():
		if not mobs.has(other) or slots[other] < stage_time: slots.erase(other)
	if slots.size() >= (3 if peers.size() > 1 or veteran else 2) and not slots.has(k): return false
	slots[k] = stage_time + 1.15
	return true

var diary = preload("res://Memoria.gd").new()
var summary10 = []
var support10 = [0, 0, 0, 0]
var contract10 = [0, 0, 0, 0]
var ringing10 = 0.0
var birds10 = 0.0
var call10 = 0.0
var rescue10 = 0
var keepsake = false
func continue10(lan):
	if mode != "menu": return
	var state = diary.read_slot(lan)
	if state.is_empty():
		ui.status.text = "No se puede recuperar el punto de control."
		return
	if state.has("ecos"): ecos.restore(state)
	if lan:
		diary.from_room = state
		veteran = state.hard
		start_host()
		if mode != "host": diary.from_room = { }
	else:
		mode = "solo"
		roster = { 1: 0 }
		restore10(state)
func restore10(state):
	if state.has("ecos"): ecos.restore(state)
	classic = state.get("classic", state.level == 5)
	diary.restoring = state
	team = state.team.duplicate()
	locked = [false, false, false, false]
	advance(state.level)
@rpc("authority", "call_remote", "reliable", 0)
func closing10(list: Array, heard: bool):
	summary10 = list
	keepsake = heard
func end_report():
	var list = []
	for p in peers.values():
		list.append([p.slot, p.kills, support10[p.slot], lives[p.slot] if classic else duel.downs[p.slot]])
	list.sort_custom(func(a, b): return a[0] < b[0])
	closing10(list, keepsake)
	if mode == "host": closing10.rpc(list, keepsake)

const DELIVERY = Vector3(-21.37, 0, 0.42)
const DEPOT = Vector3(21.37, 0, 0.42)
func errand10(id, p):
	var n = p.slot
	var f = team[n]
	var at = p.body.position - Vector3(180 * f, 0, 0)
	if contract10[n] == 0 and at.distance_to(DELIVERY) < 2.95:
		contract10[n] = 1
		inform(id, "INES   /   El intendente tiene fiebre. Dale esta ampolla.")
		return true
	if contract10[n] == 1 and at.distance_to(DEPOT) < 2.95:
		contract10[n] = 2
		wallets[f] += 2
		p.kit += 1
		inform(id, "RUIZ   /   Yo también estuve en una cápsula.   +2 créditos")
		return true
	return false
func site10():
	if arena.has_meta("radio10"): return arena.get_meta("radio10")
	return arena.free_place([Vector3(9, 0, 63), Vector3(-7, 0, 56), Vector3(6, 0, 39)][field_seed % 3]) - Vector3.UP * 1.06
func cache10(p):
	return (p.loot & (1 << 15)) == 0 and p.body.position.distance_squared_to(site10()) < 10.24
func lure10(id, p):
	if p.dead > 0 or contract10[p.slot] >= 2 or ringing10 > 0 or wave >= 0 or seal > 0: return
	var start = p.body.position + Vector3.UP * 1.4
	var forward = -Basis(Vector3.UP, p.yaw).z
	var end = start + forward * 13
	var hit = trace_wall(start, end)
	if not hit.is_empty(): end = hit.position - forward * 0.51
	if start.distance_to(end) < 2.0:
		inform(id, "Apunta a un espacio abierto")
		return
	end = arena.free_place(end)
	if (end.z < 72) != (start.z < 72) and not flags & 1: return
	if (end.z < 28) != (start.z < 28) and not flags & 2: return
	contract10[p.slot] += 1
	ringing10 = 5.0
	for m in mobs.values():
		if m.trial == 4 or m.body.position.distance_to(end) > 26: continue
		if (m.body.position.z < 72) != (end.z < 72) and not flags & 1: continue
		if (m.body.position.z < 28) != (end.z < 28) and not flags & 2: continue
		m.search = end
		m.repath = 0.0
		m.remember = 6.0
	ring10(start, end, serial)
	if mode == "host": ring10.rpc(start, end, serial)
@rpc("authority", "call_remote", "reliable", 1)
func ring10(start, end, ver):
	if phase != 2 or serial != ver or not is_instance_valid(arena): return
	var can = arena.cone(arena, start, 0.084, 0.084, 0.235, "ea8833", 9)
	var landing = end - Vector3.UP * 0.97
	var flight = can.create_tween()
	flight.tween_property(can, "position", start.lerp(landing, 0.53) + Vector3.UP * 1.48, 0.23)
	flight.parallel().tween_property(can, "rotation:z", 4.9, 0.23)
	flight.tween_property(can, "position", landing, 0.26)
	for j in 3:
		flight.tween_callback(cue.bind("steel", landing, -2.0 - j * 3))
		flight.tween_property(can, "position:y", landing.y + 0.24 / (j + 1), 0.079)
		flight.tween_property(can, "position:y", landing.y, 0.107)
	flight.tween_interval(3.5)
	flight.tween_callback(can.queue_free)
func ambience10(p, dt):
	if in_test or p.dead > 0 or ui.pause.visible: return
	birds10 -= dt
	call10 -= dt
	if phase == 1 and birds10 <= 0:
		birds10 = 8.3 + abs(sin(stage_time * 0.107)) * 6.0
		var at = p.body.position + Vector3(10.0 * sin(stage_time), 5.0, -9.0)
		if wave < 0: cue("bird", at, -18)
		if abs(p.body.position.z - arena.curso(p.body.position.x)) < 6: cue("water", at, -13)
	if phase == 2 and call10 <= 0:
		call10 = 4.5 + abs(cos(stage_time * 0.17)) * 7.1
		var at = p.body.position + Vector3(7.3 * sin(stage_time), 1.0, -6.0)
		cue("door" if int(stage_time) % 2 else "steel", at, -15.4)

func replay20():
	if mode not in ["host", "solo"] or phase != 6 or busy: return
	if mode == "host" and roster.size() != 4:
		ui.state_line.text = "Se requieren los cuatro participantes para repetir"
		return
	if mode == "solo" and classic: team = [0, 1, 0, 1]
	duel.story = false
	duel.flag.rules = duel.flag.preferred
	duel.enabled = true
	victor = -1
	roles = [0, 0, 0, 0]
	settings.clear()
	duel.begin(true)


func siege20(dt):
	tempo20 -= dt
	if not warning20.is_empty():
		if not mobs.has(source20) or wave > 1:
			warning20 = []
			return
		var q = warning20[0]
		var time = warning20[1] - stage_time
		if time > 0.0: return
		for p in peers.values():
			var foot = p.body.position
			if p.dead <= 0 and foot.distance_to(q) < 3.26 and clear(q + Vector3.UP * 0.52, foot + Vector3.UP * 0.56):
				hurt(p, 52 if veteran else 41)
		warning20 = []
		shake20(q, serial)
		if mode == "host": shake20.rpc(q, serial)
		return
	if wave > 1 or mobs.is_empty(): return
	for p in peers.values():
		var foot = p.body.position
		if p.dead > 0 or p.anchor.distance_to(foot) > 2.85:
			p.still = 0.0
			p.anchor = foot
			continue
		p.still += dt
		if p.still < 5.7 or tempo20 > 0.0 or tick % 6 != 0: continue
		var known = intel.get(p.slot, { })
		var loud = tick - p.noise_tick < 186 and foot.distance_to(p.noise_point) < 3.0
		var recent = not known.is_empty() and stage_time - known.at < 2.4 and foot.distance_to(known.point) < 3.6
		if not recent and not loud: continue
		var best = 32.0
		source20 = -1
		for k in mobs:
			var m = mobs[k]
			if m.job not in [1, 4, 5, 6] or m.stun > 0.0: continue
			var dist = foot.distance_to(m.body.position)
			if dist < best and dist > 2.2:
				best = dist
				source20 = k
		if source20 != -1:
			tempo20 = 11.7
			warning20 = [foot, stage_time + 2.18]
			p.still = 0.0
			return
@rpc("authority", "call_remote", "reliable", 4)
func shake20(q: Vector3, v: int):
	if v != serial or not is_instance_valid(arena) or not is_instance_valid(cam): return
	cue("boom", q, -6.0)
	if cam.position.distance_to(q) < 7.0: land_kick = 0.098
	for i in (12 if quality.active >= 1 else 5):
		var dir = Vector3(cos(i * 2.4), 0.16 + (i % 4) * 0.21, sin(i * 2.4))
		var chip = arena.block(arena, q + Vector3.UP * 0.12, Vector3(0.098, 0.124, 0.13), "ffce65" if i % 3 == 0 else "675855")
		var t = chip.create_tween()
		t.tween_property(chip, "position", q + dir * 2.6, 0.29)
		t.parallel().tween_property(chip, "scale", Vector3.ZERO, 0.33)
		t.tween_callback(chip.queue_free)
func show_siege20(p):
	earth20.visible = not warning20.is_empty() and wave in [0, 1]
	if not earth20.visible: return
	var q = warning20[0]
	if lastpulse20 != warning20[1]:
		lastpulse20 = warning20[1]
		cue("alarm", q, -6.0)
	earth20.position = q + Vector3.UP * 0.155
	earth20.scale = Vector3(3.26, 1.0, 3.26)
	earth20.rotation.y = stage_time * 1.36
	if q.distance_to(p.body.position) < 3.26 and p.dead <= 0:
		ui.guard.show()
		ui.guard_name.text = "¡SUELO MARCADO!    /    Sal del círculo    %.1f s" % maxf(0.0, lastpulse20 - stage_time)
		ui.health_bar.size.x = 454.0 * clampf((lastpulse20 - stage_time) / 2.18, 0.0, 1.0)

@rpc("authority", "call_remote", "unreliable", 4)
func pop24(ver: int, here: Vector3):
	if ver == serial and not busy and is_instance_valid(arena): cue("paso24", here, -2.0)
@rpc("authority", "call_remote", "unreliable", 4)
func warn24(ver: int, here: Vector3):
	if ver == serial and not busy and is_instance_valid(cam): arsenal.hit_from(here)
func direction24(p, here):
	if p.slot == slot: warn24(serial, here)
	elif mode == "host":
		for uid in peers:
			if uid > 1 and peers[uid] == p and uid in multiplayer.get_peers(): warn24.rpc_id(uid, serial, here)

@rpc("authority", "call_remote", "reliable", 4)
func district28(ver: int, length: int, payload: PackedByteArray):
	if mode != "client" or phase != 7 or ver != serial or busy or length > 1800000 or length < 1: return
	var state = bytes_to_var(payload.decompress(length, FileAccess.COMPRESSION_ZSTD))
	if state is Dictionary and state.has("built"): wild.t.receive(state)
@rpc("authority", "call_remote", "unreliable_ordered", 1)
func people28(ver: int, items: Array):
	if mode != "client" or phase != 7 or ver != serial or busy or wild.t.d.is_empty(): return
	for r in items:
		if r[0] < wild.t.d.people.size():
			var a = wild.t.d.people[r[0]]
			a[1] = r[1]; a[2] = r[2]; a[4] = r[3]

@rpc("authority", "call_remote", "reliable", 0)
func room01(data: Array):
	sala.accept(data)
@rpc("any_peer", "call_remote", "reliable", 0)
func prefer01():
	if mode != "host" or not sala.active or phase >= 0 or sala.balance != 2: return
	var id = multiplayer.get_remote_sender_id()
	var now = Time.get_ticks_msec()
	if not roster.has(id) or now < sala.hints.get(id, 0): return
	sala.hints[id] = now + 400
	sala.toggle(roster[id])
var file02 = 0
const CELLS02 = [Vector3(-51.6, 0.66, 90.0), Vector3(51.6, 0.66, 52.0)]
func terminal02(p):
	if absf(p.body.position.x) < 48.0 or p.dead > 0: return -1
	for i in 2:
		if p.body.position.distance_squared_to(CELLS02[i]) < 9.0: return i
	return -1
func archive02(p, id):
	var i = terminal02(p)
	if i < 0: return false
	if file02 & (1 << i):
		inform(id, "Ficha recuperada   /   " + ("312" if file02 == 3 else "Busca el otro archivo"))
		return true
	file02 |= 1 << i
	if ecos.active: ecos.d.files = file02
	if file02 == 3:
		announce("312   /   La voz de Alma sale de las dos salas a la vez.")
		for player in peers.values():
			player.kit += 1
			player.stock[1] += CAP[1]
	else: announce("312    /    Archivo 1 de 2. Falta " + ("la ficha de Farmacia." if i == 0 else "la cinta del Taller."))
	var key = 982 + i
	if mobs.size() < 21 and not mobs.has(key):
		var near = p.body.position.z < CELLS02[i].z
		var pos = CELLS02[i] + Vector3(11.0 if i == 0 else -11.0, 0.95, 9.0 if near else -9.0)
		mob(key, pos, 0, 2, 3)
		var m = mobs[key]
		m.dormant = false
		m.remember = 8.0
		m.search = p.body.position + Vector3.UP
		m.cool = 1.6
	return true
