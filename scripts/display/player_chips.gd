extends Label

@onready var player_status: Node = $"../../GameManager/GameAction/PlayerStatus"
@onready var game_status: Node = $"../../GameManager/GameAction/GameStatus"


func _ready() -> void:
	player_status.player_chips.connect(_on_player_chips)
	_on_player_chips(player_status.currentChips)
	


func _on_player_chips(playerChips) -> void:
	text = "Total chips: " + str(playerChips)
