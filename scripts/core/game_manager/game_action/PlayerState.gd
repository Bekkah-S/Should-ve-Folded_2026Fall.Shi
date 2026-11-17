extends Node


var currentChips := 1000

var showdownCards = []
@export var amount = 50

func bet(amount):
	currentChips -= amount
	return currentChips
