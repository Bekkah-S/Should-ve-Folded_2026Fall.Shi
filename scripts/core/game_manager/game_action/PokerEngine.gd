extends Node

#Game Logic
@onready var player_status: Node = $PlayerStatus
@onready var Dealing = %Dealing
@onready var game_status: Node = $GameStatus
@onready var hands_evaluation: Node = $HandsEvaluation
@onready var bot_1: Node = $Bot1



#Control
@onready var ui: Control = $"../../UI"


#graphic
@onready var poker_table: Node2D = $"../../PokerTable"


signal status_update(sts)
signal bot_startAction



func _on_ui_pressed_deal() -> void:
	pass	


func _on_ui_everyone_acted() -> void:
	pass
	
	
func preflop():
	status_update_engine(0)
	print("phase:" + str(game_status.status))
	Dealing.deal_bot(bot_1.bot_hand)
	Dealing.deal_player(player_status.player_hand)
	

	
func flop():
	status_update_engine(1)
	print("phase:" + str(game_status.status))
	Dealing.community_card()
	bot_1.bot_hand.append_array(Dealing.cCard)
	player_status.player_hand.append_array(Dealing.cCard)
	

func turn():
	status_update_engine(2)
	print("phase:" + str(game_status.status))
	Dealing.dealCard("TC")
	bot_1.bot_hand.append(Dealing.aCard)
	player_status.player_hand.append(Dealing.aCard)
	
	
func river():
	status_update_engine(3)
	print("phase:" + str(game_status.status))
	Dealing.dealCard("RC")
	bot_1.bot_hand.append(Dealing.aCard)
	player_status.player_hand.append(Dealing.aCard)
	
func showdown():
	status_update_engine(4)
	print("phase:" + str(game_status.status))
	Dealing.showACard(bot_1.bot_hand[0], "BotCard1")
	Dealing.showACard(bot_1.bot_hand[1], "BotCard2")
	print("player 1 has: ")
	print(player_status.player_hand)
	print(str(hands_evaluation.evaluate(player_status.player_hand)))
	print("player 2 has: ")
	print(bot_1.bot_hand)
	print(str(hands_evaluation.evaluate(bot_1.bot_hand)))
	print("winner:" + str(hands_evaluation.final_evaluation(["player1", "bot1"], [player_status.player_hand, bot_1.bot_hand])))

func _ready():
	await ui.pressed_deal
	preflop()
	bot_startAction.emit()
	await ui.everyone_acted
	flop()
	bot_startAction.emit()
	await ui.everyone_acted
	turn()
	bot_startAction.emit()
	await ui.everyone_acted
	river()
	bot_startAction.emit()
	await ui.everyone_acted
	showdown()
	#showdown
	
	
	
	
	#evaluation:
	
	
	
	
	#game_status.game_status_update(game_status.Phase.Preflop)
	#
	#Dealing.dealing()
	#showdownC.append_array(Dealing.cardDraw)
	#
	##pre-flop betting
	#game_status.game_status_update(game_status.Phase.Preflop)
	##startBetting(betting.amount)
	##print(game_status.plot)
	#
	##flop
	#
	#Dealing.community_card()
	#showdownC.append_array(Dealing.cCard)
	#
	##second betting round
	##startBetting(betting.amount)
	##print(game_status.plot)
	#
	##the turn
	#Dealing.dealCard("TC")
	#showdownC.append(Dealing.aCard)
	#
	##third round of betting
	#startBetting(200)
	#print(game_status.plot)
	#
	##river cards
	#Dealing.dealCard("RC")
	#showdownC.append(Dealing.aCard)
	#
	##final round of betting
	#startBetting(500)
	#
	##SHOWDOWN
	#print("current chips " + str(player_status.currentChips))
	#print(game_status.plot)
	#
	#print("Eva:")
	#hands_evaluation.showdownForEva()
	#hands_evaluation.evaluate(showdownC)
#
#




func status_update_engine(sts):
	status_update.emit(sts)
	
func playerCards1():
	return Dealing.dealing()


func startBetting(amount):
	player_status.bet(amount)
	game_status.plotIncrease(amount)
	
#bot

	
	
	
	
