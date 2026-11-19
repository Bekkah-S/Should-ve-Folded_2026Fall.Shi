extends Node

#Game Logic
@onready var player_status: Node = $PlayerStatus
@onready var Dealing = %Dealing
@onready var game_status: Node = $GameStatus
@onready var hands_evaluation: Node = $HandsEvaluation
@onready var showdownC = player_status.showdownCards
var players = 1

#Control
#@onready var betting: Button = $Buttons/Betting

#graphic
@onready var poker_table: Node2D = $"../../PokerTable"




func _ready():
	#first dealing
	Dealing.dealing()
	showdownC.append_array(Dealing.cardDraw)
	
	##pre-flop betting
	#startBetting(betting.amount)
	#print(game_status.plot)
	
	#flop
	game_status.game_status_update()
	Dealing.community_card()
	showdownC.append_array(Dealing.cCard)
	
	#second betting round
	#startBetting(betting.amount)
	#print(game_status.plot)
	
	#the turn
	Dealing.dealCard("TC")
	showdownC.append(Dealing.aCard)
	
	#third round of betting
	startBetting(200)
	print(game_status.plot)
	
	#river cards
	Dealing.dealCard("RC")
	showdownC.append(Dealing.aCard)
	
	#final round of betting
	startBetting(500)
	
	#SHOWDOWN
	print("current chips " + str(player_status.currentChips))
	print(game_status.plot)
	
	print("Eva:")
	hands_evaluation.showdownForEva()










#initiate the game
func initStatus():
	print(game_status.Phase.keys()[GameState.status])
	
func playerCards1():
	return Dealing.dealing()


#first bet
func startBetting(amount):
	player_status.bet(amount)
	game_status.plotIncrease(amount)
	
	

#flop
func flop():
	var flopC = Dealing.community_card()
	return flopC

#second betting

#the turn

#third betting

#the river

#final beting

#showdown
	
