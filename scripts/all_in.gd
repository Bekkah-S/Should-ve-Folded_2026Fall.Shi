extends Button

@onready var v_slider: VSlider = $"../VSlider"
@onready var ui: Control = $"../.."





func _on_pressed() -> void:
	v_slider.value_changed.emit(ui.player_status.currentChips)
	v_slider.set_value_no_signal(v_slider.max_value)
