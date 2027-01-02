extends Node3D
var body
var anim
var bones
var kind
var tech
var weapon
var left
var blade
var strike = 0.0
var hurt = 0.0
var low = false
var dead = false
var aiming = false
var motion = 0
var throwing = false
var interacting = false
var was_air = false
var landing = 0.0
var slide_out = 0.0
var takeoff = 0.0
var prior_motion = 0
var tempo = 1.0
var breath = 0.0
var sequence = 0
var reload_time = 0.0
var jump = false
var winding = false
var strong = false
var bowstring = []
var notch
var walking = 0.0
var oldpos
var action = ""
var stay = 0.0
var last_hit = 0.0
var offset = 0.0
var distance_far = false
var far_time = 0.0
var weapon_class = 1
var look_pitch = 0.0
var support
var grip_goal
var stagger = 0.0
var recover = 0.0
var prior_guard = false
var prior_strike = false
var dress_id = ""
var start = false
var crown
var profile = 0
var rig_scale = 1.0
var charging = false
var guarding = false
var smooth_pos = Vector3.ZERO
func smooth(pos, dt):
	if smooth_pos.distance_to(pos) > 2.4: smooth_pos = pos
	smooth_pos = smooth_pos.lerp(pos, 1.0 - exp(-31.0 * dt))
	position = Vector3.DOWN * 1.06 + get_parent().basis.inverse() * (smooth_pos - pos)
func variant(j):
	profile = j
	if kind == 0 and j not in [2, 6]:
		left.hide()
		if j == 3:
			weapon.scale.y = 0.61
			scale = Vector3(0.88, 0.96, 0.87)
	if j == 6:
		scale *= 1.12
		tube(weapon, Vector3(-.21, 0.78, 0), Vector3(0.21, 0.78, 0), 0.124, 0.124, "7e7a75")
	if j == 5 or j == 4:
		var collar = BoneAttachment3D.new()
		bones.add_child(collar)
		collar.bone_name = "spine_03"
		for side in [-1, 1]:
			for i in 3:
				var v = Vector3((0.17 + i * 0.063) * side, 0.04, 0.014)
				tube(collar, v, v + Vector3(0.066 * side, 0.28 - i * 0.062, 0), 0.063, 0.004, "fbb53f" if j == 5 else "52dccc")
	if j == 5: scale = Vector3(1.06, 1.04, 1.06)
func wear(node, hex):
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.metallic = 0.38
	mat.roughness = 0.47
	node.material_override = mat
func tube(root, a, b, r, t, color):
	var mesh = CylinderMesh.new()
	mesh.radial_segments = 8
	mesh.rings = 0
	mesh.height = a.distance_to(b)
	mesh.bottom_radius = r
	mesh.top_radius = t
	var piece = MeshInstance3D.new()
	piece.mesh = mesh
	root.add_child(piece)
	piece.position = (a + b) * 0.5
	piece.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
	wear(piece, color)
	return piece
func crown_for(n):
	crown = Node3D.new()
	body.add_child(crown)
	for j in 7:
		var a = TAU * j / 7
		var v = Vector3(0.131 * sin(a), 0.155, 0.131 * cos(a))
		tube(crown, v, v + Vector3(0.053 * sin(a), 0.19 if j % 2 else 0.27, 0.053 * cos(a)), 0.035, 0.004, ["d68434", "55c6da", "b7457d"][n])
	tube(crown, Vector3.UP * 0.14, Vector3.UP * 0.184, 0.145, 0.14, "dfa64c")
	var ember = ["ffb84a", "46edff", "ff5773"][n]
	for side in [-1, 1]:
		var base = Vector3(0.11 * side, 0.08, 0)
		var bend = Vector3(side * (0.23 if n == 1 else 0.31), 0.2, 0.008)
		tube(crown, base, bend, 0.074, 0.049, "615032")
		tube(crown, bend, bend + Vector3(0.09 * side, 0.31 if n == 2 else 0.16, 0.022), 0.05, 0.002, ember)
	var mantle = BoneAttachment3D.new()
	bones.add_child(mantle)
	mantle.bone_name = "spine_03"
	var plates = Node3D.new()
	mantle.add_child(plates)
	for side in [-1, 1]:
		for j in 3:
			var pa = Vector3(side * (0.14 + 0.06 * j), 0.135 - .036 * j, 0.0)
			tube(plates, pa - Vector3.UP * 0.078, pa + Vector3.UP * 0.042, 0.152 - .007 * j, 0.116, "43383a" if n != 1 else "174853")
			tube(plates, pa, pa + Vector3.UP * 0.025, 0.154, 0.138, ember)
			tube(plates, pa + Vector3.UP * 0.044, pa + Vector3(0.12 * side, 0.205 if n != 1 else 0.33, 0.026 * j), 0.064, 0.002, "dac39e" if n == 0 else ember)
	weld(plates, "placas22" + str(n))
	if n != 1:
		var iron = Node3D.new()
		weapon.add_child(iron)
		tube(iron, Vector3.DOWN * 0.29, Vector3.UP * 0.93, 0.044, 0.043, "634331")
		for side in [-1, 1]:
			var head = Vector3.UP * 0.79
			var end = head + Vector3(side * 0.26, 0, 0)
			tube(iron, head, end, 0.142, 0.18 if n == 0 else 0.106, "453f3b")
			tube(iron, end, end + Vector3(side * 0.05, 0, 0), 0.18 if n == 0 else 0.11, 0.17 if n == 0 else 0.09, ember)
			if n == 2: tube(iron, end, end + Vector3(side * 0.22, 0.115, 0), 0.106, 0.001, "e4caa2")
		weld(iron, "maza22" + str(n))
	weld(crown, "corona" + str(n))
