extends Node
@onready var game_action: Node = $".."
@onready var player_status: Node = $"../PlayerStatus"



enum Hands {
	ROYAL_FLUSH,
	STRAIGHT_FLUSH,
	FOUR_OF_A_KIND,
	FULL_HOUSE,
	FLUSH,
	STRAIGHT,
	THREE_OF_A_KIND,
	TWO_PAIRS,
	PAIR,
	HIGH_CARD
}

var playerHand = Hands

#evaluating:
func evaluate(hand):
	if royalFlush(hand):
		return royalFlush(hand)
	elif straightFlush(hand):
		return straightFlush(hand)
	elif fourOfAKind(hand):
		return fourOfAKind(hand)
	elif fullHouse(hand):
		return fullHouse(hand)
	elif flush(hand):
		return flush(hand)
	elif straight(hand):
		return straight(hand)
	elif threeOfAKind(hand):
		return threeOfAKind(hand)
	elif twoPairs(hand):
		return twoPairs(hand)
	elif pair(hand):
		return pair(hand)
	else:
		return 9

#evaluate players
#func eva_player(playerHand):
	#evaluate(playerHand)
	
	
#player hand evaluation
var player_hand_rank := 0

func rankHand(playerHand):
	return evaluate(playerHand)
	
	
func bestHand(list_of_players, list_of_hands):
	var rankDic = {}
	var hand_rank = []
	for hand in list_of_hands:
		hand_rank.append(evaluate(hand))
	for i in range(len(list_of_players)):
		rankDic[list_of_players[i]] = hand_rank[i]
	return rankDic
	
func bestHand_compared(rankDic):
	var highestHand = ""
	if rankDic[0] > rankDic[1]:
		highestHand = rankDic.keys()[0]
	elif rankDic[0] == rankDic[1]:
		tieBreaker(list_of_players, list_of_hands)
	return highestHand
		
func final_evaluation(list_of_players, list_of_hands):
	return bestHand_compared(bestHand(list_of_players,list_of_hands))

func tieBreaker(list_of_players, list_of_hands):
	
	
	
	
	

func showdownForEva():
	print(game_action.showdownC)
	return game_action.showdownC



#hands: 

func flush(hand):
	var suits = []
	for item in hand:
		suits.append(item.suit)
	suits.sort()
	suits = "".join(suits)
	if "00000" in suits or "11111" in suits or "22222" in suits or "33333" in suits:
		return playerHand["FLUSH"]
	else:
		return false
	
func straight(hand):
	var rankList = []
	for card in hand:
		rankList.append(int(card.rank))
	if 14 in rankList:
		rankList.append(1)
	rankList.sort()
	var s = 0
	var rankNum = 0
	for item in rankList:
		if item == int(rankNum) + 1:
			s += 1
			if s >= 4:
				return playerHand["STRAIGHT"]
		elif item == int(rankNum):
			rankNum = item
		else: 
			s = 0
		rankNum = item
	return false 

func pair(hand):
	var rankList = []
	for card in hand:
		rankList.append(int(card.rank))
	rankList.sort()
	var num = 0
	for i in rankList:
		if i == num:
			return playerHand["PAIR"]
		else:
			num = i
	return false
	
func twoPairs(hand):
	var rankList = []
	for card in hand:
		rankList.append(int(card.rank))
	rankList.sort()
	var num = 0
	var p = 0 
	for i in rankList:
		if i == num:
			p += 1
			if p == 2:
				return playerHand["TWO_PAIRS"]
		else:
			num = i
	return false
	
func threeOfAKind(hand):
	var rankList = []
	for card in hand:
		rankList.append(int(card.rank))
	rankList.sort()
	var num = 0
	var p = 0 
	for i in rankList:
		if i == num:
			p += 1
			if p == 2:
				return playerHand["THREE_OF_A_KIND"]
		else:
			p = 0
		num = i
	
	return false
	
func fourOfAKind(hand):
	var rankList = []
	for card in hand:
		rankList.append(int(card.rank))
	rankList.sort()
	var num = 0
	var p = 0 
	for i in rankList:
		if i == num:
			p += 1
			if p == 3:
				return playerHand["FOUR_OF_A_KIND"]
		else:
			p = 0
		num = i
	return false

func straightFlush(hand):
	if flush(hand) and straight(hand):
		return playerHand["STRAIGHT_FLUSH"]
		
func royalFlush(hand):
	var rankList = []
	for card in hand:
		rankList.append(int(card.rank))
	rankList.sort()
	if rankList[0] == 10 and straightFlush(hand):
		return playerHand["ROYAL_FLUSH"]

func fullHouse(hand):
	if threeOfAKind(hand):
		var rankList = []
		for card in hand:
			rankList.append(int(card.rank))
		rankList.sort()
		var num = 0
		var p = 0 
		for i in rankList:
			if i == num:
				p += 1
				if p == 3:
					return playerHand["FULL_HOUSE"]
			else:
				num = i
	return false
	
	
