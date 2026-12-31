extends RefCounted

const CASES = {
	"relay293": ["Un solo circuito", "El interruptor se fundirá al moverlo. Los dos barrios saben que estamos aquí.",
	"Encender la clínica", "Doce camas vuelven a respirar. El puerto tendrá que sacar agua del río.",
	"Arrancar las bombas", "Sale el convoy de agua. Las enfermeras deberán ventilar a los pacientes a mano."],
	"ines": ["Una ambulancia", "Inés puede mantener en pie a nuestra patrulla. La farmacia está al otro lado del incendio.",
	"Volver por Inés", "Defiendan el acceso. Si sale viva, podrá curarnos en combate.",
	"Cargar las medicinas", "Los refugios tendrán tratamiento. Perderemos el contacto con Inés."],
	"simon": ["La última lancha", "Simón está dentro del casco. Pide que saquemos las baterías de los respiradores primero.",
	"Cubrir a Simón", "Aguanten en el muelle. Podrá luchar y conducir el tren.",
	"Salvar las baterías", "Habrá energía para las camas. La lancha se irá sin Simón."],
	"jail": ["La mujer de la campana", "Mara quedó encerrada por dar refugio a los testigos. La cerradura comparte línea con la alarma.",
	"Forzar la celda", "Mara saldrá. Los guardias recibirán la ubicación de la patrulla.",
	"Mantener el silencio", "Mara quedará atrás. Conservan la posibilidad de robar el código del puente."],
	"proof": ["El acta sin tachaduras", "La firma de Vidal prueba quién dio la orden. El reverso identifica a las familias escondidas.",
	"Transmitir en abierto", "Defiendan la radio. Se sabrá la verdad y el Consejo podrá ir por los testigos.",
	"Quemar el original", "Los testigos estarán a salvo. Nadie podrá exigir una investigación."],
	"train": ["Un vagón, doce plazas", "El dique empieza a ceder. En el andén esperan doce heridos y la cuadrilla de bombas del Bajo.",
	"Subir a los heridos", "Llegarán al hospital. El Bajo se inundará y el blindaje del Interventor seguirá activo.",
	"Llevar a la cuadrilla", "Se corta la corriente del blindaje y se salva el barrio. Las camillas esperan otro tren."]
}
const TEAL = "71ebdf"
const GOLD = "ffc384"
var e
var g
var u
var panel
var caption
var story
var heading = []
var cards = []
var sub = []
var footer
var pad
var plate
var captive
var keeper
var caged

var last_case = ""

var notice
var brief
var gauge
var prev_note = ""

var boss_panel
var title
var alert
var hp_bar
func bind(owner):
	e = owner; g = e.g; u = e.u
	panel = u.panel(u.hud, Vector2(210, 123), Vector2(860, 301), Color("06151afa"))
	u.panel(panel, Vector2(0, 0), Vector2(860, 3), Color("f5b469"))
	caption = u.label(panel, "", 25, 11, 809, 37, 25, Color("fcf3e2"), true)
	story = u.label(panel, "", 25, 49, 811, 53, 16, Color("cbe1e8"))
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in 2:
		var x = 23 + 413 * i
		var bg = u.panel(panel, Vector2(x, 110), Vector2(400, 129), Color("112f36" if not i else "30272a"))
		var ink = Color(GOLD if i else TEAL)
		u.panel(bg, Vector2(0, 0), Vector2(4, 129), ink)
		heading.append(u.label(bg, "", 16, 8, 366, 30, 19, ink, true))
		var line = u.label(bg, "", 16, 41, 365, 76, 16, Color("edf3ee"))
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.append(line)
		cards.append(u.label(bg, "", 15, 102, 366, 22, 14, ink, true))
	footer = u.label(panel, "", 22, 249, 817, 38, 16, Color("e6dace"), true, 1)
	notice = u.panel(u.hud, Vector2(31, 219), Vector2(225, 80), Color("0a1d24ee"))
	brief = u.label(notice, "", 12, 3, 204, 72, 15, Color("e7f6f4"), true)
	brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gauge = u.panel(notice, Vector2(0, 77), Vector2(225, 3), Color(TEAL))
	boss_panel = u.panel(u.hud, Vector2(405, 109), Vector2(470, 76), Color("07181eee"))
	title = u.label(boss_panel, "", 10, 1, 450, 30, 17, Color("ffce93"), true, 1)
	alert = u.label(boss_panel, "", 10, 28, 450, 36, 16, Color("fff9e8"), true, 1)
	hp_bar = u.panel(boss_panel, Vector2(0, 71), Vector2(470, 5), Color("ff9475"))
	reset()
