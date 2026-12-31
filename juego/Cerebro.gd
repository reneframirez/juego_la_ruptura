extends RefCounted
var memory = Blackboard.new()
var root = BTSelector.new()
func _init(actor):
	for field in ["alarma", "morder", "buscar", "cobertura", "flanco", "perseguir"]:
		var node = preload("res://Decision.gd").new()
		node.tactic = field
		root.add_child(node)
	root.initialize(actor, memory, actor)
func choose(data, dt):
	memory.populate_from_dict(data)
	memory.set_var("accion", "esperar")
	root.execute(dt)
	return memory.get_var("accion")