# 0.9: mallas con pliegues, sombra y clase de material (herramientas/ocaso08/gente.py) y texturas compartidas con las armas
static var vestidos = {}
static var pertrecho
static var armas_mundo = {}
static func telas():
	if vestidos.is_empty():
		vestidos = load("res://ocaso08/gente.res").get_meta("mallas")
		preload("res://Arma.gd").modelo("nucleo")
		pertrecho = ShaderMaterial.new()
		pertrecho.shader = preload("res://Pertrecho.gdshader")
		pertrecho.set_shader_parameter("pulido", preload("res://Arma.gd").acabado.get_shader_parameter("pulido"))
	return pertrecho.get_shader_parameter("pulido")
func dress(shared, k, f, tint, rescue = false):
	tempo = randf_range(0.947, 1.05)
	breath = randf_range(0, TAU)
	kind = k
	tech = f == 0 or k == 3
	body = preload("res://Brigada.gltf").instantiate()
	add_child(body)
	body.rotation.y = PI
	bones = body.get_node("Armature/Skeleton3D")
	anim = body.get_node("AnimationPlayer")
	dress_id = "Arca" if tech else ("Orco" if k == 0 else "Bosque")
	if k == 2 and not tech: dress_id = "Vidente"
	if rescue: dress_id = "Rescate"
	var orc = dress_id == "Orco"
	body.scale = Vector3(1.23, 1.08, 1.18) if orc else Vector3.ONE
	for item in ["Arca", "Orco", "Bosque", "Vidente", "Rescate"]:
		var model = bones.get_node(item)
		if item != dress_id:
			model.free()
			continue
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://Vestuario.gdshader")
		mat.set_shader_parameter("pulido", telas())
		model.mesh = vestidos[item]
		mat.set_shader_parameter("accent", Color(tint))
		model.material_override = mat
	var skin = ShaderMaterial.new()
	skin.shader = preload("res://Traje.gdshader")
	skin.set_shader_parameter("skin", preload("res://Base_5.jpg"))
	skin.set_shader_parameter("normal_skin", preload("res://Base_4.jpg"))
	skin.set_shader_parameter("pulido", telas())
	bones.get_node("SuperHero_Male").mesh = vestidos["SuperHero_Male"]
	skin.set_shader_parameter("cloth", Color("192732" if tech else ("43302b" if orc else "2c312b")))
	skin.set_shader_parameter("face", Color(1.05, 2.1, 1.0) if orc else Color(1.7, 1.42, 1.17))
	bones.get_node("SuperHero_Male").material_override = skin
	weapon = Node3D.new()
	body.add_child(weapon)
	left = Node3D.new()
	body.add_child(left)
	if k == 0:
		blade = tube(weapon, Vector3.UP * 0.09, Vector3.UP * 0.97, 0.067, 0.003, "cbd3d5")
		blade.scale.z = 0.28
		tube(weapon, Vector3(-.137, 0.106, 0), Vector3(0.137, 0.106, 0), 0.021, 0.021, "ba8b4a")
		tube(weapon, Vector3.DOWN * 0.164, Vector3.UP * 0.11, 0.026, 0.026, "51311c")
		var shield = preload("res://kite_shield.glb").instantiate()
		left.add_child(shield)
		shield.scale = Vector3(0.79, 0.58, 0.65)
		shield.position.z = 0.13
	elif k == 2:
		tube(weapon, Vector3.DOWN * 0.78, Vector3.UP * 1.04, 0.026, 0.024, "936436")
		tube(weapon, Vector3.UP * 0.86, Vector3.UP * 1.16, 0.098, 0.001, tint)
	elif tech:
		tube(weapon, Vector3(0, 0.044, -.27), Vector3(0, 0.044, 0.38), 0.067, 0.047, "293039")
		tube(weapon, Vector3(0, 0.044, 0.31), Vector3(0, 0.044, 0.61), 0.027, 0.021, "111820")
		tube(weapon, Vector3(0, -.16, 0.14), Vector3(0, 0.05, 0.12), 0.042, 0.044, "38414a")
		tube(weapon, Vector3(0, 0.124, 0.0), Vector3(0, 0.124, 0.14), 0.033, 0.032, "1b2021")
	else:
		for signum in [-1, 1]:
			var tip = Vector3(0, 0.68 * signum, -.18)
			var mid = Vector3(0, 0.384 * signum, 0.044)
			tube(left, Vector3.ZERO, mid, 0.028, 0.024, "c48049")
			tube(left, mid, tip, 0.023, 0.009, "784129")
			bowstring.append(tube(left, tip, Vector3(0, 0, -.21), 0.004, 0.005, "c2c6c7"))
		notch = tube(left, Vector3(0, 0, -.76), Vector3(0, 0, 0.24), 0.009, 0.006, "f7dec1")
		for i in 5:
			tube(weapon, Vector3(0.02 * i, 0.27, -.12), Vector3(0.016 * i, 0.41, -.12), 0.01, 0.024, "906033")
	if tech and kind in [1, 3]:
		grip_goal = Node3D.new()
		weapon.add_child(grip_goal)
		grip_goal.position = Vector3(0, 0.005, 0.29)
		var elbow = Node3D.new()
		body.add_child(elbow)
		elbow.position = Vector3(0.58, 0.79, 0.13)
		support = TwoBoneIK3D.new()
		bones.add_child(support)
		support.set_setting_count(1)
		support.set_root_bone_name(0, "upperarm_l")
		support.set_middle_bone_name(0, "lowerarm_l")
		support.set_end_bone_name(0, "hand_l")
		support.set_target_node(0, support.get_path_to(grip_goal))
		support.set_pole_node(0, support.get_path_to(elbow))
		support.influence = 0.0
	weld(weapon, "equipo" + str(k) + str(tech) + str(tint))
	blade = null
	anim.get_animation("Sword_Idle").loop_mode = Animation.LOOP_LINEAR
	anim.get_animation("Jump").loop_mode = Animation.LOOP_LINEAR
	anim.get_animation("Slide").loop_mode = Animation.LOOP_LINEAR
	oldpos = global_position
	follow(0.001)
	anim.advance(randf_range(0.01, 0.67))