func reset():
	if panel: panel.hide(); notice.hide(); boss_panel.hide()
	pad = null; plate = null; captive = null; keeper = null; caged = null
	last_case = ""; prev_note = ""
func ensure():
	var d = e.d
	d.merge({ "files": 0, "mara": -1, "lastcar": -1, "sailing": -1, "escape": 0.0, "rescues03": 0, "split03": false, "coil03": 0.0, "vote03": [], "end03": 0.0, "caller03": 0, "knock03": -1, "warden03": 0 })
func branch():
	var d = e.d
	d.vote03 = []; d.end03 = 0.0; d.escape = 0.0; d.coil03 = 0.0; d.warden03 = 0
func build():
	if g.phase != 8: return
	var d = e.d
	var sc = e.relato.sc
	if d.c == 3:
		var here = e.spots[2][0]
		var best = -1.0
		for j in 8:
			var offset = Vector3(10.0, 0, 0).rotated(Vector3.UP, float(j) * PI / 4.0)
			var v = e.pos(here.x + offset.x, here.z + offset.z)
			var s = 9.0 - absf(here.distance_to(v) - 10.0) + (10.0 if g.clear(here + Vector3.UP, v + Vector3.UP) else 0.0)
			if s > best: best = s; pad = v
		var root = sc.node(g.arena, pad)
		sc.box(root, 0, 0.015, 0, 3.7, 0.036, 3.7, "16343b")
		for side in [-1.0, 1.0]:
			sc.box(root, 0, 0.043, side * 1.8, 3.68, 0.021, 0.09, TEAL, true)
			sc.box(root, side * 1.8, 0.043, 0, 0.09, 0.021, 3.68, TEAL, true)
		plate = sc.word(root, Vector3(0.0, 1.58, 0.0), "02    /    FRENO", TEAL, 0.006, true, 48)
		plate.visible = false
	if d.c == 6:
		var point = e.spots[2][0]
		var base = sc.node(g.arena, point)
		base.rotation.y = -PI * 0.5
		captive = sc.person(base, 5, Vector3.ZERO, PI - .15, "Fixing_Kneeling")
		captive.weapon.hide()
		caged = sc.node(base, Vector3.ZERO)
		for j in 7: sc.box(caged, float(j) * 0.36 - 1.08, 1.18, 0.71, 0.054, 2.36, 0.054, "ae7957")
		for side in [-1.0, 1.0]:
			sc.box(caged, 1.13 * side, 1.15, 0, 0.115, 2.36, 1.54, "423f41")
			sc.box(caged, 1.13 * side, 1.13, 0.8, 0.13, 0.12, 0.05, GOLD, true)
			sc.box(base, 1.19 * side, 0.024, 0, 0.12, 0.035, 2.14, GOLD, true)
		sc.box(caged, 0, 1.15, -.81, 2.37, 2.3, 0.1, "35434a")
		sc.box(caged, 0, 2.34, 0.0, 2.43, 0.17, 1.74, "504944")
		sc.box(caged, 0, 2.35, 0.87, 2.34, 0.074, 0.04, "ffc365", true)
		sc.box(caged, 0.72, 0.96, 0.8, 0.33, 0.43, 0.14, "434a45")
		sc.box(caged, 0.72, 1.02, 0.88, 0.13, 0.12, 0.04, "ff6850", true)
		sc.box(caged, 0, 0.16, 0.69, 2.2, 0.12, 0.08, "896847")
		sc.BATCH.gather(caged)
		keeper = sc.word(base, Vector3(0, 2.79, 0), "MARA   /   06", GOLD, 0.0045, true, 24)
	if d.c == 10:
		var target = sc.node(g.arena, e.spots[1][0])
		target.rotation.y = -PI * 0.5
		for side in [-1.0, 1.0]: sc.box(target, 0.81 * side, 1.36, 0, 0.11, 2.72, 0.11, "384452")
		sc.box(target, 0, 2.11, 0, 2.25, 1.28, 0.18, "1b2b3b")
		sc.box(target, 0, 2.69, 0.1, 2.19, 0.052, 0.042, GOLD, true)
		sc.box(target, 0, 0.97, 0.09, 1.41, 0.36, 0.46, "365361")
		sc.box(target, 0, 1.16, 0.11, 1.14, 0.07, 0.43, TEAL, true)
		sc.word(target, Vector3(0, 2.04, 0.13), "06:00", GOLD, 0.013)
		sc.word(target, Vector3(0, 1.0, 0.33), "  3  1  2  ", TEAL, 0.004)
		sc.BATCH.gather(target)
	if d.c == 9:
		var v = e.spots[2][0]
		var root = sc.node(g.arena, v + Vector3(0, 0, 2.35))
		for sign in [-1.0, 1.0]:
			sc.box(root, sign * 2.23, 1.46, 0, 0.11, 2.92, 0.11, "44544e")
			sc.box(root, sign * 2.23, 2.28, 0, 0.14, 0.29, 0.15, GOLD, true)
		sc.box(root, 0, 2.95, 0, 4.62, 0.59, 0.21, "273940")
		sc.box(root, 0, 2.62, 0, 4.62, 0.05, 0.21, GOLD, true)
		sc.word(root, Vector3(0, 2.95, -.14), "04     /     12 PLAZAS", GOLD, 0.005).rotation.y = PI
		for j in 2:
			var shift = 1.95 * j - 1.0
			sc.box(root, shift, 0.51, 0, 1.03, 0.13, 2.14, "536367")
			sc.box(root, shift, 0.66, 0, 0.95, 0.22, 2.04, "cfdfd3")
			sc.box(root, shift, 0.83, -.68, 0.68, 0.14, 0.45, "f9efce")
			sc.box(root, shift, 0.8, 0.18, 0.9, 0.11, 0.97, "4a8382")
			for a in [-1, 1]: sc.box(root, shift, 0.25, a * 0.74, 0.69, 0.48, 0.097, "41505a")
		sc.BATCH.gather(root)
