extends Node2D


func show_card(position: String, card: Card):
	get_node(position).display_card(card)