var diseased = false
var gait
var reach
func infect(type):
	diseased = true
	weapon.hide()
	left.hide()
	bones.get_node(dress_id).show()
	var skin = bones.get_node("SuperHero_Male").material_override
	skin.set_shader_parameter("cloth", Color(["41483f", "412e2b", "45494c"][type]))
	skin.set_shader_parameter("face", Color(1.26, 1.76, 1.44))
	scale = Vector3(0.93, 1.04, 0.95) if type != 2 else Vector3(1.28, 1.11, 1.31)
	var growth = BoneAttachment3D.new()
	bones.add_child(growth)
	growth.bone_name = "spine_03"
	for j in 7:
		var d = Vector3((j - 3) * 0.095, 0.16 + sin(j * 1.4) * 0.073, -.22)
		tube(growth, Vector3(0, 0.08, 0), d, 0.077, 0.027, "654138" if j % 2 else "774538")
		var tip = tube(growth, d, d * 1.23, 0.035, 0.003, "fd942d")
		tip.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	weld(growth, "brote")
	gait = AnimationTree.new()
	body.add_child(gait)
	gait.anim_player = gait.get_path_to(anim)
	var blend = AnimationNodeBlendSpace1D.new()
	for i in 3:
		var clip = AnimationNodeAnimation.new()
		clip.animation = ["Zombie_Idle", "Zombie_Walk_Fwd", "Jog_Fwd"][i]
		blend.add_blend_point(clip, i * 0.5, -1, "marcha" + str(i))
	gait.tree_root = blend
	gait.active = true
	var goal = Node3D.new()
	goal.name = "Presa"
	body.add_child(goal)
	goal.position = Vector3(0.23, 1.35, 0.74)
	reach = SkeletonIK3D.new()
	reach.root_bone = "upperarm_l"
	reach.tip_bone = "hand_l"
	reach.override_tip_basis = false
	bones.add_child(reach)
	reach.target_node = reach.get_path_to(goal)
	reach.max_iterations = 5
	reach.influence = 0.0
	reach.start()
