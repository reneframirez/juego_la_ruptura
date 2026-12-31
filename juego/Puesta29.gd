extends RefCounted

const BATCH = preload("res://Lote03.gd")
const INK = "101f2b"
const PALE = "d2dcda"
const STEEL = "495763"
const CYAN = "65f8ff"
const CORAL = "ff9248"
const LIME = "a4ed90"
const GLOW = "fff1b7"
const CHAR = ["VIDAL", "INÉS", "SIMÓN", "ARCHIVISTA", "CONSEJO", "BRIGADA"]
const SKINS = ["353f42", "28718b", "9a4824", "515048", "382742", "334739"]
const SIGN = ["f1c76e", "6debfc", "ff9050", "b0eb90", "ee5b61", "d2e7d2"]
var e
var g
var a
var base
var hero = []
var LEDs = { }
var lamps = []
var moving = []
var listeners = []
var pods = []
var beacon = []
var overhead
var arrow
var flare
var truck
var slot = []
var flags = []
var char_id = []
var palette
var w
var id
func node(parent, where):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = where
	return n
func lit(hex):
	if not LEDs.has(hex):
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(hex)
		LEDs[hex] = mat
	return LEDs[hex]
func box(parent, x, y, z, l, h, b, color, glow = false):
	var mesh = a.block(parent, Vector3(x, y, z), Vector3(l, h, b), color)
	if glow: mesh.material_override = lit(color)
	mesh.visibility_range_end = 72.0
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh
func word(parent, where, s, hex, size = 0.005, bill = false, far = 28):
	var label = Label3D.new()
	parent.add_child(label)
	label.font = preload("res://OpenSans-CondBold.ttf")
	label.text = s
	label.modulate = Color(hex)
	label.outline_modulate = Color("00111ac0")
	label.pixel_size = size
	label.font_size = 56
	label.outline_size = 6
	label.position = where
	label.double_sided = false
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED if bill else BaseMaterial3D.BILLBOARD_DISABLED
	label.visibility_range_end = far
	label.fixed_size = false
	return label
func light(parent, where, color, amount, radius):
	var l = OmniLight3D.new()
	parent.add_child(l)
	l.position = where
	l.light_color = Color(color)
	l.light_energy = amount
	l.omni_range = radius
	l.distance_fade_enabled = true
	l.distance_fade_begin = 19.0
	l.distance_fade_length = 7.0
	return l
func person(parent, who, where, angle, clip = "Idle"):
	var model = preload("res://Figura.gd").new()
	parent.add_child(model)
	model.position = where
	model.rotation.y = angle
	model.dress(a.rigs, 3, 0, SIGN[who])
	model.set_process(false)
	model.weapon.hide()
	model.left.hide()
	if model.support: model.support.active = false
	model.bones.get_node("Arca").material_override.set_shader_parameter("uniforme", true)
	var body = model.bones.get_node("SuperHero_Male").material_override
	body.set_shader_parameter("cloth", Color(SKINS[who]))
	body.set_shader_parameter("face", Color(["e7b694", "e8b084", "bf855b", "ce9f80", "e6b498", "ca9671"][who]) * 1.85)
	model.scale = Vector3.ONE * [1.0, 0.935, 1.035, 0.98, 1.03, 0.96][who]
	model.pose(clip, 0.92)
	model.anim.advance(0.13)
	var shoulder = BoneAttachment3D.new()
	model.bones.add_child(shoulder)
	shoulder.bone_name = "upperarm_l"
	a.cone(shoulder, Vector3(0, 0.108, 0), 0.09, 0.086, 0.075, SIGN[who], 10)
	if who in [1, 2, 4]:
		var hat = BoneAttachment3D.new()
		model.bones.add_child(hat)
		hat.bone_name = "Head"
		a.cone(hat, Vector3(0, 0.196, 0), 0.126, 0.108, 0.076, PALE if who == 1 else SKINS[who], 12)
		a.cone(hat, Vector3(0, 0.244, 0), 0.11, 0.055, 0.048, SKINS[who], 12)
		if who == 1:
			for z in [-1.0, 1.0]:
				box(hat, 0, 0.194, 0.119 * z, 0.06, 0.017, 0.015, "b52d26")
				box(hat, 0, 0.194, 0.12 * z, 0.017, 0.058, 0.015, "b52d26")
	return model
