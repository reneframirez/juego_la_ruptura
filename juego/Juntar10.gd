extends RefCounted
# Une las piezas sueltas de un mismo objeto que comparten material: se dibujan de una vez y no de a una.
static func grupo(padre):
	var por = {}
	for q in padre.get_children():
		if not q is MeshInstance3D or not q.mesh is BoxMesh or not q.material_override or q.get_child_count() or q.get_script() or not q.visible: continue
		var m = q.material_override
		if m is StandardMaterial3D and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue
		var clave = m
		if m is StandardMaterial3D and m.albedo_texture == null: clave = m.shading_mode
		if not por.has(clave): por[clave] = []
		por[clave].append(q)
	for clave in por:
		if por[clave].size() < 2: continue
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in por[clave]:
			var a = q.mesh.surface_get_arrays(0)
			var n = a[Mesh.ARRAY_VERTEX].size()
			var c = PackedColorArray(); c.resize(n)
			c.fill(q.material_override.albedo_color if clave is int else Color.WHITE)
			a[Mesh.ARRAY_COLOR] = c
			var t = ArrayMesh.new()
			t.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			st.append_from(t, 0, q.transform)
		var o = MeshInstance3D.new()
		o.mesh = st.commit()
		o.material_override = color(clave) if clave is int else clave
		o.cast_shadow = por[clave][0].cast_shadow
		for q in por[clave]: q.free()
		padre.add_child(o)
static var colores = {}
static func color(modo):
	if not colores.has(modo):
		var m = StandardMaterial3D.new()
		m.roughness = 0.89
		m.shading_mode = modo
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		colores[modo] = m
	return colores[modo]
