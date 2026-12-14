extends StaticBody3D
class_name InteractiveObject

@export var feedback_text: String
@export_file_path("*.tscn") var key_path: String

@onready var collision_shape: CollisionShape3D = $CollisionShape3D

signal selected
signal unselected
signal activated(player: Player)
signal deactivated(player: Player)

enum STATE {
	ACTIVATE,
	ACTIVATING,
	DEACTIVATE,
	DEACTIVATING
}
var state: STATE = STATE.DEACTIVATE:
	set(value):
		state = value
		[_state_activate,
		_state_activating,
		_state_deactivate,
		_state_deactivating
		][state].call()
var accept_key_id: String = ""
var is_selected: bool = false

func _ready() -> void:
	if not key_path.is_empty():
		accept_key_id = ((key_path.split("/")[-1]).split(".")[0]).replace("_", " ")
	selected.connect(_on_selected)
	unselected.connect(_on_unselected)

func action(_player: Player) -> void:
	print("%s's action hasn't been overwritten yet." % name)

func try_key(player: Player, item_type: Item.TYPE, id: String) -> bool:
	if id == "":
		#await get_tree().process_frame
		player.exit_immovable_state()
		return false
	if accept_key_id == id:
		valid_key_action(player, item_type, id)
		return true
	else:
		invalid_key_action(player, item_type, id)
		return false

func valid_key_action(_player: Player, _item_type: Item.TYPE, _id: String) -> void:
	print("%s's valid_key_action hasn't been overwritten yet." % name)

func invalid_key_action(player: Player, _item_type: Item.TYPE, _id: String) -> void:
	await get_tree().process_frame
	GlobalUi.show_interact_feedback("Key doesn't match.")
	if player: player.exit_immovable_state()

func _on_selected() -> void:
	is_selected = true
	GlobalUi.show_interact_feedback(feedback_text)

func _on_unselected() -> void:
	is_selected = false
	GlobalUi.hide_interact_feedback()

# State's function

func _state_activate() -> void:
	collision_shape.disabled = false
	activated.emit(null)
	SoundHandler.play_sound(SoundHandler.ACTIVATED)

func _state_activating() -> void:
	collision_shape.disabled = true
	SoundHandler.play_sound(SoundHandler.ACTIVATING)

func _state_deactivate() -> void:
	collision_shape.disabled = false
	deactivated.emit(null)
	SoundHandler.play_sound(SoundHandler.ACTIVATED)

func _state_deactivating() -> void:
	collision_shape.disabled = true
	SoundHandler.play_sound(SoundHandler.ACTIVATING)
