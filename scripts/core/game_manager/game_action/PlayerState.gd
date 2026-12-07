extends Node
@onready var hands_evaluation: Node = $"../HandsEvaluation"
@onready var ui: Control = $"../../../UI"

signal player_chips(playerChips)

var currentChips := 1000:
	set(value):
		currentChips = value
		player_chips.emit(currentChips)
		
var player_hand = []

func bet(amount):
	currentChips -= amount
	return currentChips


func _on_ui_player_bet(amount) -> void:
	currentChips -= amount


#check if fold

var player_has_folded = false


func _on_ui_player_folded() -> void:
	player_has_folded = true