func banner(parent, where, side, small = false):
	var b = node(parent, where)
	var shade = [CYAN, CORAL, LIME][side]
	var dye = ["133650", "632828", "133e37"][side]
	box(b, 0, 0, 0, 1.16, 2.43, 0.061, dye)
	box(b, 0, 1.2, 0, 1.33, 0.065, 0.102, STEEL)
	for signum in [-1, 1]:
		box(b, signum * 0.515, 0, 0.038, 0.025, 2.26, 0.01, shade, true)
		box(b, signum * 0.15, 0.22, 0.056, 0.102, 0.73, 0.014, shade, true).rotation.z = signum * (0.47 if side == 0 else -.47)
		if side != 0: box(b, signum * 0.15, 0.8, 0.06, 0.084, 0.43, 0.014, shade, true).rotation.z = signum * 0.47
	box(b, 0, -.22, 0.06, 0.53, 0.047, 0.02, shade, true)
	word(b, Vector3(0, -.65, 0.058), ["A R C A", "R U P T U R A", "E N L A C E"][side], GLOW, 0.00275)
	if small: b.scale = Vector3.ONE * 0.65
	flags.append(b)
	return b
func pod(parent, where, num):
	var n = node(parent, where)
	box(n, 0, 0.19, 0, 1.19, 0.38, 1.1, STEEL)
	box(n, 0, 1.34, 0, 1.04, 2.28, 0.81, INK)
	box(n, 0, 1.34, 0.427, 0.81, 1.67, 0.13, "23647b")
	box(n, 0, 1.47, 0.499, 0.62, 0.97, 0.024, "133c53")
	for k in [-1, 1]:
		box(n, k * 0.5, 1.33, 0.41, 0.116, 2.33, 0.24, PALE)
		box(n, k * 0.39, 1.23, 0.528, 0.018, 1.68, 0.015, CYAN, true)
		for j in 3: box(n, k * 0.485, 0.54 + j * 0.08, 0.54, 0.135, 0.038, 0.05, STEEL)
	box(n, 0, 2.41, 0, 1.08, 0.22, 0.97, PALE)
	box(n, 0, 2.33, 0.49, 0.86, 0.28, 0.08, INK)
	word(n, Vector3(0, 2.34, 0.543), "C  /  " + str(num), GLOW, 0.0034)
	box(n, 0, 1.51, 0.535, 0.25, 0.28, 0.12, "426d79")
	box(n, 0, 1.13, 0.534, 0.49, 0.38, 0.126, "487882")
	box(n, 0, 0.73, 0.56, 0.72, 0.37, 0.19, STEEL)
	var pulse = box(n, 0, 0.75, 0.661, 0.52, 0.03, 0.02, LIME, true)
	pods.append([pulse, n])
	return n
func desk(parent, p, shade, txt):
	var n = node(parent, p)
	box(n, 0, 0.47, 0, 0.89, 0.94, 0.54, STEEL)
	box(n, 0, 0.83, 0.272, 0.8, 0.12, 0.02, INK)
	box(n, 0, 0.815, 0.296, 0.71, 0.023, 0.023, shade, true)
	for k in [-1, 1]: box(n, 0.432 * k, 0.45, 0.284, 0.024, 0.86, 0.017, PALE)
	box(n, 0, 1.235, -.085, 0.905, 0.64, 0.165, INK).rotation.x = -.18
	box(n, 0, 1.265, 0.02, 0.801, 0.46, 0.02, "114452").rotation.x = -.18
	word(n, Vector3(0, 1.28, 0.09), txt, shade, 0.00276)
	box(n, 0, 1.628, -.108, 0.89, 0.03, 0.108, shade, true)
	for j in 4: box(n, -.31 + 0.16 * j, 0.972, 0.14, 0.09, 0.028, 0.08, PALE)
	box(n, 0.325, 0.983, 0.146, 0.11, 0.043, 0.11, shade, true)
	BATCH.gather(n)
	return n
func arch(parent, where, title, shade, span = 5.5):
	var n = node(parent, where)
	for k in [-1, 1]:
		box(n, k * span, 2.69, 0, 0.3, 5.38, 0.31, STEEL)
		box(n, k * span, 3.62, 0.166, 0.068, 2.51, 0.046, shade, true)
		box(n, k * (span - .49), 4.51, 0, 0.187, 1.59, 0.21, STEEL).rotation.z = -k * 0.77
	box(n, 0, 5.16, 0, span * 2 + 0.5, 0.38, 0.37, STEEL)
	box(n, 0, 4.76, 0.11, 6.45, 1.06, 0.21, INK)
	box(n, 0, 4.2, 0.141, 6.45, 0.028, 0.182, shade, true)
	word(n, Vector3(0, 4.88, 0.241), title, shade, 0.0076)
	word(n, Vector3(0, 4.476, 0.241), "V A L L E   G R I S     /     D I S T R I T O    0 4", PALE, 0.00235)
	return n

