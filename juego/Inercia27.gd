extends SkeletonModifier3D


var links = []
var elapsed = 0.0
var first = true
var impact = Vector3.ZERO
func trigger(skeleton, force):
	impact = force
	links.clear()
	first = true
	elapsed = 0.0
	for side in ["l", "r"]:
		for chain in [["upperarm", "lowerarm", "hand"], ["thigh", "calf", "foot"]]:
			var bind = []
			for name27 in chain: bind.append(skeleton.find_bone(name27 + "_" + side))
			if -1 not in bind: links.append([bind, [], [], [], side == "l"])
	active = true
func _process_modification():
	var sk = get_skeleton()
	if not sk or elapsed > 1.48:
		active = false
		return
	var dt = clampf(get_process_delta_time(), 0.001, 0.04)
	elapsed += dt
	var weight = smoothstep(0.02, 0.16, elapsed) * (1.0 - smoothstep(0.92, 1.48, elapsed))
	for row in links:
		var indices = row[0]
		var cur = row[1]
		var prev = row[2]
		var lengths = row[3]
		var positions = []
		for i in indices: positions.append(sk.to_global(sk.get_bone_global_pose(i).origin))
		if first:
			for j in 3:
				cur.append(positions[j])
				prev.append(positions[j] - (impact + Vector3(0.43 if row[4] else -.43, 0.4, 0)) * dt * j * 0.42)
				if j > 0: lengths.append(positions[j].distance_to(positions[j - 1]))
		cur[0] = positions[0]
		for j in [1, 2]:
			var speed = (cur[j] - prev[j]) * exp(-dt * 4.1)
			prev[j] = cur[j]
			cur[j] += speed + Vector3.DOWN * 15.0 * dt * dt
			cur[j] = cur[j].lerp(positions[j], dt * 4.5)
			cur[j].y = maxf(cur[j].y, sk.global_position.y + 0.085)
		for iteration in 3:
			for j in [1, 2]:
				var diff = cur[j] - cur[j - 1]
				var correction = diff - diff.normalized() * lengths[j - 1]
				cur[j] -= correction * (1.0 if j == 1 else 0.57)
				if j == 2: cur[j - 1] += correction * 0.43
		for j in 2:
			var bone = indices[j]
			var a = sk.get_bone_global_pose(bone)
			var b = sk.get_bone_global_pose(indices[j + 1])
			var v = (b.origin - a.origin).normalized()
			var goal = (sk.global_basis.inverse() * (cur[j + 1] - cur[j])).normalized()
			if v.length_squared() < 0.9 or goal.length_squared() < 0.9: continue
			var q = Quaternion(v, goal)
			var blend = minf(weight, 0.79 / maxf(0.01, q.get_angle()))
			a.basis = Basis(Quaternion.IDENTITY.slerp(q, blend)) * a.basis
			sk.set_bone_global_pose(bone, a)
	first = false
