extends Node

var bot_chips = 1000
var bot_hand = []

signal bot_acted
signal bot_startAction

func bot_call():
	bot_acted.emit()



func _on_game_action_bot_start_action() -> void:
	bot_startAction.emit()


func _ready() -> void:
	bot_startAction.connect(bot_call)

	
