extends Node

#Game Logic
@onready var player_status: Node = $PlayerStatus
@onready var Dealing = %Dealing
@onready var game_status: Node = $GameStatus
@onready var hands_evaluation: Node = $HandsEvaluation
@onready var bot_1: Node = $Bot1
@onready var deck: Deck = $"../../Setup/Deck"




#Control
@onready var ui: Control = $"../../UI"
var round_checker = 0

#graphic
@onready var poker_table: Node2D = $"../../PokerTable"

signal deal_card_animation(slot)
signal status_update(sts)
signal bot_startAction
signal end_round
signal players_turn(status)
#winner
var winner = null

#connections
func _on_ui_pressed_deal() -> void:
	ARound()



func _on_ui_everyone_acted() -> void:
	pass
	
func _on_ui_player_folded() -> void:
	player_status.player_has_folded = true

	
func _on_ui_new_round() -> void:
	game_restart()
	

	
func _ready() -> void:
	await get_tree().process_frame
	
#run game


func preflop():
	status_update_engine(0)
	print("phase:" + str(game_status.status))
	Dealing.deal_bot(bot_1.bot_hand)
	poker_table.show_card_back($"../../PokerTable/BotCard1")
	poker_table.show_card_back($"../../PokerTable/BotCard2")
	poker_table.deal_to($"../../PokerTable/BotCard1")
	poker_table.deal_to($"../../PokerTable/BotCard2")
	Dealing.deal_player(player_status.player_hand)
	poker_table.deal_to($"../../PokerTable/PlayerCard1",)
	await poker_table.deal_to($"../../PokerTable/PlayerCard2", 0.4)
	


	
func flop():
	status_update_engine(1)
	print("phase:" + str(game_status.status))
	poker_table.deal_to($"../../PokerTable/CC1")
	poker_table.deal_to($"../../PokerTable/CC2", 0.5)
	poker_table.deal_to($"../../PokerTable/CC3", 1.0)
	Dealing.community_card()
	bot_1.bot_hand.append_array(Dealing.cCard)
	player_status.player_hand.append_array(Dealing.cCard)
	await get_tree().create_timer(3.0).timeout

func turn():
	status_update_engine(2)
	print("phase:" + str(game_status.status))
	await poker_table.deal_to($"../../PokerTable/TC")
	Dealing.dealCard("TC")
	poker_table.tc.visible = true
	bot_1.bot_hand.append(Dealing.aCard)
	player_status.player_hand.append(Dealing.aCard)
	await get_tree().create_timer(3.0).timeout
	
func river():
	status_update_engine(3)
	print("phase:" + str(game_status.status))
	await poker_table.deal_to($"../../PokerTable/RC")
	Dealing.dealCard("RC")
	poker_table.rc.visible = true
	bot_1.bot_hand.append(Dealing.aCard)
	player_status.player_hand.append(Dealing.aCard)
	await get_tree().create_timer(3.0).timeout
	
	
func showdown():
	status_update_engine(4)
	print("phase:" + str(game_status.status))
	Dealing.showACard(bot_1.bot_hand[0], "BotCard1")
	Dealing.showACard(bot_1.bot_hand[1], "BotCard2")
	poker_table.bot_card_1.visible = true
	poker_table.bot_card_2.visible = true
	print("player 1 has: ")
	print(player_status.player_hand)
	print(str(hands_evaluation.evaluate(player_status.player_hand)))
	print("player 2 has: ")
	print(bot_1.bot_hand)
	print(str(hands_evaluation.evaluate(bot_1.bot_hand)))
	print("winner: " + str(hands_evaluation.bestHand(["Bix", "bot1"], [player_status.player_hand, bot_1.bot_hand])))
	winner = hands_evaluation.bestHand(["Bix", "bot1"], [player_status.player_hand, bot_1.bot_hand])
	
	