func infected_motion(dt):
	left.hide()
	weapon.hide()
	var moving = not dead and hurt <= 0 and not winding and stay <= 0
	if gait.active != moving:
		gait.active = moving
		anim.active = not moving
		action = ""
	if moving:
		gait.set("parameters/blend_position", clampf(walking * 0.167, 0.0, 1.0))
	elif dead: pose("Death01", 1.2)
	elif hurt > 0: pose("Hit_Head", 1.57)
	else: pose("Zombie_Scratch", 1.38)
	reach.influence = lerpf(reach.influence, 0.66 if winding and not dead else 0.0, 1.0 - exp(-12.0 * dt))
	body.rotation.z = 0.087 * sin(breath * 0.86) + 0.049 * sin(breath * 2.13)
	body.rotation.x = -.14 - .072 * sin(breath * 0.83)
	body.rotation.y = PI + 0.067 * cos(breath * 1.014)
func set_active(enabled):
	if support: support.active = enabled and not distance_far
	if diseased:
		reach.active = enabled and not distance_far
		if not enabled:
			gait.active = false
			anim.active = false
		set_process(enabled)
		return
	if anim.active != enabled: anim.active = enabled
	if is_processing() != enabled: set_process(enabled)
var impact10 = 0
var side10 = 1.0
func react():
	side10 = -side10
	hurt = 0.28
var inertia27
func fall27(direction):
	if distance_far: return
	if not inertia27:
		inertia27 = preload("res://Inercia27.gd").new()
		bones.add_child(inertia27)
	inertia27.trigger(bones, direction)
func fallen():
	dead = true
	set_active(true)
	weapon.hide()
	left.hide()
func pose(which, rate = 1.0):
	if action != which:
		action = which
		anim.play(which, 0.13 if start else 0.0)
		start = true
	anim.speed_scale = rate
