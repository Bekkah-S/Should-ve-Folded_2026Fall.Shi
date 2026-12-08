extends Control

@onready var game_action: Node = $"../GameManager/GameAction"
@onready var game_status: Node = $"../GameManager/GameAction/GameStatus"
@onready var bot_1: Node = $"../GameManager/GameAction/Bot1"
@onready var player_status: Node = $"../GameManager/GameAction/PlayerStatus"
@onready var slider: VSlider = $Panel/VSlider
@onready var hands_evaluation: Node = $"../GameManager/GameAction/HandsEvaluation"

#buttons:
@onready var test: Button = $test
@onready var check_button: Button = $check
@onready var raise_button: Button = $Raise
@onready var fold_button: Button = $Fold
@onready var poker_table: Node2D = $"../PokerTable"
@onready var continue_playing: Button = $GameOver/continue
@onready var call_button: Button = $Call
@onready var panel: Panel = $Panel
@onready var bot_action_button: Label = $"../PokerTable/botActionDisplay"
@onready var game_over: Panel = $GameOver
@onready var exit_button: Button = $GameOver/Exit
@onready var player_action_button: Label = $"../PokerTable/playerActionDisplay"

#audios:
@onready var check_sound: AudioStreamPlayer2D = $"../Audios/Check"
@onready var calling_sound: AudioStreamPlayer2D = $"../Audios/calling"
@onready var raising_sound: AudioStreamPlayer2D = $"../Audios/raising"
@onready var folding_sound: AudioStreamPlayer2D = $"../Audios/folding"
@onready var winner_sound: AudioStreamPlayer2D = $"../Audios/winner"
@onready var loser_sound: AudioStreamPlayer2D = $"../Audios/loser"




signal player_action_display(action, amount)
signal new_round
signal pressed_deal
signal player_folded
signal player_bet(amount)
signal player_action_taken(action,amount_player)
signal bot_action_display(action, amount_)
signal everyone_acted
signal bot_acted
signal player_acted
signal showdown_display(winner)
signal showdown_hands(hand1: String, hand2: String)

var raised_amount = 0
var raised_amount_player = 0
var raised_amount_bot1 = 0




#turn manager
var acted_count: int = 0
var players_count = 2

func players_acted():
	if acted_count == players_count:
		print("raised amount player: ", raised_amount_player)
		print("raised amount bot: ", raised_amount_bot1)
		acted_count = 0
		raised_amount = 0
		raised_amount_player = 0
		raised_amount_bot1 = 0
		bot_1.bot_in = 0
		bot_1.player_in = 0
		bot_1.raises = 0
		bot_1.acted = false
		everyone_acted.emit()
		await get_tree().create_timer(2.0).timeout
		bot_action_button.visible = false
		await get_tree().create_timer(1.0).timeout
		player_action_button.visible = false


#player:
func _on_test_pressed():
	pressed_deal.emit()
	test.visible = false	

func _on_panel_slider_change(value: Variant) -> void:
	if value > 0:
		player_action_taken.emit("raise", value)
		raised_amount_player += value

func _on_call_pressed() -> void:
	player_action_taken.emit("call", raised_amount)

func _on_check_pressed():
	player_action_taken.emit("check", 0)

func _on_fold_pressed() -> void:
	play_fold()
	print("fold pressed")
	player_folded.emit()
	player_acted.emit()
	everyone_acted.emit()
	acted_count = 0
	player_action_display.emit("Fold ", "")
	player_action_button.visible = true
	await get_tree().create_timer(2.0).timeout
	player_action_button.visible = false
	


func _on_player_action_taken(action: Variant, amount_player: Variant) -> void:
	if action == "raise":
		player_action_display.emit("Raise ", amount_player)
		player_action_button.visible = true
		play_raise()
		print("pot " + str(game_status.pot))
		print("player raised: " + str(amount_player))
		acted_count = 1
		player_bet.emit(amount_player)
	if action == "call":
		player_action_display.emit("Call ", raised_amount_bot1 - raised_amount_player)
		player_action_button.visible = true
		play_call()
		print("pot " + str(game_status.pot))
		print("player called: " + str(raised_amount_bot1 - raised_amount_player))
		acted_count += 1
		player_bet.emit(raised_amount_bot1 - raised_amount_player)
		raised_amount_player = raised_amount_bot1
	if action == "check":
		player_action_display.emit("Check ", "")
		player_action_button.visible = true
		play_check()
		print("player checked")
		acted_count += 1

	player_acted.emit()
	players_acted()
	


