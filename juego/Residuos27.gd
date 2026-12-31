extends MultiMeshInstance3D

const LIMIT = 112
var cursor = 0
var active = []
var pool = []
var used = 0
var blank = Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3(0, -500, 0))
func _ready():
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var piece = BoxMesh.new()
	piece.material = mat
	var batch = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.instance_count = LIMIT
	batch.mesh = piece
	multimesh = batch
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in LIMIT:
		batch.set_instance_transform(i, blank)
		pool.append([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Basis(), 0.0, 0.0, 0.0, 0.0, -900.0, 0])
	hide()
	set_process(false)
func emit(pos, v, size, ink, life, gravity, rot, spin):
	var i = cursor
	cursor = (cursor + 1) % LIMIT
	var row = pool[i]
	if row[4] <= 0: active.append(i)
	row[0] = pos
	row[1] = v
	row[2] = size
	row[3] = rot
	row[4] = life
	row[5] = life
	row[6] = gravity
	row[7] = spin
	row[8] = -900.0
	row[9] = 0
	multimesh.set_instance_color(i, Color(ink))
	multimesh.set_instance_transform(i, Transform3D(rot.scaled_local(size), pos))
	show()
	set_process(true)
	used += 1
func line(a, b, c):
	var delta = b - a
	var length = delta.length()
	if length < 0.08: return
	var basis27 = Basis.looking_at(delta.normalized(), Vector3.RIGHT if absf(delta.y / length) > 0.99 else Vector3.UP)
	emit((a + b) * 0.5, Vector3.ZERO, Vector3(0.012, 0.012, length), c, 0.049, 0.0, basis27, 0.0)
func shell(cam):
	var saved = cursor
	var q = cam.position + cam.global_basis * Vector3(0.117, -.062, -.29)
	emit(q, cam.global_basis * Vector3(randf_range(1.31, 1.84), randf_range(0.55, 0.87), -.26), Vector3(0.009, 0.009, 0.031), "e0ad60", 1.18, 9.81, cam.global_basis, 19.0)
	var ground = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q + cam.global_basis.x * 0.8, q + cam.global_basis.x * 0.8 + Vector3.DOWN * 4.0, 1))
	if not ground.is_empty(): pool[saved][8] = ground.position.y + 0.009
func impact(end, normal, skin, detail):
	var spark = skin in ["steel", "block"]
	var wood = skin == "timber"
	var glass = skin == "glass299"
	var smoke = skin == "wall"
	var shade = "77a160" if skin == "grass" else ("ddae73" if wood else ("c9bda4" if smoke else "b04f38"))
	var n = 2 if detail == 0 else (5 if detail == 1 else 8)
	for i in n:
		var v = Vector3(randf_range(-1.0, 1.0), randf_range(-.28, 1.0), randf_range(-1.0, 1.0))
		v = (v + normal * 1.43).normalized()
		var size = Vector3(0.013, 0.013, 0.146) if spark else (Vector3(0.018, 0.023, 0.084) if wood else Vector3(0.037, 0.049, 0.041))
		if spark:
			v = (v + normal * 0.36).normalized()
			size.z = randf_range(0.084, 0.21)
		elif smoke:
			size *= randf_range(0.55, 1.2)
		elif wood:
			v.y += 0.45
			size.z *= randf_range(0.6, 1.76)
		if glass:
			shade = "78e0ec" if i % 2 else "defdff"
			size = Vector3(0.032, 0.01, 0.108)
			v.y -= 0.39
		var basis27 = Basis.looking_at(v, Vector3.RIGHT if absf(v.y) > 0.99 else Vector3.UP)
		var life = randf_range(0.15, 0.34)
		emit(end + normal * 0.02, v * (5.3 if spark else 2.1), size, ("ffb150" if i % 2 else "fff0c4") if spark else shade, life, 7.0, basis27, 0.0 if spark else 13.0)
	if smoke and detail > 1:
		for j in 3: emit(end + normal * 0.03, normal * 0.34 + Vector3(0, 0.27 + j * 0.16, 0), Vector3(0.095, 0.064, 0.076), "908679", 0.41, -.43, Basis(), 5.0)
func _process(dt):
	for j in range(active.size() - 1, -1, -1):
		var i = active[j]
		var row = pool[i]
		row[4] -= dt
		if row[4] <= 0:
			active.remove_at(j)
			multimesh.set_instance_transform(i, blank)
			continue
		row[1].y -= dt * row[6]
		row[0] += row[1] * dt
		if row[0].y < row[8] and row[1].y < 0:
			row[0].y = row[8]
			row[1] = Vector3(row[1].x * 0.57, -row[1].y * 0.31, row[1].z * 0.57)
			row[7] *= 0.57
			row[9] += 1
			if row[9] >= 2:
				row[6] = 0.0
				row[1] = Vector3.ZERO
				row[7] = 0.0
		if row[7] != 0: row[3] = row[3].rotated(Vector3.RIGHT, dt * row[7])
		var fade = minf(1.0, row[4] * 2.4 / row[5])
		multimesh.set_instance_transform(i, Transform3D(row[3].scaled_local(row[2] * fade), row[0]))
	if active.is_empty():
		hide()
		set_process(false)