func key_for(r):
	if r[3] == "rescue": return "ines" if e.d.c == 4 else "simon"
	return r[3] if CASES.has(r[3]) else ""
func choice(r, p, alt):
	if key_for(r) == "": return false
	var d = e.d
	if d.n == 1: return false
	d.vote03 = [-1, -1, -1, -1]
	d.caller03 = p.slot
	d.end03 = g.stage_time + 18.0
	d.vote03[p.slot] = int(alt)
	return true
func polling(): return not e.d.get("vote03", []).is_empty()
func vote(id, k):
	if not polling(): return false
	if k in [1, 811] and g.peers.has(id):
		var p = g.peers[id]
		if p.dead <= 0: e.d.vote03[p.slot] = int(k == 811)
	return true
func decide():
	var d = e.d
	var a = d.vote03.count(0)
	var b = d.vote03.count(1)
	if a + b >= d.n: d.end03 = minf(d.end03, g.stage_time + 2.4)
	if d.end03 > g.stage_time: return
	var alt = b > a if a != b else d.vote03[d.caller03] == 1
	d.vote03 = []
	d.end03 = 0.0
	for mate in g.peers.values():
		mate.shoot = false; mate.bash = false; mate.trigger_window = 0.0
		mate.protect = maxf(mate.protect, 1.15)
	e.apply_action(e.spots[d.step], alt)
func save_once():
	if g.mode != "client" and not e.d.fight and not g.pending and not g.busy: g.diary.save(g, true)
