extends Area3D

@export var corpse: Sprite3D

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		corpse.hide()
		queue_free()
