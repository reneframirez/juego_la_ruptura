extends BTAction

var tactic = ""
func _tick(_delta: float) -> Status:
	if not blackboard.get_var(tactic, false): return FAILURE
	blackboard.set_var("accion", tactic)
	return SUCCESS
