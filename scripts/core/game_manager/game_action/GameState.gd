


extends Node

enum Phase {
	Preflop,
	Flop,
	Turn,
	SHOWDOWN
}

@export var status : Phase = Phase.Preflop

@export var plot := 0


func game_status_update():
	if status != Phase.SHOWDOWN:
		status = (status + 1) as Phase
		return status
		
func plotIncrease(amount):
	plot += amount
	return plot


		
		
		
