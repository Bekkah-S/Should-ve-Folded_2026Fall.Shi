
extends Node

signal pot_changed(new_pot)


enum Phase {
	PREFLOP,
	FLOP,
	TURN,
	RIVER,
	SHOWDOWN,
	End
}

@export var status : Phase = Phase.PREFLOP:
	set(value):
		status = value

@export var pot := 0:
	set(value):
		pot = value
		pot_changed.emit(value)
		







func game_status_update(phase):
	status = phase as Phase
	return status

func _on_game_action_status_update(sts) -> void:
	status = sts
	
#player bets
func _on_ui_player_bet(amount) -> void:
	pot += amount


func _on_game_action_end_round() -> void:
	pot = 0
