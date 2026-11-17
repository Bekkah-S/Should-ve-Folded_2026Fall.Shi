
extends Node


class_name Deck

var deck = []


func create_deck():
	deck.clear()
	var suits = Card.Suit.values()
	for suit in suits:
		for rank in range(2,15):
			var card = Card.new(suit, rank)
			deck.append(card)
	return deck

func _ready():
	create_deck()
		

	