func check_desk(p):
	var d = e.d
	if panel.visible and (d.fight or u.plano.visible or u.pause.visible): panel.hide()
	if d.fight or u.plano.visible or u.pause.visible: return
	var r = e.spots[d.step]
	var key = key_for(r)
	var running = polling()
	if key == "" or (not running and (p.dead > 0 or p.body.position.distance_squared_to(r[0]) > 19.36 or not g.clear(p.body.position + Vector3.UP * 1.26, r[0] + Vector3.UP * 1.21))):
		panel.hide()
		return
	panel.show()
	if last_case != key:
		last_case = key
		var v = CASES[key]
		caption.text = "%02d    /    " % e.chapter() + v[0].to_upper()
		story.text = v[1]
		for j in 2:
			heading[j].text = ("E     " if j == 0 else "J     ") + v[2 + j * 2]
			sub[j].text = v[3 + j * 2]
		if key == "jail":
			if d.files == 3:
				heading[0].text = "E     Usar la llave 312"
				sub[0].text = "Las dos pistas del metro abren la celda sin avisar a los guardias."
			elif not d.covert: sub[1].text = "Mara se queda atrás. La alarma ya sonó. Podrán salir sin detenerse."
		if key == "train" and d.lost & 1: sub[1].text = "El Bajo seguirá en pie y se anula el escudo. Los heridos esperan con las medicinas de Arca."
		if key == "proof" and d.mara == 1: sub[0].text = "Mara puede avisar a los testigos. Defiendan la emisora mientras huyen."
	for j in 2:
		cards[j].text = (str(d.vote03.count(j)) + (" voto" if d.vote03.count(j) == 1 else " votos") + ("    /    Tu voto" if d.vote03[g.slot] == j else "")) if running else ""
	if running:
		footer.text = "E o J para cambiar    ·    Empate decide quien inició    ·    %d s" % maxi(0, ceili(d.end03 - g.stage_time))
		u.task.text = "Votación    /    " + str(d.n - d.vote03.count(0) - d.vote03.count(1)) + " pendientes"
		u.prompt.text = ""
	else:
		footer.text = ("Tu elección quedará guardada." if d.n == 1 else "E o J abre la votación para todo el grupo.") if p.body.position.distance_to(r[0]) <= 3.45 else "Acércate un poco más para decidir."

func revive(p):
	var best = null
	var dist = 3.45
	for other in g.peers.values():
		if other == p or other.dead <= 0: continue
		var v = other.body.position.distance_to(p.body.position)
		if v < dist and g.clear(p.body.position + Vector3.UP, other.body.position + Vector3.UP):
			dist = v; best = other
	return best
func assist(p):
	var q = revive(p)
	if not q: return false
	if p.kit < 1:
		g.inform(g.roster.find_key(p.slot), "Necesitas un botiquín para ayudar")
		return true
	p.kit -= 1
	g.support10[p.slot] += 1
	q.dead = 0.0; q.hp = 100; q.rest = 5.0; q.protect = 3.0; q.body.collision_layer = 8; q.body.velocity = Vector3.ZERO
	e.d.rescues03 += 1
	g.announce(g.NAMES[p.slot] + " levantó a " + g.NAMES[q.slot] + "    /    −1 botiquín")
	return true
func free_mara(alt):
	var d = e.d
	d.mara = int(not alt)
	if not alt:
		if d.files != 3 and d.covert: e.alarm()
		e.speak("MARA   /   La ficha y la cinta. Me preguntaba quién me había oído. Ya tengo a las familias en la radio." if d.files == 3 else "MARA   /   ¡Por la ribera! Yo me ocupo de avisar a los testigos.", 6.0)
	else: e.speak("ALMA   /   ¿Por qué dejó de sonar la campana?", 5.0)
	e.step()
	save_once()
