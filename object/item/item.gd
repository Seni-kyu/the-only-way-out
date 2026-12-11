extends Area3D
class_name Item

@export var item_name: String = "???"
@export var type: TYPE = TYPE.UNASSIGN
enum TYPE {
	UNASSIGN,
	KEYS,
	CONSUMABLES
}

@onready var sprite: Sprite3D = $Sprite3D

var id: String

signal selected
signal unselected

var is_selected: bool = false

func _ready() -> void:
	id = (scene_file_path.split("/")[-1]).split(".")[0]

	selected.connect(_on_selected)
	unselected.connect(_on_unselected)

func pick_up() -> void:
	queue_free()

func _on_selected() -> void:
	is_selected = true
	GlobalUi.show_interact_feedback("Pick up %s" % item_name)

func _on_unselected() -> void:
	is_selected = false
	GlobalUi.hide_interact_feedback()
