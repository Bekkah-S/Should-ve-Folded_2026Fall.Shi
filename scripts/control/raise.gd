extends Button

@onready var v_slider: VSlider = $"../Panel/VSlider"
@onready var ui: Control = $".."

@onready var panel: Panel = $"../Panel"

func _on_pressed() -> void:
	
	if panel.visible == false:
		panel.visible = true
		panel.raise_value = 0
		ui.slider_reset()
	else:
		panel.slider_change.emit(panel.raise_value)
		panel.visible = false
		v_slider.value = 0

		