func worksite():
	id = e.d.c
	base = node(a, Vector3.ZERO)
	w = [2, 2, 0, 2, 0, 1, 1, 2, 2, 2, e.d.result][id]
	palette = [CYAN, CORAL, LIME][w]
	if id in [1, 2]:
		base.position = Vector3(0, 0, 77 if id == 1 else 100)
		if id == 1: base.position = a.tierra(base.position)
	else:
		base.position = e.spots[0][0]
		base.rotation.y = -PI * 0.5
	var accent = [GLOW, LIME, CYAN, GLOW, CYAN, CORAL, CORAL, GLOW, GLOW, LIME, palette][id]
	var zone = id if id != 10 else [4, 5, 9][e.d.result]
	if id > 2:
		var sign = ["", "", "", "ÚLTIMO SERVICIO", "C L Í N I C A   0 4", "M U E L L E   0 9", "P A S O   S U R", "A R C H I V O", "A N D É N   0 4", "E V A C U A C I Ó N", "A M A N E C E R"][id]
		arch(base, Vector3(0, 0, -5), sign, accent, 5.0)
		for k in [-1, 1]:
			var f = (0 if k < 0 else 1) if w == 2 and id != 7 else w
			banner(base, Vector3(4.28 * k, 3.42, -4.77), f)
			box(base, 4.85 * k, 0.1, -1.9, 0.15, 0.18, 5.9, STEEL)
			box(base, 4.85 * k, 0.21, -1.9, 0.076, 0.024, 5.9, accent, true)
			for j in 4: box(base, k * 3.8, 0.018, 2.0 - j * 1.77, 0.27, 0.03, 0.98, accent if j % 2 == 0 else PALE)
		if e.d.front.has(e.map_id()):
			var winner = e.d.front[e.map_id()][0]
			banner(base, Vector3(-3.0, 2.75, -4.68), winner, true)
			word(base, Vector3(-3.0, 1.67, -4.72), "ÚLTIMA VICTORIA   /   " + e.SIDES[winner].to_upper(), PALE, 0.0029)
	if zone == 4:
		for j in 3: pod(base, Vector3(2.33 + j * 1.3, 0, -3.48), 310 + j)
		for j in 3: box(base, -3.22, 1.1 + j * 0.26, -3.46, 2.47, 0.06, 0.09, CYAN, true)
		for k in [-1, 1]: box(base, -3.26, 2.58, -3.64, 0.81 if k == 1 else 0.2, 0.2 if k == 1 else 0.81, 0.16, "ff6a61", true)
	elif zone in [3, 8]:
		for k in [-1, 1]: box(base, 0, 0.041, -5.37 + 0.81 * k, 24, 0.08, 0.079, STEEL)
		for j in 9: box(base, 0, 0.027, -2.41, 0.114, 0.04, 0.238, CORAL).position.x = j - 4
	elif zone in [1, 5, 6, 9]:
		truck = g.wild.t.map.art.create(base, "auto_" + str(0 if zone != 5 else 4), Vector3(3.26, 0, -2), -.63)
		if zone == 5:
			var hull = node(base, Vector3(-.9, 0, -6.76))
			box(hull, 0, 0.85, 0, 7.08, 1.63, 1.84, "272f36")
			box(hull, 0, 1.45, 1.0, 7.1, 0.14, 0.16, CORAL, true)
			box(hull, -.72, 2.34, 0, 2.87, 1.47, 1.45, "d8d0ad")
			for j in 4: box(hull, -1.74 + j * 0.68, 2.43, 0.733, 0.55, 0.64, 0.06, INK)
			box(hull, -.72, 3.12, 0, 3.13, 0.2, 1.61, STEEL)
			for j in 3: box(hull, 0.47 + j * 0.85, 1.97, 0.2, 0.049, 0.67, 0.052, PALE)
			box(hull, 1.32, 2.32, 0.2, 1.8, 0.043, 0.045, PALE)
			word(hull, Vector3(1.61, 0.99, 0.965), "E S P E R A N Z A    /    0 9", GLOW, 0.0042)
			for j in 3:
				box(base, -3.1, 0.48 + j * 0.932, -3.4, 2.06, 0.9, 1.68, "83553b")
				box(base, -3.1, 0.48 + j * 0.932, -2.55, 1.93, 0.06, 0.024, CORAL)
			word(base, Vector3(-3.1, 1.69, -2.51), "A L M A   /   3 1 2", GLOW, 0.0043)
		if zone == 9: pod(base, Vector3(-2.9, 0, -2.55), 312)
	elif zone == 7:
		for k in [-1, 1]:
			for j in 3:
				box(base, k * (2.19 + j * 0.81), 1.54, -3.26, 0.74, 3.08, 0.83, "363338")
				for l in 7: box(base, k * (2.19 + j * 0.81), 0.42 + l * 0.38, -2.81, 0.52, 0.026, 0.045, accent, l % 3 == 0)
	if id == 7:
		for j in 2: banner(base, Vector3(-1.2 + 2.4 * j, 2.72, -4.27), 2, true)
	var roster = [[0], [0, 5], [0, 5], [0, 1, 2], [1, 5], [2, 5], [0, 5], [3, 4], [0], [0], [0]][id].duplicate()
	if id in [8, 9, 10]:
		if e.d.rescue & 1: roster.append(1)
		if e.d.rescue & 2: roster.append(2)
	for j in roster.size():
		var q = [Vector3(-.84, 0, 0.07), Vector3(1.36, 0, -.27), Vector3(-2.34, 0, -1.17)][j]
		var who = roster[j]
		char_id.append(who)
		var actor = person(base, who, q, [PI + 0.43, PI - .66, PI + 0.58][j], "Idle_FoldArms" if j == 0 else "Idle")
		hero.append(actor)
		slot.append(q)
	overhead = word(base, Vector3(-.84, 2.23, 0.07), CHAR[roster[0]], accent, 0.0034, true, 12)
	overhead.visible = id > 2
