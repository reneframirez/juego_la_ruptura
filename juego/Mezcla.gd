extends Node

var front = []
var spatial = []
var tracks = []
var samples = { }
var group_index = { }
var room
var duck = 0.0
var enabled = true
var player_mute = false
var intensity = 0.0
var rng = RandomNumberGenerator.new()
const BUSES = ["Operador", "Entorno", "Peligro", "Partitura", "Radio"]
func configure(source, testing):
	enabled = not testing
	rng.randomize()
	for bus in BUSES:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	var ix = AudioServer.get_bus_index("Entorno")
	room = AudioEffectReverb.new()
	room.room_size = 0.45
	room.damping = 0.57
	room.wet = 0.05
	AudioServer.add_bus_effect(ix, room)
	if AudioServer.get_bus_effect_count(0) == 0: AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	samples = source
	var keys = ["w0", "w1", "w2", "w3", "w4", "w5", "w6", "w7", "w8", "w9", "w10", "paso24", "rack", "bolt", "boom", "edge", "cloth", "snap", "tension", "door"]
	for stem in ["stone", "grass", "wood", "flesh", "steel", "wall", "timber", "block"]:
		for i in 3: keys.append(stem + str(i))
	for stem in ["casco", "acierto", "toma", "carga", "latido", "nave", "campo", "muro", "onda"]: keys.append(stem + "27")
	for stem in ["motor", "lluvia", "trueno", "fuego", "clavo", "rama", "radio", "brisa"]: keys.append(stem + "28")
	for key in keys: samples[key] = load("res://eco/" + key + ".wav")
	for i in 12:
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		front.append(voice)
	for i in 22:
		var voice = AudioStreamPlayer3D.new()
		add_child(voice)
		voice.max_db = -2
		voice.unit_size = 5.0
		voice.panning_strength = 1.24
		spatial.append(voice)
	if enabled:
		for i in 3:
			var player = AudioStreamPlayer.new()
			player.bus = "Partitura"
			player.volume_db = -68.0
			player.stream = load("res://eco/score%d.wav" % i)
			player.stream.loop_end = roundi(player.stream.get_length() * player.stream.mix_rate)
			player.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			add_child(player)
			tracks.append(player)
var active06 = false
func tracks06(play_now):
	if active06 == play_now: return
	active06 = play_now
	for player in tracks:
		player.volume_db = -68.0
		if play_now: player.play()
		else: player.stop()
func zone(ch):
	room.wet = 0.31 if ch == 2 else (0.125 if ch in [4, 5] else 0.045)
	room.room_size = 0.69 if ch == 2 else 0.37
	for pool in [spatial, front]:
		for s in pool: s.stop()
	intensity = 0.0
func update(ch, action, dt):
	if not enabled: return
	tracks06(not player_mute and ch in [1, 2, 4, 5])
	duck = maxf(0.0, duck - dt)
	intensity = move_toward(intensity, 1.0 if action else 0.0, dt * (0.68 if action else 0.23))
	if not active06: return
	for i in 3:
		var desired = [-23.0 if ch in [1, 4, 5] else -63.0, -21.0 if ch == 2 else -63.0, lerpf(-54.0, -18.0, intensity)][i]
		tracks[i].volume_db = move_toward(tracks[i].volume_db, desired - (9 if duck > 0 else 0), dt * (95 if duck > 0 or player_mute else 28))
func variant(key):
	if key not in ["stone", "grass", "wood", "flesh", "steel", "wall", "timber", "block"]: return key
	group_index[key] = (group_index.get(key, 0) + rng.randi_range(1, 2)) % 3
	return key + str(group_index[key])
func free_voice(pool, limit, start = 0):
	var best = pool[start]
	for i in range(start, limit):
		var voice = pool[i]
		if not voice.playing: return voice
		if voice.get_playback_position() > best.get_playback_position(): best = voice
	return best
func local(key, db):
	if not enabled: return
	var s = free_voice(front, front.size())
	s.stream = samples[variant(key)]
	s.volume_db = db
	s.bus = "Radio" if key in ["down", "hit", "pick", "hurt"] else "Operador"
	s.pitch_scale = rng.randf_range(0.975, 1.025)
	s.play()
func emit(key, where, db):
	if not enabled: return
	var warning = key in ["tension", "growl", "alarm", "edge"]
	if warning: duck = 0.65
	var voice = free_voice(spatial, 22, 17) if warning else free_voice(spatial, 17)
	voice.bus = "Peligro" if warning else "Entorno"
	voice.max_distance = 96 if key.begins_with("w") or key == "boom" else 38
	var step = key in ["foot", "stone", "wood", "grass", "steel"]
	voice.panning_strength = 1.69 if step else (1.49 if warning or key.begins_with("w") else 1.16)
	voice.unit_size = 4.55 if step else 5.0
	voice.attenuation_filter_cutoff_hz = 5600.0 if step else 7800.0
	voice.attenuation_filter_db = -14.0 if step else -9.0
	voice.position = where
	voice.volume_db = db
	voice.stream = samples[variant(key)]
	voice.pitch_scale = rng.randf_range(0.94, 1.05)
	if key == "w9": voice.max_distance = 33.0
	voice.play()

func _exit_tree():
	for emitter in tracks + spatial + front:
		if is_instance_valid(emitter): emitter.stop()
	var ix = AudioServer.get_bus_index("Entorno")
	if ix >= 0:
		for n in range(AudioServer.get_bus_effect_count(ix) - 1, -1, -1):
			if AudioServer.get_bus_effect(ix, n) == room: AudioServer.remove_bus_effect(ix, n)
