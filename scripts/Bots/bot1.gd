extends Node

# ---------------------------------------------------------------
# Bot state
# ---------------------------------------------------------------
var bot_chips = 1000
var bot_hand = []            # [hole1, hole2, flop1, flop2, flop3, turn, river]
var bot_has_folded = false

# ---------------------------------------------------------------
# Signals
# ---------------------------------------------------------------
signal bot_acted                          # emitted after EVERY bot action (also when it responds to a raise)
signal bot_startAction
signal bot_folded
signal bot_action_taken(action, amount)   # "check" / "call" / "raise" / "fold"

# ---------------------------------------------------------------
# Tuning knobs (copy your own tuned values over these)
# ---------------------------------------------------------------
const MIN_DELAY := 2.0
const MAX_DELAY := 4.0
const BLUFF_CHANCE := 0.35
const NOISE := 0.15
const STRONG := 0.65           # raise threshold when nobody has bet
const CALL_MIN := 0.20         # base threshold to call a bet
const RERAISE_MIN := 0.85      # re-raise a bet only with at least this strength...
const RERAISE_CHANCE := 0.60   # ...and only this often
const MAX_RAISES := 3          # total bets/raises (both players) allowed per phase
const MIN_RAISE := 20
const RAISE_STEP := 10         # bets are rounded to the nearest 10

# Strength (0..1) per evaluator rank: 0 = royal flush ... 9 = high card
const RANK_STRENGTH := [1.0, 0.98, 0.95, 0.90, 0.80, 0.75, 0.65, 0.55, 0.40, 0.15]

# Bot1 is a child of GameAction, so these are its siblings
@onready var hands_evaluation: Node = $"../HandsEvaluation"
@onready var game_status: Node = $"../GameStatus"
@onready var player_status: Node = $"../PlayerStatus"
@onready var game_action: Node = $".."

# ---------------------------------------------------------------
# Betting state for the current phase
# ---------------------------------------------------------------
var bot_in := 0        # chips the bot has put in this phase
var player_in := 0     # chips the player has put in this phase
var raises := 0        # bets + raises so far this phase (the opening bet counts)
var acted := false     # has the bot acted yet this phase?
var deciding := false


func _ready() -> void:
	bot_startAction.connect(bot_call)


func _to_call() -> int:
	return maxi(player_in - bot_in, 0)


# ---------------------------------------------------------------
# Hooks
# ---------------------------------------------------------------
func _on_game_action_bot_start_action() -> void:
	# new betting phase: reset the tally
	
	if bot_hand.size() <= 2:        # preflop = new hand
		bot_has_folded = false
	bot_startAction.emit()


# `amount` = chips the player put in with THIS action (a call's cost, or call + raise)
func _on_ui_player_bet(amount) -> void:
	player_in += amount
	if player_in > bot_in:
		raises += 1                 # the player opened or raised
	# If the bot already acted and now faces a bet, it has to respond again
	if acted and _to_call() > 0 and not deciding:
		bot_call()


func _on_ui_new_round() -> void:
	bot_has_folded = false
	raises = 0
	acted = false


func _on_game_action_end_round() -> void:
	pass


# ---------------------------------------------------------------
# Turn
# ---------------------------------------------------------------
func bot_call() -> void:
	if deciding:
		return
	deciding = true

	var wait := randf_range(MIN_DELAY, MAX_DELAY)
	while wait > 0.0 and not player_status.player_has_folded:
		await get_tree().create_timer(0.25).timeout
		wait -= 0.25

	# reset BEFORE deciding, because _decide() can trigger the next phase
	acted = true
	deciding = false

	if not player_status.player_has_folded:
		_decide()
	   
	bot_acted.emit()


func _decide() -> void:
	print("bot in ", bot_in)
	print("player in ", player_in)
	print("to call ", _to_call())
	var to_call := _to_call()
	var s := _hand_strength() + randf_range(-NOISE, NOISE)
	var bluff := s < 0.5 and randf() < BLUFF_CHANCE
	var can_raise := raises < MAX_RAISES and bot_chips > to_call

	if to_call > 0:
		# Facing a bet: the bigger it is compared to the pot, the better the hand must be
		var needed := CALL_MIN + float(to_call) / float(game_status.pot + to_call) * 0.5
		var reraise := bluff or (s >= RERAISE_MIN and randf() < RERAISE_CHANCE)
		if can_raise and reraise:
			_bet(to_call + _raise_size(s, bluff), "raise")
		elif s >= needed:
			_bet(to_call, "call")
		else:
			_fold()
	else:
		# Nobody has bet
		if can_raise and (bluff or s >= STRONG):
			_bet(_raise_size(s, bluff), "raise")
		else:
			_check()


# ---------------------------------------------------------------
# Actions
# ---------------------------------------------------------------
func _bet(amount: int, action: String) -> void:
	amount = mini(amount, bot_chips)      # can't bet more than it has
	if amount <= 0:
		_check()
		return
	bot_chips -= amount
	bot_in += amount
	game_status.pot += amount
	if bot_in > player_in:
		raises += 1
	print("bot " + action + " " + str(amount))
	bot_action_taken.emit(action, amount)


func _check() -> void:
	print("bot check")
	bot_action_taken.emit("check", 0)


func _fold() -> void:
	print("bot fold")
	bot_has_folded = true
	bot_action_taken.emit("fold", 0)
	bot_folded.emit()


# Size of the raise on top of any call: stronger hands bet bigger, bluffs are mid-to-big
func _raise_size(s: float, bluff: bool) -> int:
	var base := maxi(game_status.pot + _to_call(), 60)
	var frac: float
	if bluff:
		frac = randf_range(0.4, 0.8)
	else:
		frac = lerpf(0.3, 1.0, s) + randf_range(-0.15, 0.15)
	var size := roundi(base * frac / RAISE_STEP) * RAISE_STEP
	return maxi(size, MIN_RAISE)


# ---------------------------------------------------------------
# Hand strength (0.0 - 1.0)
# ---------------------------------------------------------------
func _hand_strength() -> float:
	if bot_hand.size() < 5:
		return _preflop_strength()
	return _postflop_strength()


func _preflop_strength() -> float:
	var a := int(bot_hand[0].rank)
	var b := int(bot_hand[1].rank)
	var high := maxi(a, b)
	var low := mini(a, b)
	var s: float
	if a == b:
		s = 0.55 + (high - 2) / 12.0 * 0.45
	else:
		s = 0.15 + (high - 2) / 12.0 * 0.30 + (low - 2) / 12.0 * 0.20
		if bot_hand[0].suit == bot_hand[1].suit:
			s += 0.06
		if high - low == 1:
			s += 0.05
	return clampf(s, 0.0, 1.0)


func _postflop_strength() -> float:
	var full_rank: int = hands_evaluation.evaluate(bot_hand)
	var board_rank: int = hands_evaluation.evaluate(bot_hand.slice(2))
	var s: float = RANK_STRENGTH[full_rank]

	# If the board alone makes this hand, the hole cards add nothing: discount it
	if full_rank == board_rank:
		var kicker := maxi(int(bot_hand[0].rank), int(bot_hand[1].rank)) / 14.0
		s = s * 0.5 + kicker * 0.25

	return clampf(s, 0.0, 1.0)
