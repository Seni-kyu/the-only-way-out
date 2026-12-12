extends Area3D
class_name Item

@export var item_name: String = "???"
@export var type: TYPE = TYPE.UNASSIGN
enum TYPE {
	UNASSIGN,
	KEYS,
	CONSUMABLES
}
@export var quantity: int = 1
@export var stackable: bool = false

@onready var sprite: Sprite3D = $Sprite3D

var id: String

signal picked_up
signal selected
signal unselected

var is_selected: bool = false

func _ready() -> void:
	id = ((scene_file_path.split("/")[-1]).split(".")[0]).replace("_", " ")

	selected.connect(_on_selected)
	unselected.connect(_on_unselected)

func pick_up() -> void:
	if Inventory.try_add_item(type, id, sprite.texture, quantity, stackable):
		queue_free()
		#GlobalUi.hide_interact_feedback()
		picked_up.emit()
	else:
		GlobalUi.show_interact_feedback("Inventory is full.")

func _on_selected() -> void:
	is_selected = true

func _on_unselected() -> void:
	is_selected = false
	GlobalUi.hide_interact_feedback()
