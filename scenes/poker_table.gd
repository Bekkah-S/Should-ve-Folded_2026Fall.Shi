extends Node2D

@onready var player_card_1: TextureRect = $PlayerCard1
@onready var player_card_2: TextureRect = $PlayerCard2
@onready var cc_1: TextureRect = $CC1
@onready var cc_2: TextureRect = $CC2
@onready var cc_3: TextureRect = $CC3
@onready var tc: TextureRect = $TC
@onready var rc: TextureRect = $RC
@onready var bot_card_1: TextureRect = $BotCard1
@onready var bot_card_2: TextureRect = $BotCard2
@onready var pot_lable: Label = $potLable
@onready var player_chips: Label = $PlayerChips
@onready var game_action: Node = $"../GameManager/GameAction"
@onready var big_blind_label: Panel = $BB
@onready var small_blind_label: Panel = $SB

#sound:
@onready var dealing_sound: AudioStreamPlayer2D = $"../Audios/Dealing"
@onready var shuffling_sound: AudioStreamPlayer2D = $"../Audios/Shuffling"

func _ready() -> void:
	build_stack()

func show_card_back(position):
	position.texture = load("res://assets/cards/light/BACK.png")


func show_card(position: String, card: Card):
	get_node(position).display_card(card)

func hide_cards():
	player_card_1.visible = false
	player_card_2.visible = false
	cc_1.visible = false
	cc_2.visible = false
	cc_3.visible = false
	tc.visible = false
	rc.visible = false
	bot_card_1.visible = false
	bot_card_2.visible = false

	
func unhide_cards():
	player_card_1.visible = true
	player_card_2.visible = true
	cc_1.visible = true
	cc_2.visible = true
	cc_3.visible = true
	tc.visible = true
	rc.visible = true
	bot_card_1.visible = true
	bot_card_2.visible = true


#animation, claude assistant:
const DEAL_TIME := 0.8   # seconds of flight (higher = slower)
const SPIN_TURNS := 1    # full turns while flying



#claude code---card animation:

