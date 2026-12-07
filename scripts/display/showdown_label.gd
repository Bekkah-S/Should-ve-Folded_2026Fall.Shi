extends Label


func _on_ui_showdown_display(winner: Variant) -> void:
	if winner == "Bix":
		text = "YOU WON!!"
	if winner == "bot1":
		text = "You lost..."
