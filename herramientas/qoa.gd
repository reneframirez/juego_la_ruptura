extends SceneTree
func _initialize():
	var out := OS.get_cmdline_user_args()[0]
	for d in ["res://", "res://eco"]:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".wav.import"):
				var p: String = d.path_join(f.trim_suffix(".import")); var r: AudioStreamWAV = load(p)
				var w := FileAccess.open(out.path_join(p.trim_prefix("res://").replace("/", "__") + "." + str(r.format) + "." + str(r.mix_rate) + ".raw"), FileAccess.WRITE); w.store_buffer(r.data)
	quit()