var last_angle = 0.0
var turn24 = 0.0
func follow(dt):
	trauma_timer292 = maxf(0.0, trauma_timer292 - dt)
	var change = global_position - oldpos
	oldpos = global_position
	var speed = Vector2(change.x, change.z).length() / maxf(0.001, dt)
	walking = lerpf(walking, minf(13.0, speed), 1.0 - exp(-11.0 * dt))
	if strike > last_hit + 0.015:
		stay = 0.44
		sequence += 1
	last_hit = strike
	stay -= dt
	hurt -= dt
	var swing = stay > 0
	recover -= dt
	stagger -= dt
	if prior_guard and not guarding and hurt > 0: stagger = 0.42
	if prior_strike and not swing and kind == 0: recover = 0.28
	prior_strike = swing
	prior_guard = guarding
	var is_archer = kind == 1 and not tech
	var nod = 0.0
	breath += dt * tempo * 2.82
	if diseased:
		infected_motion(dt)
		return
	if was_air and not jump: landing = 0.19
	if not was_air and jump: takeoff = 0.115
	was_air = jump
	if prior_motion == 1 and motion == 0: slide_out = 0.14
	prior_motion = motion
	takeoff -= dt
	landing -= dt
	slide_out -= dt
	weapon.visible = not dead and motion not in [3, 5]
	if hands_up292 and not dead:
		if reaction292 and not distance_far: reaction292.active = true
		weapon.hide()
		left.hide()
		pose("Idle")
		if support: support.influence = 0.0
		return
	if dead: pose("Death01", 1.25)
	elif motion == 5: pose("ClimbUp_1m", anim.get_animation("ClimbUp_1m").length / 1.32)
	elif interacting: pose("Fixing_Kneeling" if low else "PickUp_Table", 1.5)
	elif stagger > 0 and kind == 0: pose("Idle_Shield_Break", 1.95)
	elif throwing: pose("OverhandThrow", 1.28)
	elif motion == 3: pose("ClimbUp_1m", 2.15)
	elif motion == 1: pose("Slide")
	elif charging: pose("Shield_Dash", 1.28)
	elif guarding and walking < 0.7: pose("Sword_Block")
	elif hurt > 0 and not winding: pose(["Hit_Chest", "Hit_Head", "Hit_Knockback"][impact10], 1.69)
	elif motion == 2: pose("Roll", 2.8)
	elif jump: pose("Jump_Start" if takeoff > 0 else "Jump", 1.54)
	elif landing > 0 and not swing: pose("Jump_Land", 1.6)
	elif slide_out > 0 and not swing: pose("Slide_Exit", 1.83)
	elif reload_time > 0: pose("Pistol_Reload", 1.4)
	elif kind == 0 and profile == 2 and (winding or swing): pose("Shield_OneShot", 1.24)
	elif kind == 0 and recover > 0 and walking < 1.6 and not winding: pose("Sword_Regular_A_Rec" if sequence % 2 else "Sword_Regular_B_Rec", 2.1)
	elif kind == 0 and (winding or swing): pose("Sword_Regular_B" if strong else ("Sword_Regular_C" if sequence % 2 else "Sword_Regular_A"), 1.36 * tempo)
	elif kind == 2 and winding: pose("Spell_Simple_Enter", 1.67)
	elif kind == 2 and swing: pose("Spell_Simple_Shoot", 1.28)
	elif is_archer and (winding or stay > 0.31): pose("Arco_Tenso", 1.05)
	elif kind == 3 and walking > 1.0 and walking < 8.25 and not low and weapon_class != 0:
		var dir = global_basis.inverse() * change
		var sector = posmod(roundi(atan2(dir.x, -dir.z) * 4.0 / PI), 8) if dir.length() > 0.0005 else 0
		pose("Tactico" + str(sector), clampf(walking / 5.45, 0.84, 1.33))
	elif swing or winding: pose("Pistol_Shoot", 1.32)
	elif low: pose("Crouch_Fwd" if walking > 0.68 else "Crouch_Idle")
	elif walking > 0.7:
		var rel = global_basis.inverse() * change
		var back = rel.z > absf(rel.x) * 0.7
		pose("Sprint" if walking > 6.8 and not back else ("Jog_Fwd" if walking > 2.3 else "Walk"), (-1.0 if back else 1.0) * clampf(walking / 5.4, 0.88, 1.39) * tempo)
		if rel.length() > 0.003: nod = clampf(atan2(-rel.x, maxf(0.008, -rel.z)), -.8, 0.8)
	elif kind == 0: pose("Idle_Shield")
	elif kind == 2: pose("Spell_Simple_Idle")
	elif is_archer: pose("Arco_Listo")
	elif tech and weapon_class == 0: pose("Pistol_Aim_Up" if look_pitch > 0.22 else ("Pistol_Aim_Down" if look_pitch < -.22 else "Pistol_Aim_Neutral"))
	else: pose("Fusil")
	var relaxed = walking < 0.55 and not (swing or winding or dead or low or jump) and motion == 0
	var bank = nod * clampf(walking * 0.017, 0.0, 0.164)
	if hurt > 0:
		bank += side10 * [0.124, 0.19, 0.158][impact10] * hurt / 0.28
		body.rotation.x = lerpf(body.rotation.x, [0.13, 0.25, 0.32][impact10] * sin(PI * hurt / 0.28), minf(1.0, dt * 19.0))
	if kind == 3:
		var facing = global_rotation.y
		var twist = clampf(angle_difference(last_angle, facing) / maxf(dt, 0.009), -4.0, 4.0)
		last_angle = facing
		turn24 = lerpf(turn24, twist, 1.0 - exp(-9.0 * dt))
		if not dead and motion == 0 and not distance_far:
			bank -= turn24 * 0.023
			nod -= turn24 * 0.043
			if walking > 3.0 and not jump: bank += 0.023 * sin(breath * 4.1)
	if trauma_timer292 > 0.0:
		if trauma292 == 3: bank += 0.18 * absf(sin(breath * 3.3)) * trauma_timer292
		if trauma292 == 2: bank -= 0.15 * trauma_timer292
	if relaxed: bank += 0.021 * sin(breath * 0.69)
	if tech and swing: bank += 0.047 * stay
	if kind == 3 and not dead and motion == 0: bank += clampf((global_basis.inverse() * change).x / maxf(0.009, dt) * 0.014, -.1, 0.1)
	body.rotation.z = lerpf(body.rotation.z, bank, 1.0 - exp(-7.0 * dt))
	body.rotation.x = lerpf(body.rotation.x, (-.018 + 0.019 * sin(breath)) if relaxed else (-.048 if walking > 7.0 else 0.0), 1.0 - exp(-8.0 * dt))
	body.rotation.y = lerp_angle(body.rotation.y, PI + nod + (0.105 * sin(breath * 0.35) if relaxed else 0.0), 1.0 - exp(-10.0 * dt))
	var r = bones.get_bone_global_pose(bones.find_bone("hand_r"))
	var l = bones.get_bone_global_pose(bones.find_bone("hand_l"))
	weapon.position = r.origin + r.basis.y * 0.076
	left.position = l.origin + l.basis.y * 0.076
	if kind == 0:
		var axis = (-r.basis.x).normalized()
		if not (swing or winding): axis = (Vector3.UP + Vector3(-.31, 0, 0.45)).normalized()
		weapon.basis = Basis(Quaternion(Vector3.UP, axis))
	if is_archer:
		notch.visible = winding
		var draw = weapon.position - left.position if winding else Vector3(0, 0, -.21)
		for j in 2:
			var tip = Vector3(0, (-1 if j == 0 else 1) * 0.68, -.18)
			var part = bowstring[j]
			part.position = (tip + draw) * 0.5
			part.basis = Basis(Quaternion(Vector3.UP, (draw - tip).normalized())).scaled_local(Vector3(1, tip.distance_to(draw) / 0.68, 1))
		weapon.position = bones.get_bone_global_pose(bones.find_bone("spine_03")).origin + Vector3(-.06, 0, -.119)
	if tech and kind != 0:
		weapon.rotation.x = 0.06 if swing else (-.45 if walking > 1 else -.12)
		if kind == 2: weapon.rotation.x = 0
	if support:
		var carrying = motion == 0 and not dead and not jump and reload_time <= 0 and weapon_class != 0 and not interacting and walking < 7.5
		support.influence = lerpf(support.influence, 0.89 if carrying else 0.0, 1.0 - exp(-18.0 * dt))
		weapon.rotation.x = lerpf(weapon.rotation.x, -clampf(look_pitch, -.83, 0.83), 0.87 if carrying else 0.18)
		weapon.scale.z = 1.0 if carried292 else (0.46 if weapon_class == 0 else (1.19 if weapon_class == 4 else 1.0))
		if carried292:
			var sprinting = walking > 7.4 and not low and not swing
			var dip = clampf((walking - 5.7) * 0.09, 0.0, 0.43) if not swing else 0.0
			weapon.rotation.x += dip + 0.09 * maxf(stay, 0.0)
			weapon.rotation.y = lerpf(weapon.rotation.y, -.43 if sprinting else -.018, 1.0 - exp(-dt * 13.0))
			weapon.rotation.z = lerpf(weapon.rotation.z, -.72 if reload_time > 0 else 0.06 * sin(breath) * dip, 1.0 - exp(-dt * 12.0))
			if trauma292 == 2 and trauma_timer292 > 0.0: weapon.rotation.x += 0.49 * trauma_timer292
	if crown: crown.position = bones.get_bone_global_pose(bones.find_bone("Head")).origin
