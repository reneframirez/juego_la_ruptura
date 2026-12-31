extends MeshInstance3D
var mouth = 0.0
var center = 0.0
func _process(_dt):
	var camera = get_viewport().get_camera_3d()
	if not camera: return
	var p = camera.global_position
	var outer = absf(p.x) - mouth
	var show_room = p.y < 0.35 or (outer > -1.5 and absf(p.z - center) < 6.0 + maxf(outer, 0.0) * 1.6)
	if visible != show_room: visible = show_room
