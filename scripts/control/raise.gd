extends Button


signal bet_clicked

func _on_pressed() -> void:
	bet_clicked.emit()