func _process(dt):
	if not visible or not is_visible_in_tree(): return
	far_time += dt
	if distance_far and far_time < 0.075: return
	follow(far_time)
	far_time = 0.0


static var attachments = { }
func weld(root, key):
	var batch = ArrayMesh.new()
	if not attachments.has(key):
		for light in [false, true]:
			var builder = SurfaceTool.new()
			builder.begin(Mesh.PRIMITIVE_TRIANGLES)
			var count = 0
			for c in root.get_children():
				if not (c is MeshInstance3D): continue
				var mat = c.material_override
				if (mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED) != light: continue
				var data = c.mesh.get_mesh_arrays()
				var normal_basis = c.basis.inverse().transposed()
				for i in data[Mesh.ARRAY_INDEX]:
					builder.set_normal((normal_basis * data[Mesh.ARRAY_NORMAL][i]).normalized())
					builder.set_color(mat.albedo_color)
					builder.add_vertex(c.transform * data[Mesh.ARRAY_VERTEX][i])
					count += 1
			if count == 0: continue
			var paint = StandardMaterial3D.new()
			paint.vertex_color_use_as_albedo = true
			paint.vertex_color_is_srgb = true
			paint.metallic = 0.38
			paint.roughness = 0.47
			if light: paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			else:
				telas()
				paint = pertrecho
			builder.set_material(paint)
			builder.index()
			builder.commit(batch)
		attachments[key] = batch
	for c in root.get_children():
		if c is MeshInstance3D: c.free()
	var packed = MeshInstance3D.new()
	packed.mesh = attachments[key]
	root.add_child(packed)

