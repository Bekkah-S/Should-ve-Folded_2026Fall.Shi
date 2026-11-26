extends Label
@onready var game_status: Node = $"../../GameManager/GameAction/GameStatus"
@onready var player_status: Node = $"../../GameManager/GameAction/PlayerStatus"


func _ready() -> void:
	player_status.player_chips.connect(_on_player_chips)
	_on_player_chips(player_status.currentChips)
	


func _on_player_chips(playerChips) -> void:
	print(playerChips)
	text = str(playerChips)
