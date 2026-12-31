extends SceneTree
func _initialize():
	print(ProjectSettings.save_custom(OS.get_cmdline_user_args()[0])); quit()