func populate(owner):
	e = owner; g = e.g; a = g.arena
	worksite()
	if id <= 2: return
	var focal = mini(2, e.spots.size() - 1)
	if focal > 0 and id not in [6, 9, 10]:
		var station = e.spots[focal]
		preload("res://Obra02.gd").new().chapter(a, id, station[0], e.COLOR[station[4]])
	for i in range(1, e.spots.size()):
		var r = e.spots[i]
		var color = e.COLOR[r[4]]
		var group = node(a, r[0])
		group.rotation.y = -PI * 0.5
		var nameplate = r[1].to_upper()
		if r[3] not in ["train", "jail", "reply"]: desk(group, Vector3.ZERO, color, ["0" + str(i), "A / 01", "B / 02", "312"][i % 4])
		var title = word(group, Vector3(0, 3.38 if r[3] in ["train", "jail", "reply"] else 2.32, 0), nameplate, color, 0.005, true, 23)
		beacon.append([group, title])
		if r[3] == "archive293":
			for x in [-1.25, 1.25]: box(group, x, 1.73, -.62, 0.12, 3.46, 0.12, STEEL)
			box(group, 0, 3.21, -.6, 2.67, 0.72, 0.16, INK)
			word(group, Vector3(0, 3.21, -.5), "06    /    05:59", GLOW, 0.008)
			box(group, 0, 2.84, -.49, 2.52, 0.047, 0.18, GLOW, true)
			light(group, Vector3(0, 2.69, 0.55), GLOW, 1.6, 4.0)
		if r[3] == "relay293":
			for j in 2:
				var x = float(j) * 1.56 - .78
				var paint = [CYAN, CORAL][j]
				box(group, x, 1.64, -.16, 1.49, 0.44, 0.24, INK)
				box(group, x, 1.88, -.14, 1.46, 0.055, 0.26, paint, true)
				word(group, Vector3(x, 1.64, -.031), ["E   CLÍNICA", "J   AGUA"][j], paint, 0.0037)
		if r[3] == "vote": banner(group, Vector3(0.1, 3.82, -.52), r[4], true)
		if r[3] == "rescue":
			var who = 1 if id == 4 else 2
			var child = person(group, who, Vector3(-1.13, 0, -.1), PI + 0.52, "Fixing_Kneeling")
			moving.append(child)
			if id == 4: pod(group, Vector3(1.5, 0, -.3), 309)
		if r[3] == "stealth":
			for k in [-1, 1]: box(group, 0.62 * k, 2.1, 0, 0.065, 4.22, 0.065, STEEL).rotation.z = -k * 0.186
			box(group, 0, 4.37, 0, 0.14, 0.39, 0.14, "ff5d41", true)
		if r[3] == "exit" and id < 9:
			g.wild.t.map.art.create(group, "auto_4", Vector3(3.2, 0, -1.4), 0.16)
		if r[3] in ["tape", "cache", "proof"]:
			for k in [-1, 1]:
				var b = box(group, k * 1.43, 0.54, -.52, 0.71, 1.06, 0.76, "4a5757")
				word(group, Vector3(k * 1.43, 0.58, -.13), "04", color, 0.004)
		BATCH.gather(group)
	for q in e.locals29:
		var loc = node(a, q[0])
		loc.rotation.y = -PI * 0.5 if q[1] % 2 == 0 else PI * 0.5
		var c = CYAN if id == 4 else CORAL
		var villager = person(loc, 3 if q[1] % 2 else 5, Vector3.ZERO, PI - .23, "Idle_FoldArms")
		var plate = word(loc, Vector3(0, 2.29, 0), "V    /    " + e.WITNESS[q[1]][0], GLOW, 0.0045, true, 23)
		listeners.append([q[1], villager, plate])
		for k in [-1, 1]:
			box(loc, k * 1.6, 1.35, -.53, 0.082, 2.7, 0.086, STEEL)
			box(loc, k * 1.6, 2.45, -.49, 0.085, 0.097, 0.096, c, true)
		box(loc, 0, 2.79, -.43, 3.43, 0.12, 1.93, STEEL)
		box(loc, 0, 2.77, 0.55, 3.44, 0.044, 0.04, c, true)
		box(loc, -1.0, 0.41, -.61, 1.02, 0.82, 0.77, INK)
		box(loc, -1.0, 0.61, -.21, 0.91, 0.079, 0.03, c, true)
		BATCH.gather(loc)
		word(loc, Vector3(-1.0, 0.34, -.199), ["TURNO  /  06", "REFUGIO", "ADUANA", "RESERVADO"][q[1]], PALE, 0.0029)
	arrow = node(a, Vector3.ZERO)
	for k in [-1, 1]: box(arrow, k * 0.14, 0, 0, 0.41, 0.068, 0.072, "ffcf70", true).rotation.z = k * 0.74
	flare = light(arrow, Vector3.DOWN * 0.6, "ffcd88", 1.5, 4.0)