func blind(rounds):
	print("blind: " + str(rounds))
	if rounds % 2 == 0:
		bot_1.bot_chips -= 20
		bot_1.bot_in = 20
		bot_1.player_in = 10
		bot_1.raises = 1
		player_status.currentChips -= 10
		ui.raised_amount_player = 10
		ui.raised_amount_bot1 = 20
		ui.raised_amount = 30
		game_status.pot += 30
		
	elif rounds % 2 != 0:
		bot_1.bot_chips -= 10
		bot_1.bot_in = 10
		bot_1.player_in = 20
		bot_1.raises = 1
		player_status.currentChips -= 20
		ui.raised_amount_player = 20
		ui.raised_amount_bot1 = 10
		ui.raised_amount = 30
		game_status.pot += 30
	
func turn_manager():
	if round_checker % 2 == 0:
		players_turn.emit("start")
		await ui.player_acted
		if player_status.player_has_folded: 
			return
		bot_startAction.emit()
		await ui.bot_acted
		if bot_1.bot_has_folded: 
			return
	if round_checker % 2 != 0:
		bot_startAction.emit()
		await ui.bot_acted
		if bot_1.bot_has_folded: 
			return
		players_turn.emit("start")
		await ui.player_acted
		if player_status.player_has_folded: 
			return

func turn_manager2():
	if round_checker % 2 != 0:
		players_turn.emit("start")
		await ui.player_acted
		if player_status.player_has_folded: 
			return
		bot_startAction.emit()
		await ui.bot_acted
		if bot_1.bot_has_folded: 
			return
	if round_checker % 2 == 0:
		bot_startAction.emit()
		await ui.bot_acted
		if bot_1.bot_has_folded: 
			return
		players_turn.emit("start")
		await ui.player_acted
		if player_status.player_has_folded: 
			return
		

func ARound():
	print("Around start")
	await poker_table.shuffle_full()
	poker_table.move_big_blind_label(round_checker)
	poker_table.move_small_blind_label(round_checker)
	await get_tree().create_timer(0.7).timeout
	blind(round_checker)
	
	await preflop()
	await turn_manager()
	if _hand_over(): 
		return
	await ui.everyone_acted
	if _hand_over(): 
		return
	players_turn.emit("end")
	print("end")
	print("everyone acted")
	await get_tree().create_timer(1.5).timeout
	
	await flop()
	await turn_manager2()
	if _hand_over(): 
		return
	await ui.everyone_acted
	if _hand_over(): 
		return
	players_turn.emit("end")
	await get_tree().create_timer(1.5).timeout
	
	await turn()
	await turn_manager2()
	if _hand_over(): 
		return
	await ui.everyone_acted
	if _hand_over(): 
		return
	players_turn.emit("end")
	await get_tree().create_timer(1.5).timeout
	
	await river()
	await turn_manager2()
	if _hand_over(): 
		return
	await ui.everyone_acted
	if _hand_over(): 
		return
	players_turn.emit("end")
	
	showdown()
	if player_status.player_has_folded:
		end_round.emit()
		bot_1.bot_chips += game_status.pot
		return
	_pay_winner()
	end_round.emit()

#

#game mechanics
func game_restart():
	print("\nNEW ROUND:")
	round_checker += 1
	poker_table.hide_cards()
	player_status.player_has_folded = false
	player_status.player_hand.clear()
	bot_1.bot_hand.clear()
	Dealing.cCard.clear()
	Dealing.cardDraw.clear()
	Dealing.create_deck()
	ARound()




func status_update_engine(sts):
	status_update.emit(sts)
	
func playerCards1():
	return Dealing.dealing()

func startBetting(amount):
	player_status.bet(amount)
	game_status.plotIncrease(amount)



#showdown
#claude code:
func _pay_winner() -> void:
	var pot = game_status.pot
	if winner == "Bix":
		player_status.currentChips += pot
	elif winner == "bot1":
		bot_1.bot_chips += pot
	else:   # "It's a tie!" (or null): split the pot
		var half = pot / 2
		player_status.currentChips += half
		bot_1.bot_chips += pot - half
		

#bot1
#claude code:

func _hand_over() -> bool:
	if player_status.player_has_folded:
		bot_1.bot_chips += game_status.pot
	elif bot_1.bot_has_folded:
		player_status.currentChips += game_status.pot
	else:
		return false
	end_round.emit()
	return true
	
	
	
	


func _on_ui_bot_acted() -> void:
	pass # Replace with function body.


func _on_ui_player_acted() -> void:
	pass # Replace with function body.
