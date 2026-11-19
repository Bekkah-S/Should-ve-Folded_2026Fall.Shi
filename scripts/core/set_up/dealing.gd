extends Deck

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
func dealing():
	deck.shuffle()
	for item in range(0,2):
		cardDraw.append(deck.pop_back())
		
	poker_table.show_card("PlayerCard1", cardDraw[0])
	poker_table.show_card("PlayerCard2", cardDraw[1])
	return cardDraw


func dealCard(slot: String):
	deck.shuffle()
	aCard = deck.pop_back()
	poker_table.show_card(slot, aCard)
	return aCard
	
		
	
# Called when the node enters the scene tree for the first time.

	
	

	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