func helmet27(faction):
	var helmet = BoneAttachment3D.new()
	bones.add_child(helmet)
	helmet.bone_name = "Head"
	var color27 = ["58e9f9", "ff8b40", "e895fa", "a6f397"][faction]
	var shell = ["233b48", "483226", "47374c", "284a3a"][faction]
	for s in [-1, 1]:
		var ear = Vector3(s * 0.122, 0.067, 0.003)
		tube(helmet, ear, ear + Vector3(0.025 * s, 0, 0), 0.064, 0.052, shell)
		tube(helmet, ear + Vector3(0.023 * s, 0, 0), ear + Vector3(0.032 * s, 0, 0), 0.032, 0.029, color27)
		if faction % 2 == 1:
			tube(helmet, ear + Vector3.UP * 0.02, ear + Vector3(s * 0.043, 0.132, -.061), 0.028, 0.003, "dfbe8e")
		else:
			tube(helmet, ear + Vector3.UP * 0.022, ear + Vector3(0, 0.156, -.03), 0.009, 0.006, "313838")
		tube(helmet, Vector3(s * 0.101, 0.074, 0.09), Vector3(0, 0.067, 0.136), 0.025, 0.018, shell)
		tube(helmet, Vector3(s * 0.093, 0.079, 0.109), Vector3(0, 0.075, 0.148), 0.011, 0.008, color27)
	tube(helmet, Vector3.UP * 0.13, Vector3.UP * 0.194, 0.133, 0.081, shell)
	tube(helmet, Vector3.UP * 0.138, Vector3.UP * 0.151, 0.134, 0.124, color27)
	weld(helmet, "visor27" + str(faction))
# 0.13: personajes hechos con fotos (herramientas/tren13/persona.py). Reemplazan cuerpo y ropa sin tocar huesos ni animaciones
static var elenco = {}
var persona
var persona_id = ""
func disfraz(quien, color = ""):
	if elenco.is_empty(): elenco = load("res://tren13/gente.res").get_meta("mallas")
	if not persona:
		var cuerpo = bones.get_node("SuperHero_Male")
		for c in bones.get_children():  # cuerpo, ropa, ojos y equipo
			if c is BoneAttachment3D or c is MeshInstance3D: c.hide()
		for part in pack292: part.queue_free()
		pack292.clear()
		body.scale = Vector3.ONE
		persona = MeshInstance3D.new()
		persona.name = "Persona"
		bones.add_child(persona)
		persona.skin = cuerpo.skin
		persona.skeleton = NodePath("..")
		persona.material_override = ShaderMaterial.new()
		persona.material_override.shader = preload("res://Persona13.gdshader")
		persona.lod_bias = cuerpo.lod_bias
	persona_id = quien
	persona.mesh = elenco[quien]
	var m = persona.material_override
	m.set_shader_parameter("piel", load("res://tren13/%s.res" % quien))
	m.set_shader_parameter("pulido", 1.0 if quien == "centinela" else (0.35 if quien == "soldado" else 0.0))
	m.set_shader_parameter("fuerza", {"criatura": 2.2, "soldado": 0.9, "centinela": 1.5, "habitante": 0.0}[quien])
	m.set_shader_parameter("brillo", Color(color if color != "" else "ffae3c"))
