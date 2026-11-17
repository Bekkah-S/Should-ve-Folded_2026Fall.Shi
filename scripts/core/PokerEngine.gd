extends Node

@onready var player_status: Node = $PlayerStatus
@onready var Dealing = %Dealing
@onready var game_status: Node = $GameStatus
@onready var hands_evaluation: Node = $HandsEvaluation

@onready var showdownC = player_status.showdownCards
var players = 1


func _ready():
	for t in range(players):
		print(Dealing.dealing())
	showdownC.append_array(Dealing.cardDraw)
	
		
		
	
	startBetting(100)
	print(game_status.plot)
	print(Dealing.community_card())
	showdownC.append_array(Dealing.cCard)
	
	startBetting(200)
	print(game_status.plot)
	print(Dealing.dealCard())
	showdownC.append(Dealing.aCard)
	
	startBetting(200)
	print(game_status.plot)
	Dealing.dealCard()
	print(Dealing.aCard)
	showdownC.append(Dealing.aCard)
	
	startBetting(500)
	
	print("current chips " + str(player_status.currentChips))
	print(game_status.plot)
	
	print("Eva:")
	print(str(hands_evaluation.showdownForEva()))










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
	