func launch():
	var d = e.d
	d.escape = g.stage_time + 36.0
	e.speak("SIMÓN   /   El remolcador sale en 36 segundos. ¡Lleven las cajas al convoy!" if d.rescue & 2 else "MUELLE   /   Treinta y seis segundos para embarcar las cajas. Salgan por el convoy.", 5.0)
	for j in mini(2 + d.n, 5):
		var v = e.spots[2][0].lerp(e.spots[3][0], 0.35 + 0.07 * j)
		e.spawn_foe(v + Vector3(1.6, 0, 3.4 * j - 5.0), false)
func escape_tick():
	var d = e.d
	if d.escape > 0.0 and g.stage_time >= d.escape:
		d.escape = 0.0; d.sailing = 0
		e.speak("MUELLE   /   Tuvimos que soltar la carga. Por tierra se llega al bosque. Salgan por el convoy.", 6.0)
func departed():
	var d = e.d
	if d.escape > g.stage_time:
		d.sailing = 1
		for mate in g.peers.values(): mate.stock[1] += 48
	else: d.sailing = 0
	d.escape = 0.0
func double_hold(dt):
	var d = e.d
	if d.c != 3 or pad == null: return
	var person = -1
	var close = -1
	for p in g.peers.values():
		if p.dead > 0: continue
		if p.body.position.distance_squared_to(pad) < 6.25: person = p.slot
		elif p.body.position.distance_squared_to(e.spots[2][0]) < 19.36: close = p.slot
	if person >= 0 and (d.n == 1 or close >= 0):
		d.coil03 = minf(2.0, d.coil03 + dt)
		if d.coil03 >= 2.0 and not d.split03:
			d.split03 = true
			d.hold += 4.0
			for other in g.peers.values(): other.kit += 1
			g.announce("Freno acoplado   /   +1 botiquín para cada uno")
	elif not d.split03: d.coil03 = 0.0
	for m in g.mobs.values():
		if m.get("type03", 0) == 3 and m.body.position.distance_squared_to(e.spots[2][0]) < 10.24:
			d.hold = maxf(0.0, d.hold - dt * 0.75); break
func note(line, value = 1.0):
	notice.show()
	if line != prev_note:
		prev_note = line
		brief.text = line
	gauge.size.x = 225.0 * clampf(value, 0.0, 1.0)
func draw_danger(p):
	var d = e.d
	var danger = ""
	var boss = null
	var urgent = -1
	for m in g.mobs.values():
		var kind = m.get("type03", 0)
		if kind == 10: boss = m
		if kind in [4, 8, 9, 10] and m.wind > 0 and m.warn > 0 and m.mark.distance_squared_to(p.body.position + Vector3.UP) < (26.0 if kind == 10 else 6.0):
			danger = "¡Cambia de posición!" if kind != 10 else "¡Sal de la marca!"
			urgent = kind
	if boss:
		boss_panel.show()
		hp_bar.size.x = 470.0 * clampf(float(boss.hp) / boss.max, 0.0, 1.0)
		title.text = "INTERVENTOR     /     " + ["RASTREO", "CERCO", "ÚLTIMO PULSO"][clampi(d.warden03 - 1, 0, 2)] + "     ·     " + str(boss.hp)
		alert.text = "¡Impacto en zona!   Dispersión" if boss.warn > 0 else ("Protegido de frente   ·   Rodeen su escudo" if boss.block else "Blindaje abierto   ·   ¡Disparen!")
	else: boss_panel.hide()
	if urgent >= 0: u.prompt.text = danger