func animate_card(card: Control, target_center: Vector2, end_rot: float) -> void:
	card.rotation_degrees = end_rot - 360.0 * SPIN_TURNS
	var end_pos = target_center - card.size / 2

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(card, "global_position", end_pos, DEAL_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "rotation_degrees", end_rot, DEAL_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished

func deal_to(slot: TextureRect, delay: float = 0.0) -> void:
	
	slot.visible = false
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout

	# Grab the card-back image from your card scene
	var template = preload("res://card_animation.tscn").instantiate()
	var back_texture = template.texture
	template.free()

	# Copy the slot so size, scale and tilt match exactly
	var card: TextureRect = slot.duplicate(0)
	card.texture = back_texture
	add_child(card)
	card.visible = true

	# Spin around the card's own center
	card.pivot_offset = card.size / 2

	# Where the slot's center is (in PokerTable's space)
	var slot_center = slot.get_transform() * (slot.size / 2)
	var end_pos = slot_center - card.size / 2
	var end_rot = slot.rotation_degrees

	# Start at the deck, a few turns behind the final angle
	card.position = $DeckPos.position
	card.rotation_degrees = end_rot - 360.0 * SPIN_TURNS

	var tween = create_tween().set_parallel(true)
	tween.tween_property(card, "position", end_pos, DEAL_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "rotation_degrees", end_rot, DEAL_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	dealing_sound.play()
	await tween.finished
	slot.visible = true
	slot.modulate.a = 1.0
	card.queue_free()
	

#-------------------------------

#claude code---shuffle animation:
var deck_cards: Array = []
const STACK_SIZE := 10

func build_stack() -> void:
	var template = preload("res://card_animation.tscn").instantiate()
	var back_texture = template.texture
	template.free()

	for i in STACK_SIZE:
		var c: TextureRect = $PlayerCard1.duplicate(0)
		c.texture = back_texture
		c.visible = true
		c.modulate.a = 1.0
		c.rotation_degrees = 0
		c.pivot_offset = c.size / 1
		c.position = $DeckPos.position + Vector2(i * 1.3, -i * 1.5)
		add_child(c)
		deck_cards.append(c)

const SHUFFLE_SPREAD := 80.0   # how far apart the two piles move
const SHUFFLE_ROUNDS := 3      # how many riffles

const CUT_SPREAD := 90.0   # distance between the three piles

func riffle_once() -> void:
	var base = $DeckPos.position
	var half = deck_cards.size() / 2

	# Split into two piles
	var split = create_tween().set_parallel(true)
	for i in deck_cards.size():
		var c = deck_cards[i]
		var dir = -1.0 if i < half else 1.0
		var k = i if i < half else i - half
		var pile_pos = base + Vector2(dir * SHUFFLE_SPREAD + k * 1.5, -k * 1.5)
		split.tween_property(c, "position", pile_pos, 0.25) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		split.tween_property(c, "rotation_degrees", dir * 8.0, 0.25)
	await split.finished

	# Merge, alternating one card from each pile
	var new_order: Array = []
	for k in half:
		new_order.append(deck_cards[k])
		new_order.append(deck_cards[half + k])

	var merge = create_tween().set_parallel(true)
	for j in new_order.size():
		var c = new_order[j]
		move_child(c, -1)
		var stack_pos = base + Vector2(j * 1.5, -j * 1.5)
		merge.tween_property(c, "position", stack_pos, 0.2) \
			.set_delay(j * 0.05).set_trans(Tween.TRANS_SINE)
		merge.tween_property(c, "rotation_degrees", 0.0, 0.2) \
			.set_delay(j * 0.05)
	await merge.finished
	deck_cards = new_order


func cut_two_piles() -> void:
	var base = $DeckPos.position
	var half = deck_cards.size() / 2
	var piles = [
		deck_cards.slice(0, half),
		deck_cards.slice(half, deck_cards.size()),
	]

	# 1. Lay the two piles out side by side
	var spread = create_tween().set_parallel(true)
	for p in 2:
		for k in piles[p].size():
			var pos = base + Vector2((p - 1) * CUT_SPREAD + k * 1.5, -k * 1.5)
			spread.tween_property(piles[p][k], "position", pos, 0.3) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await spread.finished
	await get_tree().create_timer(0.2).timeout

	# 2. Swap: right pile goes on the bottom, left pile on top
	var new_order: Array = []
	for p in [1, 0]:
		new_order.append_array(piles[p])
	for c in new_order:
		move_child(c, -1)

	var stack = create_tween().set_parallel(true)
	var j = 0
	for oi in 2:
		for c in piles[1 - oi]:
			var stack_pos = base + Vector2(j * 1.5, -j * 1.5)
			stack.tween_property(c, "position", stack_pos, 0.3) \
				.set_delay(oi * 0.3).set_trans(Tween.TRANS_SINE)
			j += 1
	await stack.finished
	deck_cards = new_order

func shuffle_full() -> void:
	riffle_once()
	await get_tree().create_timer(0.3).timeout
	shuffling_sound.play()
	await get_tree().create_timer(0.8).timeout
	riffle_once()
	await get_tree().create_timer(0.3).timeout
	shuffling_sound.play()
	await cut_two_piles()
	await get_tree().create_timer(0.5).timeout



const BB_PLAYER_POS := Vector2(800, 580)  
const BB_BOT_POS := Vector2(400, 108)     

func move_big_blind_label(rounds) -> void:
	print("round: ", game_action.round_checker)
	big_blind_label.visible = true
	var target := BB_PLAYER_POS if rounds % 2 != 0 else BB_BOT_POS
	create_tween().tween_property(big_blind_label, "position", target, 0.3)

func move_small_blind_label(rounds) -> void:
	small_blind_label.visible = true
	var target := BB_BOT_POS if rounds % 2 != 0 else BB_PLAYER_POS
	create_tween().tween_property(small_blind_label, "position", target, 0.3)
