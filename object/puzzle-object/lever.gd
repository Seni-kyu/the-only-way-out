extends InteractiveObject

@onready var lever: MeshInstance3D = get_parent()
var lever_tween: Tween

func action(player: Player) -> void:
	if state in [STATE.ACTIVATING, STATE.DEACTIVATING]: return
	state = STATE.ACTIVATING
	animated_lever(Vector3(PI * 0.75, 0.0, 0.0))
	activated.emit(player)

func animated_lever(new_rotation: Vector3) -> void:
	if lever_tween: lever_tween.kill()
	lever_tween = create_tween()\
		.set_trans(Tween.TRANS_SINE)
	lever_tween.set_ease(Tween.EASE_OUT)
	lever_tween.tween_property(lever, "rotation", new_rotation, 0.25)
	lever_tween.set_ease(Tween.EASE_IN_OUT)
	lever_tween.tween_property(lever, "rotation", Vector3.ZERO, 0.25)
