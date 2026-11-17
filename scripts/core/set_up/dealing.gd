extends Deck

@export var cardDraw = []
@export var aCard = []
@export var cCard = []

func community_card():
	
	for item in range(0,3):
		deck.shuffle()
		cCard.append(deck.pop_back())
	return cCard

func dealing():
	
	deck.shuffle()
	for item in range(0,2):
		
		cardDraw.append(deck.pop_back())
	return cardDraw

func dealCard():
	
	deck.shuffle()
	aCard = deck.pop_back()
	return aCard
	
		
	
# Called when the node enters the scene tree for the first time.

	
	

	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
