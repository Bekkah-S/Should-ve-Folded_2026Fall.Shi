extends Label

 


func _on_ui_showdown_hands(hand1: String, hand2: String) -> void:
	text = "Your hand: " + hand1 + "\n" + "Opponent's hand: " + hand2
