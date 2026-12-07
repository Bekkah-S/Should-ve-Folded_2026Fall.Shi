extends TextureRect

const card_file = "res://assets/cards/light/"

const SUIT_NAME = ["H", "P", "C", "D"]
const RANK_NAME = {11:"J", 12:"Q", 13: "K", 14:"A"}

func set_card(suit: String, rank: int):
	var rank_name = RANK_NAME.get(rank, str(rank))
	texture = load(card_file + rank_name + "-" + suit + ".png")

func display_card(card: Card):
	set_card(SUIT_NAME[card.suit], card.rank)
	
	
