extends Node
@onready var game_action: Node = $".."
@onready var player_status: Node = $"../PlayerStatus"



enum Hands {
	ROYAL_FLUSH,#0
	STRAIGHT_FLUSH,#1
	FOUR_OF_A_KIND,#2
	FULL_HOUSE,#3
	FLUSH,#4
	STRAIGHT,#5
	THREE_OF_A_KIND,#6
	TWO_PAIRS,#7
	PAIR,#8
	HIGH_CARD#9
}

var playerHand = Hands
var player1hand = []
var player2hand = []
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
	
	if rankDic[list_of_players[1]] != rankDic[list_of_players[0]]:
		return rankDic.find_key(rankDic.values().min())

		
	elif rankDic[list_of_players[1]] == rankDic[list_of_players[0]]:
		if str(rankDic[list_of_players[1]]) in "23678" and str(rankDic[list_of_players[0]]) in "23678":
			return tieBreakerPairs(list_of_players, list_of_hands)
		elif str(rankDic[list_of_players[1]]) in "01459" and str(rankDic[list_of_players[0]]) in "01459":
			return tieBreakerHighcard(list_of_players, list_of_hands)


#tie breaker for flush or straight/ repeating cards:
func tieBreakerPairs(list_of_players, list_of_hands):
	var rankList1 = []
	for card in list_of_hands[0]:
		rankList1.append(int(card.rank))
	rankList1.sort()
	var rankList2 = []
	for card in list_of_hands[1]:
		rankList2.append(int(card.rank))
	rankList2.sort()
	
	#find repetition:
	var rep1 = 100
	var repDict1 = {}
	for i in rankList1:
		repDict1[i] = repDict1.get(i, 0) + 1
		rep1 = i
	for k in repDict1.keys():
		if repDict1[k] == 1:
			repDict1.erase(k)
	var bigRepValue1 = repDict1.find_key(repDict1.values().max())
	var smallRepValue1 = 0
	if repDict1.size() > 1:
		smallRepValue1 = repDict1.find_key(repDict1.values().min())
	
	#print(repDict1)
	#print(bigRepValue1)
	
	var repDict2 = {}
	var rep2 = 100
	for i in rankList2:
		repDict2[i] = repDict2.get(i, 0) + 1
		rep2 = i
	for k in repDict2.keys():
		if repDict2[k] == 1:
			repDict2.erase(k)
	var bigRepValue2 = repDict2.find_key(repDict2.values().max())
	var smallRepValue2 = 0
	if repDict2.size() > 1:
		smallRepValue2 = repDict2.find_key(repDict2.values().min())
	#print(repDict2)
	#print(bigRepValue2)
	
	
	var winner : String
	if bigRepValue1 > bigRepValue2:
		winner = list_of_players[0]
	elif bigRepValue1 < bigRepValue2:
		winner = list_of_players[1]
	elif bigRepValue1 == bigRepValue2:
		if smallRepValue1 > smallRepValue2:
			winner = list_of_players[0]
		elif smallRepValue1 < smallRepValue2:
			winner = list_of_players[1]
		else:
			var hand1 : Array = rankList1.duplicate()
			hand1.erase(bigRepValue1)
			hand1.erase(smallRepValue1)
			hand1.sort()
			hand1.reverse()
			var hand2 : Array = rankList2.duplicate()
			hand2.erase(bigRepValue2)
			hand2.erase(smallRepValue2)
			hand2.sort()
			hand2.reverse()
			
			for n in range(3):
				if hand1[n] > hand2[n]:
					winner = list_of_players[0]
					return winner
				elif hand1[n] < hand2[n]:
					winner = list_of_players[1]
					return winner
				else:
					winner = "It's a tie!"
			
	
	return winner
	
func tieBreakerHighcard(list_of_players, list_of_hands):
	var rankList1 = []
	for card in list_of_hands[0]:
		rankList1.append(int(card.rank))
	rankList1.sort()
	rankList1.reverse()
	var rankList2 = []
	for card in list_of_hands[1]:
		rankList2.append(int(card.rank))
	rankList2.sort()
	rankList2.reverse()
	var winner = null
	for n in range(5):
		if rankList1[n] > rankList2[n]:
			winner = list_of_players[0]
			return winner
		elif rankList1[n] < rankList2[n]:
			winner = list_of_players[1]
			return winner
		else:
			winner = "It's a tie!"
	return winner
			
	
	
	
	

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
	var rankNum = -100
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
			num = i
	return false
	
	
