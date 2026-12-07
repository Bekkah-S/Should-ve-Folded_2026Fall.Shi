extends Node
@onready var panel: Panel = $"."
@onready var raise_by_display: Label = $RaiseByDisplay


var raise_value = 0

signal slider_change(value)


func _on_confirm_pressed() -> void:
	slider_change.emit(raise_value)
	panel.visible = false





func _on_v_slider_value_changed(value: int) -> void:
	raise_value = value
	raise_by_display.text = str(value)
