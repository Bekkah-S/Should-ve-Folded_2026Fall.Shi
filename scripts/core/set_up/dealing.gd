extends Deck

@onready var player_status: Node = $"../../GameManager/GameAction/PlayerStatus"

@export var cardDraw = []
@export var aCard = []
@export var cCard = []
@onready var poker_table: Node2D = $"../../PokerTable"


func community_card():
	var slot =["CC1", "CC2", "CC3"]
	for item in range(0,3):
		deck.shuffle()
		cCard.append(deck.pop_back())
		poker_table.show_card(slot[item], cCard[-1])
	return cCard

#player cards
func deal_player(playerHand):
	deck.shuffle()
	for item in range(0,2):
		playerHand.append(deck.pop_back())
		
	poker_table.show_card("PlayerCard1", playerHand[0])
	poker_table.show_card("PlayerCard2", playerHand[1])
	return playerHand


func dealCard(slot: String):
	deck.shuffle()
	aCard = deck.pop_back()
	poker_table.show_card(slot, aCard)
	return aCard
	
#bot cards	

func deal_bot(botHand):
	deck.shuffle()
	for item in range(0,2):
		botHand.append(deck.pop_back())
	

#card reveal
func showACard(card, slot):
	poker_table.show_card(slot, card)
	