#bot1:
func _on_bot_1_bot_action_taken(action: Variant, amount_bot1: Variant) -> void:
	if action == "raise":
		play_raise()
		bot_action_display.emit("Raise ", amount_bot1)
		bot_action_button.visible = true
		acted_count = 1
		raised_amount_bot1 += amount_bot1
		call_button.disabled = false
		call_button.visible = true
		check_button.disabled = true
		check_button.visible = false
	if action == "call":
		bot_action_display.emit("Call ", amount_bot1)
		bot_action_button.visible = true
		acted_count += 1
		raised_amount_bot1 += amount_bot1
		play_call()
	if action == "check":
		play_check()
		bot_action_display.emit("Check ", "")
		bot_action_button.visible = true
		acted_count += 1
	if action == "fold":
		bot_action_display.emit("Fold ", "")
		play_fold()
		bot_1.bot_has_folded = true
		await get_tree().create_timer(2.0).timeout
		player_action_button.visible = false
		acted_count += 1
	bot_acted.emit()
	players_acted()	
		

func _on_game_action_end_round() -> void:
	if not bot_1.bot_has_folded and not player_status.player_has_folded:
		showdown_display.emit(game_action.winner)
		if game_action.winner == "Bix":
			await get_tree().create_timer(1.0).timeout
			winner_sound.play(0.4)
		if game_action.winner == "bot1":
			await get_tree().create_timer(1.0).timeout
			loser_sound.play(0.3)
		hands_display()
	print("end round received")
	if continue_playing.visible:
		return
	bot_action_button.visible = false
	player_action_button.visible = false
	await get_tree().create_timer(0.7).timeout
	game_over.visible = true
	continue_playing.visible = true
	exit_button.visible = true
	await continue_playing.pressed
	continue_playing.visible = false
	new_round.emit()
	check_button.visible = false
	call_button.visible = false
	fold_button.visible = false
	raise_button.visible = false
	
func hands_display():
	var hand1 = hands_evaluation.evaluate(player_status.player_hand)
	var hand2 = hands_evaluation.evaluate(bot_1.bot_hand)
	hand1 = hands_evaluation.Hands.keys()[hand1]
	hand2 = hands_evaluation.Hands.keys()[hand2]
	showdown_hands.emit(str(hand1), str(hand2))
	




func _on_continue_pressed() -> void:
	pass


func _on_game_action_players_turn(status: String) -> void:
	if status == "start":
		print("raised amount bot: ", raised_amount_bot1)
		print("raised amount player: ", raised_amount_player)
		if raised_amount_bot1 > raised_amount_player:
			call_button.disabled = false
			call_button.visible = true
			check_button.disabled = true
			check_button.visible = false
		else:
			call_button.disabled = true
			call_button.visible = false
			check_button.disabled = false
			check_button.visible = true
		fold_button.disabled = false
		fold_button.visible = true
		raise_button.disabled = false
		raise_button.visible = true
	if status == "end":
		call_button.disabled = true
		call_button.visible = false
		check_button.disabled = true
		check_button.visible = false
		fold_button.disabled = true
		fold_button.visible = false
		raise_button.disabled = true
		raise_button.visible = false

	

func _ready() -> void:
	call_button.disabled = true
	call_button.visible = false


#slider:
func slider_reset():
	slider.min_value = raised_amount_bot1
	slider.max_value = player_status.currentChips
	
#sound
func play_check():
	check_sound.play(0.1)
	
func play_call():
	calling_sound.play(1.1)

func play_raise():
	raising_sound.play()
	
func play_fold():
	folding_sound.play(0.3)
