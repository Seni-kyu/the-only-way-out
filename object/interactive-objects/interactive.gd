extends StaticBody3D
class_name InteractiveObject

@export var feedback_text: String
@export_file_path("*.tscn") var key_path: String

@onready var collision_shape: CollisionShape3D = $CollisionShape3D

signal selected
signal unselected

var accept_key_id: String = ""
var is_selected: bool = false

func _ready() -> void:
	selected.connect(_on_selected)
	unselected.connect(_on_unselected)

#func _input(event: InputEvent) -> void:
	#if not is_selected: return
	#if event is InputEventKey:
		#if Input.is_action_just_pressed("action_interact"):
			#action()

func action(_player: Player) -> void:
	print("%s's action hasn't been overwritten yet." % name)

func try_key(player: Player, id: String) -> void:
	if accept_key_id == id:
		valid_key_action(player)
	else:
		invalid_key_action(player)
		pass

func valid_key_action(_player: Player) -> void:
	print("%s's valid_key_action hasn't been overwritten yet." % name)

func invalid_key_action(_player: Player) -> void:
	print("%s's invalid_key_action hasn't been overwritten yet." % name)

func _on_selected() -> void:
	is_selected = true
	GlobalUi.show_interact_feedback(feedback_text)

func _on_unselected() -> void:
	is_selected = false
	GlobalUi.hide_interact_feedback()
