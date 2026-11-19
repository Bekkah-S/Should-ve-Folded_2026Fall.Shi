extends Node
@onready var game_action: Node = $".."


enum Hands {
	ROYAL_FLUSH,
	STRAIGHT_FLUSH,
	FOUR_OF_A_KIND,
	FULL_HOUSE,
	FLUSH,
	STRAIGHT,
	THREE_OF_A_KIND,
	TWO_PAIRS,
	PAIR,
	HIGH_CARD
}

var playerHand = Hands




func showdownForEva():
	print(game_action.showdownC)
	return game_action.showdownC

#func royalflush(showdownCards):
	#var s = 0
	#var r = 0
	#var suit_check = showdownCards[0]
	#for i in showdownCards:
		#if i[2] == suit_check[2]:
			#s += 1
		#if i[0] >= 10:
			 #
			#