func update(dt):
	var t = g.stage_time
	for j in flags.size(): flags[j].rotation.y = sin(0.74 * t + j) * 0.034
	for row in pods: row[0].scale.x = 0.12 + 0.87 * pow(absf(cos(t * 2.35)), 7.0)
	for j in hero.size():
		var q = hero[j]
		q.visible = not (id in [4, 5] and e.d.step > 0 and j == 0)
		if e.d.fight:
			for member in e.d.get("crew", []):
				if char_id[j] == member[0]: q.visible = false
		if j == 0: overhead.visible = q.visible
		q.weapon.hide()
		q.anim.active = q.visible and q.global_position.distance_squared_to(g.cam.position) < 900.0
		q.pose("Idle_Talking" if e.d.until > g.stage_time and e.d.line.begins_with(CHAR[char_id[j]]) else "Idle")
	for row in listeners:
		var near = row[1].global_position.distance_squared_to(g.cam.position) < 480.0
		row[1].anim.active = near
		if near:
			var speaking = e.d.until > g.stage_time and e.d.line.begins_with(e.WITNESS[row[0]][0])
			row[1].pose("Idle_Talking" if speaking else "Idle_FoldArms")
			row[2].modulate = Color(LIME if e.d.tale & (1 << row[0]) else GLOW)
	for a1 in moving:
		a1.visible = e.d.step > 0 and not (e.d.step > 2 and e.d.lost & (1 if id == 4 else 2))
		a1.pose("Idle" if e.d.step > 2 else "Fixing_Kneeling")
		a1.weapon.hide()
	if truck: truck.position.z = -2.0
	if id == 6:
		for key in g.mobs:
			var m = g.mobs[key]
			if g.quality.active > 0 and not m.body.has_meta("foco"):
				var light29 = SpotLight3D.new()
				m.body.add_child(light29)
				light29.position = Vector3(0, 0.35, -.27)
				light29.rotation.x = -.18
				light29.light_color = Color("ffd679")
				light29.spot_angle = 52.0
				light29.spot_range = 17.0
				light29.light_energy = 4.7
				light29.visible = g.quality.active > 0
				m.body.set_meta("foco", true)
				box(m.body, 0, 0.38, -.42, 0.175, 0.064, 0.089, GLOW, true)
func point(p):
	if not arrow: return
	var dest = e.destination(p)
	arrow.position = dest + Vector3.UP * (2.91 + 0.14 * sin(g.stage_time * 3.0))
	arrow.rotation.y = g.yaw
	arrow.visible = true
	flare.visible = arrow.visible and g.quality.active > 0
	for j in beacon.size():
		beacon[j][1].modulate = Color(e.COLOR[e.spots[j + 1][4]]) if j + 1 >= e.d.step else Color("829093")
