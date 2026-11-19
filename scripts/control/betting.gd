extends Button
@onready var player_status: Node = $GameManager/GameAction/PlayerStatus


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed():
	player_status.amount = 40
	return player_status.amount
	
