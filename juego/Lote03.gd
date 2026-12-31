extends RefCounted

static var paints = { }
static func gather(parent):
	var batches = [[], []]
	for node in parent.get_children():
		if not (node is MeshInstance3D) or not (node.mesh is BoxMesh) or not node.visible: continue
		var mat = node.material_override
		if not (mat is StandardMaterial3D) or mat.albedo_texture or node.get_child_count() > 0: continue
		if node.get_meta("anim03", false): continue
		var k = int(mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED)
		batches[k].append(node)
	for k in 2:
		if batches[k].size() < 3: continue
		if not paints.has(k):
			var mat = StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo = true
			mat.vertex_color_is_srgb = true
			mat.roughness = 0.86
			if k: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			paints[k] = mat
		var v = PackedVector3Array()
		var normals = PackedVector3Array()
		var color = PackedColorArray()
		var ids = PackedInt32Array()
		for m in batches[k]:
			var values = m.mesh.get_mesh_arrays()
			var x = m.transform
			var c = m.material_override.albedo_color
			var begin = v.size()
			for j in values[Mesh.ARRAY_INDEX]: ids.append(begin + j)
			for a in values[Mesh.ARRAY_VERTEX]: v.append(x * a); color.append(c)
			for normal in values[Mesh.ARRAY_NORMAL]: normals.append((x.basis * normal).normalized())
			m.free()
		var mesh = ArrayMesh.new()
		var arr = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = normals
		arr[Mesh.ARRAY_COLOR] = color
		arr[Mesh.ARRAY_INDEX] = ids
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var result = MeshInstance3D.new()
		result.mesh = mesh
		result.material_override = paints[k]
		result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		result.visibility_range_end = 56.0
		parent.add_child(result)
