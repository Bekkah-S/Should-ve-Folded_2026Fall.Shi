class_name Card

extends RefCounted



enum Suit {
	HEART,
	SPADE,
	CLUB,
	DIAMOND
}





var suit: Suit
var rank : int


func _init(p_suit: Suit, p_rank: int):
	self.suit = p_suit
	self.rank = p_rank
	
func _to_string() -> String:
	return str(rank) + " " + Suit.keys()[suit]


	
	
