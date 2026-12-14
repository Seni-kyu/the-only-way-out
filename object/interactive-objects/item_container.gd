extends InteractiveObject
class_name ItemContainer

@export var items: Array[Item]
@export var door: Door

func _ready() -> void:
	door.activated.connect(_on_door_opened)
	door.deactivated.connect(_on_door_closed)
	door.key_path = key_path
	make_all_item_unpickable()

# Internal Helpers

func make_all_item_pickable() -> void:
	for item in items:
		item.make_pickable()

func make_all_item_unpickable() -> void:
	for item in items:
		if !item: print(get_path())
		item.make_unpickable()

# Signal

func _on_door_opened(_player: Player) -> void:
	make_all_item_pickable()
	door.collision_shape.queue_free()

func _on_door_closed(_player: Player) -> void:
	make_all_item_unpickable()
	
