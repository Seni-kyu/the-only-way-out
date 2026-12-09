extends SpotLight3D
class_name Flashlight

@export var brightness_graph: Curve

signal state_changed(new_state: STATE)

var battery_life_max: float = 10.0
var battery_life: float = 10.0

enum STATE {
	ON,
	OFF
}
var state: STATE = STATE.OFF:
	set(value):
		if state == value: return
		state = value
		state_changed.emit()
		[_state_on, _state_off][value].call()

func toggle() -> void:
	match state:
		STATE.ON:
			state = STATE.OFF
		STATE.OFF:
			state = STATE.ON

func _state_on() -> void:
	visible = true

func _state_off() -> void:
	visible = false