func field(p):
	var d = e.d
	if plate:
		plate.visible = d.fight
		if d.fight: plate.text = "FRENO   /   FIJO" if d.split03 else "02   /   FRENO"
	if captive:
		caged.visible = d.mara != 1
		captive.visible = d.mara != 1 or d.step == 3
		keeper.visible = captive.visible
		var close = captive.visible and captive.global_position.distance_squared_to(g.cam.position) < 480.0
		captive.anim.active = close
		if close: captive.pose("Idle" if d.mara == 1 else "Fixing_Kneeling")
		captive.weapon.hide()
	notice.hide()
	if u.plano.visible or u.pause.visible:
		boss_panel.hide(); panel.hide(); return
	check_desk(p)
	if panel.visible: boss_panel.hide(); return
	if d.c == 5 and d.step == 3:
		if d.escape > 0.0:
			var remain = maxf(0.0, d.escape - g.stage_time)
			note("ÚLTIMA LANCHA\n%d s   /   Llega al convoy" % ceili(remain), remain / 36.0)
			u.task.text = "Huye hacia el convoy   ·   E para embarcar"
			u.subtitle.text = "Basta con que llegue uno. Si pierden la lancha, aún podrán seguir por tierra."
		else: note("LANCHA PERDIDA\nSalgan por el convoy.")
	if d.fight:
		match d.c:
			3:
				if d.split03: note("FRENO FIJO\n4 segundos ganados")
				else:
					note("FRENO   /   EXTRA\n" + ("Pisa la placa 2 s." if d.n == 1 else "Uno en la consola y otro en la placa."), d.coil03 * 0.5)
					u.cue10.text = "Freno a %d m    ·    El saboteador ralentiza el desvío" % roundi(p.body.position.distance_to(pad))
			4: note("TIRADORA\nMuévete en cuanto te marque.")
			5: note("DEVORADOR\nAbsorbe a los caídos cercanos.")
			7: note("CUSTODIO\nDispárale por detrás o rompe el escudo.")
			8: note("DOBLE\nReaparece antes de atacar. Muévete.")
			9:
				if d.step == 1: note("CARCELERO\nVigila dónde apunta la primera descarga.")
				else: note("ANDÉN 04\n" + ("Cuadrilla en la red" if d.lastcar == 1 else "Heridos a bordo"))
	if d.c == 6 and d.step in [1, 2, 3]:
		note("RASTREADORES\n" + (("¡Barrido! Agáchate" if fposmod(g.stage_time, 6.0) > 4.5 else "Pulso en %d s   /   Ctrl" % ceili(4.5 - fposmod(g.stage_time, 6.0))) if d.covert else "¡Alarma! Corta las antenas."))
	if d.c == 10 and d.step == 1: note("FRECUENCIA 312\nContesta a Alma con dos o tres golpes.")
	draw_danger(p)
	if g.peers.size() > 1 and p.dead <= 0:
		var down = revive(p)
		if down: u.cue10.text = "Q   Levantar a " + g.NAMES[down.slot] + "   /   1 botiquín"
func chart(map):
	if pad and e.d.fight:
		var xy = map.at(pad)
		map.draw_circle(xy, 7.0, Color(TEAL))
		map.words("FRENO", xy + Vector2(11, 1), 14, Color(TEAL))
func receipt():
	var d = e.d
	var text = ["Las bombas arrancan. Las casas del Bajo siguen en pie. A la entrada del hospital, una enfermera espera el segundo tren.", "La primera camilla entra en la clínica. En el Bajo, las familias escriben su dirección en el techo para que las encuentren."][int(d.lastcar == 0)]
	if d.lastcar < 0: text = "El maquinista entrega una copia del horario a cada familia."
	if d.lastcar == 1 and d.lost & 2: text = "Las bombas salvan al Bajo. Los respiradores funcionan con las baterías de Simón hasta que llega el próximo tren."
	if d.lastcar == 1 and d.lost & 1: text = "El Bajo amanece seco. Las medicinas que dejaron en el refugio mantienen estables a los doce hasta que vuelve el tren."
	if d.lastcar == 0 and d.sailing == 1: text = "Las doce camas llegan al hospital. El Bajo se inunda. El remolcador que alcanzaron anoche regresa a buscar a las familias."
	return text
func witness():
	var d = e.d
	if d.proof and d.mara == 1: return "Mara avisó a los testigos antes de la redada. Declararon los cuatro."
	if d.proof: return "Se publicó el acta. Al volver a las casas de los testigos, solo encontraron las puertas abiertas."
	return "El Consejo conserva su secreto. Las familias aún duermen en sus casas."
func echo():
	var d = e.d
	return ("MARA   /   El campanario ya tiene relevo. ¿Los oyes?" if d.mara == 1 else "ALMA   /   Hoy nadie dio las seis. Tendremos que hacerlo nosotros.")
