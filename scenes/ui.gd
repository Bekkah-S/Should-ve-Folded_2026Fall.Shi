extends Control
@onready var game_action: Node = $"../GameManager/GameAction"
@onready var game_status: Node = $"../GameManager/GameAction/GameStatus"
@onready var test: Button = $test


signal pressed_deal

signal player_acted
signal player_bet(amount)
signal bot_acted

signal everyone_acted

var amount = 30

#turn manager
var acted_count: int = 0
var players_count = 2

func players_acted():
	acted_count += 1
	if acted_count == players_count:
		acted_count = 0
		everyone_acted.emit()
		

func _ready() -> void:
	player_acted.connect(players_acted)
	bot_acted.connect(players_acted)








func _on_test_pressed():
	pressed_deal.emit()
	test.visible = false	


func _on_raise_pressed():
	player_acted.emit()
	player_bet.emit(amount)


func _on_check_pressed():
	player_acted.emit()


func _on_bot_1_bot_acted() -> void:
	bot_acted.emit()
