extends SceneTree
# Personajes 0.9. uso: godot --headless --path juego -s ../herramientas/ocaso08/gente.gd -- <carpeta> saca|arma
# saca: vuelca las mallas de Brigada.gltf; gente.py las viste (pliegues, sombra, materiales); arma: guarda ocaso08/gente.res
const N = ["SuperHero_Male", "Arca", "Orco", "Bosque", "Vidente", "Rescate"]
func _init():
	var a = OS.get_cmdline_user_args()
	var d = a[0] + "/"
	if a[1] == "saca":
		var b = load("res://Brigada.gltf").instantiate()
		var sk = b.get_node("Armature/Skeleton3D")
		for n in N:
			var m = sk.get_node(n).mesh
			var s = m.surface_get_arrays(0)
			var k = s[Mesh.ARRAY_BONES].size() / s[Mesh.ARRAY_VERTEX].size()
			print(n, " superficies ", m.get_surface_count(), " huesos/vertice ", k, " lods ", m.surface_get_lods(0).size() if m.has_method("surface_get_lods") else -1, " aabb hueso ", m.get_aabb())
			var f = FileAccess.open(d + n + ".bin", FileAccess.WRITE)
			f.store_32(s[Mesh.ARRAY_VERTEX].size()); f.store_32(s[Mesh.ARRAY_INDEX].size()); f.store_32(k)
			f.store_buffer(s[Mesh.ARRAY_VERTEX].to_byte_array())
			f.store_buffer(s[Mesh.ARRAY_NORMAL].to_byte_array())
			var uv = s[Mesh.ARRAY_TEX_UV]
			if uv == null: uv = PackedVector2Array(); uv.resize(s[Mesh.ARRAY_VERTEX].size())
			f.store_buffer(uv.to_byte_array())
			f.store_buffer(s[Mesh.ARRAY_COLOR].to_byte_array())
			f.store_buffer(PackedInt32Array(Array(s[Mesh.ARRAY_BONES])).to_byte_array())
			f.store_buffer(PackedFloat32Array(Array(s[Mesh.ARRAY_WEIGHTS])).to_byte_array())
			f.store_buffer(s[Mesh.ARRAY_INDEX].to_byte_array())
	elif a[1] == "armas":
		# armas en manos de otros: una sola malla por arma y mira, con versiones simples para lejos
		var p = load("res://ocaso08/fusil.res").get_meta("mallas").duplicate()
		p.merge(load("res://ocaso08/armas.res").get_meta("mallas"))
		var fuera = {}
		for w in 11:
			for m in 3:
				var q = "a%d_" % w
				var partes = [q + "nucleo", q + "cargador", q + "corredera", q + "mira0" if m == 0 else "mira%d" % m]
				if w == 1: partes = ["nucleo", "cargador", "corredera", "mira%d" % m, "boca0", "panel"]
				var st = SurfaceTool.new()
				for z in partes: st.append_from(p[z], 0, Transform3D.IDENTITY)
				var im = ImporterMesh.new()
				var arr = st.commit_to_arrays()
				im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr)
				im.generate_lods(60.0, 25.0, [])
				fuera[w * 3 + m] = im.get_mesh()
				if m == 0: print("arma ", w, " tri ", arr[Mesh.ARRAY_INDEX].size() / 3, " lods ", im.get_surface_lod_count(0), " z ", fuera[w * 3].get_aabb())
		var r = Resource.new()
		r.set_meta("mallas", fuera)
		print("mundo ", ResourceSaver.save(r, "res://ocaso08/armas_mundo.res", ResourceSaver.FLAG_COMPRESS))
	else:
		var todo = {}
		for n in N:
			var f = FileAccess.open(d + n + "2.bin", FileAccess.READ)
			var v = f.get_32(); var i = f.get_32(); var k = f.get_32()
			var s = []
			s.resize(Mesh.ARRAY_MAX)
			s[Mesh.ARRAY_VERTEX] = f.get_buffer(v * 12).to_vector3_array()
			s[Mesh.ARRAY_NORMAL] = f.get_buffer(v * 12).to_vector3_array()
			s[Mesh.ARRAY_TEX_UV] = f.get_buffer(v * 8).to_vector2_array()
			s[Mesh.ARRAY_TEX_UV2] = f.get_buffer(v * 8).to_vector2_array()
			s[Mesh.ARRAY_COLOR] = f.get_buffer(v * 16).to_color_array()
			s[Mesh.ARRAY_BONES] = f.get_buffer(v * k * 4).to_int32_array()
			s[Mesh.ARRAY_WEIGHTS] = f.get_buffer(v * k * 4).to_float32_array()
			s[Mesh.ARRAY_INDEX] = f.get_buffer(i * 4).to_int32_array()
			var im = ImporterMesh.new()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, s, [], {}, null, n, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if k == 8 else 0)
			im.generate_lods(60.0, 25.0, [])
			print(n, " lods ", im.get_surface_lod_count(0), " tri ", i / 3)
			todo[n] = im.get_mesh()
		var r = Resource.new()
		r.set_meta("mallas", todo)
		print("gente ", ResourceSaver.save(r, "res://ocaso08/gente.res", ResourceSaver.FLAG_COMPRESS))
	quit()
