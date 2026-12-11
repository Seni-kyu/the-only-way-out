extends PanelContainer
class_name UIBottomPanel

@onready var stamina: ProgressBar = $HBox/FlashlightLife/GridContainer/Stamina
@onready var battery: ProgressBar = $HBox/FlashlightLife/GridContainer/Battery

func set_stamina_value(value: float) -> void:
	stamina.value = value

func set_stamina_max_value(max_value: float) -> void:
	stamina.max_value = max_value

func set_battery_value(value: float) -> void:
	battery.value = value

func set_battery_max_value(max_value: float) -> void:
	battery.max_value = max_value
