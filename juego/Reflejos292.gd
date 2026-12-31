extends SkeletonModifier3D

var owner292
var kind = 0
var decay = 0.0
var sign292 = 1.0
var yield_pose = false
var bones292 = []
func setup(actor):
	owner292 = actor
	var sk = actor.bones
	for name292 in ["spine_03", "Head", "upperarm_l", "upperarm_r", "thigh_l", "thigh_r", "lowerarm_l", "lowerarm_r", "hand_l", "hand_r"]:
		bones292.append(sk.find_bone(name292))
func bend(sk, i, axis, angle):
	var id = bones292[i]
	if id < 0: return
	var transform = sk.get_bone_global_pose(id)
	transform.basis = Basis(axis, angle) * transform.basis
	sk.set_bone_global_pose(id, transform)
func direct(sk, from, to, dir):
	var id = bones292[from]
	var target = bones292[to]
	if id < 0 or target < 0: return
	var t = sk.get_bone_global_pose(id)
	var unit = (sk.get_bone_global_pose(target).origin - t.origin).normalized()
	t.basis = Basis(Quaternion(unit, dir.normalized())) * t.basis
	sk.set_bone_global_pose(id, t)
func _process_modification():
	var sk = get_skeleton()
	if not sk: return
	if owner292.dead or owner292.distance_far:
		active = false
		return
	if yield_pose:
		for i in 2:
			var s = 1.0 if i == 0 else -1.0
			direct(sk, 2 + i, 6 + i, Vector3(s, 0.38, 0.14))
			direct(sk, 6 + i, 8 + i, Vector3(s * 0.08, 1.0, 0.24))
		return
	decay = maxf(0.0, decay - get_process_delta_time())
	var factor = sin((1.0 - decay / 0.37) * PI) * decay / 0.37
	if decay <= 0.0: active = false; return
	bend(sk, 0, Vector3.RIGHT, -.29 * factor)
	bend(sk, 0, Vector3.UP, 0.27 * sign292 * factor)
	if kind == 1: bend(sk, 1, Vector3.RIGHT, -.54 * factor)
	elif kind == 2: bend(sk, 2 if sign292 > 0 else 3, Vector3.BACK, 0.62 * sign292 * factor)
	elif kind == 3: bend(sk, 4 if sign292 > 0 else 5, Vector3.RIGHT, 0.62 * factor)
