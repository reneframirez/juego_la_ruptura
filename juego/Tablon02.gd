extends MeshInstance3D
var batch02
var index02
func attach02(batch, index):
	batch02 = batch
	index02 = index
	mesh = null
	set_notify_local_transform(true)
	refresh02()
func _notification(what):
	if what in [NOTIFICATION_LOCAL_TRANSFORM_CHANGED, NOTIFICATION_VISIBILITY_CHANGED] and batch02 and is_inside_tree(): refresh02()
func refresh02():
	var pose = global_transform if visible else Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)
	batch02.set_instance_transform(index02, pose)
