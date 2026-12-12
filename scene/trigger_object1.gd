extends Area3D

@export var blood_label: Label3D

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		blood_label.text = "It's all\n pointless"
		queue_free()
