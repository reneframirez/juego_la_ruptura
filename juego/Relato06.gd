extends RefCounted

const TALK = { 3: "VIDAL   /   La cinta cayó bajo el reloj del andén uno. Ahí están las dos voces.", 4: "INÉS   /   Alma es mi hermana. Yo firmé por ella sin despertarla. Enciendan el reactor.", 5: "SIMÓN   /   Busca mi manifiesto en la aduana. Lee también lo que robamos.", 6: "VIDAL   /   Agáchate con Ctrl. Si no nos oyen, les quitaremos el código del puente.", 7: "ARCHIVISTA   /   Al norte guardamos las órdenes. Al sur todavía queda una radio que nadie puede silenciar.", 8: "VIDAL   /   Mi hija sigue dentro. Si repito mi elección, la pierdo. Si la cambio, puedo perderlos a ustedes.", 9: "VIDAL   /   Una compuerta a cada lado. Defiéndelas y el tren volverá a cruzar.", 10: "ALMA   /   Guardé una cosa por si algún día volvías. Es el sonido del tren." }
var e
var g
var u
var sc
var music
func setup(owner):
	e = owner; g = e.g; u = g.ui
func clear():
	sc = null
	music = null
func words(): return TALK[e.d.c]
func stream(key):
	return load("res://eco/" + key + "29.wav")
const SONGS = ["", "memoria", "ceniza", "memoria", "arca", "puerto", "ceniza", "ceniza", "memoria", "puerto", "regreso"]
func build():
	if g.phase == 8:
		sc = preload("res://Puesta29.gd").new()
		sc.populate(e)
	var id = e.d.c
	music = AudioStreamPlayer.new()
	g.arena.add_child(music)
	music.bus = "Partitura"
	var song = SONGS[id]
	music.stream = stream(song)
	music.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music.stream.loop_end = roundi(music.stream.get_length() * music.stream.mix_rate)
	music.volume_db = -23
	if g.mix09.enabled and not g.mix09.player_mute: music.play()
func draw(_p, dt):
	if sc: sc.update(dt)
	if music and (g.mix09.enabled and not g.mix09.player_mute) != music.playing:
		if g.mix09.enabled and not g.mix09.player_mute: music.play()
		else: music.stop()
func markers(p):
	if sc: sc.point(p)
func ending(bg):
	var r = e.d.result
	var ink = Color(e.COLOR[r])
	bg.texture = load("res://relato/" + ["Neon", "Puerto", "Puente"][r] + ".png") if ResourceLoader.exists("res://relato/Neon.png") else load("res://ValleGris.png")
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	u.panel(u.page, Vector2.ZERO, Vector2(1280, 720), Color("02101a61"))
	var pad = u.panel(u.page, Vector2(562, 0), Vector2(718, 720), Color("07131cf5"))
	u.panel(pad, Vector2.ZERO, Vector2(4, 720), ink)
	u.label(pad, "E P Í L O G O    /    " + e.SIDES[r].to_upper(), 60, 65, 600, 43, 17, ink, true)
	u.label(pad, e.EPILOGUE[r], 57, 110, 600, 78, 41, u.PAPER, true)
	var end_words = e.END[r]
	if not e.d.rescue & 1: end_words = end_words.replace("Inés lleva", "Un enfermero lleva")
	if not e.d.rescue & 2: end_words = end_words.replace("Simón hace", "Una marinera hace")
	var t = u.label(pad, "", 60, 195, 578, 163, 19, u.PAPER)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.text = end_words
	var report = u.panel(u.page, Vector2(43, 333), Vector2(475, 332), Color("06141cf4"))
	u.panel(report, Vector2(0, 0), Vector2(475, 3), ink)
	u.label(report, "06:00     /     PARTE DE LA ESTACIÓN", 28, 18, 425, 36, 16, ink, true)
	var letter = u.label(report, "", 28, 61, 419, 129, 18, u.PAPER)
	letter.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	letter.text = e.turn.receipt()
	var people = u.label(report, "", 28, 181, 419, 116, 17, u.GRAY)
	people.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	people.text = e.turn.witness()
	u.label(report, ("Dos golpes. Alguien viene en camino." if e.d.knock03 == 2 else "Tres golpes. Alma contesta con otros tres."), 28, 281, 426, 38, 16, ink, true)
	u.panel(pad, Vector2(60, 356), Vector2(578, 2), ink)
	u.label(pad, "LAS HUELLAS DE LA BRIGADA", 60, 369, 565, 34, 15, ink, true)
	var data = ["Inés    /    " + ("rescatada" if e.d.rescue & 1 else "medicinas en los refugios"), "Simón    /    " + ("rescatado" if e.d.rescue & 2 else "baterías para la clínica"), ("Mara volvió a tocar la campana" if e.d.mara == 1 else "La campana quedó en silencio"), ("El último barco regresó" if e.d.sailing == 1 else "La lancha partió sin la carga")]
	if e.d.relay293 >= 0: data.append("Cabina 06    /    " + ["Luz para la clínica de Arca", "Agua para Ruptura"][e.d.relay293])
	data.append("Vecinos escuchados   %d / 4     ·     Rescates entre jugadores   %d" % [e.known(), e.d.rescues03])
	data.append("Paso silencioso por el bosque" if e.d.route else "El Consejo oyó la alarma")
	u.label(pad, "\n".join(data), 60, 405, 598, 190, 17, u.GRAY, false)
	u.button(pad, "Volver al inicio", 60, 612, 253, g.leave, true)
	u.label(pad, "El último vagón     /     0.6.1", 340, 612, 296, 47, 15, u.GRAY, true, 2)