func harness(faction):
	if persona: return
	helmet27(faction)
	var root = BoneAttachment3D.new()
	bones.add_child(root)
	root.bone_name = "spine_03"
	var accent = ["55f3ff", "ff9846", "e895fa", "a6f397"][faction]
	for s in [-1, 1]:
		tube(root, Vector3(s * 0.204, 0.166, 0.026), Vector3(s * 0.115, -.208, 0.155), 0.036, 0.03, "212b2d")
		tube(root, Vector3(s * 0.204, 0.166, -.019), Vector3(s * 0.094, -.19, -.159), 0.035, 0.029, "2f3533")
		for j in 2:
			var q = Vector3(s * (0.058 + j * 0.095), -.186, 0.16)
			tube(root, q, q + Vector3.UP * 0.134, 0.054, 0.05, "3a4b4c" if faction == 0 else "604336")
			tube(root, q + Vector3.UP * 0.116, q + Vector3.UP * 0.131, 0.056, 0.055, accent)
		tube(root, Vector3(s * 0.09, -.146, -.16), Vector3(s * 0.09, 0.108, -.183), 0.11, 0.094, "252e31")
		tube(root, Vector3(s * 0.09, 0.041, -.179), Vector3(s * 0.09, 0.062, -.179), 0.105, 0.105, accent)
	if faction % 2 == 0:
		tube(root, Vector3(-.184, 0.12, -.14), Vector3(-.185, 0.39, -.15), 0.011, 0.006, "243540")
		tube(root, Vector3(-.184, 0.38, -.15), Vector3(-.185, 0.402, -.15), 0.012, 0.01, accent)
		for j in 3:
			tube(root, Vector3(-.127, 0.08 - j * 0.077, 0.14), Vector3(0.127, 0.08 - j * 0.077, 0.14), 0.043, 0.039, "375161")
	else:
		for s in [-1, 1]:
			for j in 4:
				var q = Vector3(s * (0.035 + 0.042 * j), 0.11 - .035 * j, 0.143)
				tube(root, q, q + Vector3(0.035 * s, 0.074, 0.018), 0.033, 0.006, "b6854d")
	weld(root, "chest24" + str(faction))

var gear_code292 = -1
var gun_code292 = -1
var pack292 = []
var carried292
var trauma292 = 0
var trauma_timer292 = 0.0
var hands_up292 = false
func gear292(tone, job):
	if persona: return
	tone = clampi(tone, 0, 3); job = clampi(job, 0, 2)
	if tone * 3 + job == gear_code292: return
	gear_code292 = tone * 3 + job
	for part in pack292: part.queue_free()
	pack292.clear()
	var shop = preload("res://Forja292.gd").new()
	for i in 4:
		var socket = BoneAttachment3D.new()
		bones.add_child(socket)
		socket.bone_name = ["spine_03", "Head", "upperarm_l", "upperarm_r"][i]
		var m = MeshInstance3D.new()
		m.mesh = shop.get_mesh(tone, [7, 8, 9, 9][i], job if i < 2 else i - 2)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 30.0 if i < 2 else 16.0
		socket.add_child(m)
		pack292.append(socket)
func arm292(w, config):
	var key = w * 32 + config
	if key == gun_code292: return
	gun_code292 = key
	if not carried292:
		for node in weapon.get_children():
			if node is MeshInstance3D: node.hide()
		carried292 = MeshInstance3D.new()
		weapon.add_child(carried292)
		carried292.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		carried292.rotation.y = PI
		carried292.position = Vector3(0, 0.068, 0)
	if armas_mundo.is_empty(): armas_mundo = load("res://ocaso08/armas_mundo.res").get_meta("mallas")
	telas()
	carried292.mesh = armas_mundo[w * 3 + config % 3]
	carried292.material_override = preload("res://Arma.gd").acabado if w == 1 else preload("res://Arma.gd").acabado2
	carried292.scale = Vector3.ONE * 0.79
	if grip_goal: grip_goal.position = Vector3(0, 0.024, 0.316 if w not in [0, 8] else 0.069)
func wound292(zone):
	impulse292(zone)
	trauma292 = zone
	trauma_timer292 = 0.72
	impact10 = 1 if zone == 1 else (2 if zone == 3 else 0)
	react()

var reaction292
func impulse292(zone, raised = false):
	if distance_far or dead: return
	if not reaction292:
		reaction292 = preload("res://Reflejos292.gd").new()
		bones.add_child(reaction292)
		reaction292.setup(self)
	reaction292.kind = zone
	reaction292.decay = 0.37
	reaction292.sign292 = side10
	reaction292.yield_pose = raised
	reaction292.active = true

func surrender292():
	hands_up292 = true
	weapon.hide()
	impulse292(0, true)
