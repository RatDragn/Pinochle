extends Node

signal player_has_bid

enum CARD_STRENGTH {
	nine,
	jack,
	queen,
	king,
	ten,
	ace
}

const meld_run_value := 15
const meld_marriage_value := 2
const meld_nine_trump_value := 1
const meld_hundred_aces_value := 10
const meld_hundred_kings_value := 8
const meld_hundred_queens_value := 6
const meld_hundred_jacks_value := 4
const meld_pinochle_value := 4

var bidding_ui_reference : Node2D
var turn_manager_reference : Node

var starting_bid : int
var current_bid : int = 0
var highest_bidder : int = -1 # ID of player with the highest bid
var dealer_id : int # ID of the last bidder


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bidding_ui_reference = $BiddingUI
	turn_manager_reference = $".."
	starting_bid = 16
	
	bidding_ui_reference.connect("submit_button_pressed", bid_submitted)
	bidding_ui_reference.connect("pass_button_pressed", player_passed)
	turn_manager_reference.connect("new_hand", reset_bids)
	turn_manager_reference.connect("last_bid", dump_on_dealer)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func bidding_phase_end() -> void:
	bidding_ui_reference.visible = false


func bidding_phase_start() -> void:
	$BiddingUI.visible = true


func bid_submitted() -> void:
	var bid_value : int = bidding_ui_reference.bid_input_box.value
	if bid_value > current_bid && bid_value >= starting_bid:
		bidding_ui_reference.hide_input_interface()
		bidding_ui_reference.invalid_bid_text.visible = false
		
		update_high_bid(bid_value)
		emit_signal("player_has_bid")
	else:
		bidding_ui_reference.invalid_bid_text.text = "You must bid at least %s" % str(max(current_bid + 1, starting_bid))
		bidding_ui_reference.invalid_bid_text.visible = true


func dump_on_dealer() -> void:
	update_high_bid(starting_bid - 1)
	var text : String = "The bid was dumped on player %s for %s"
	bidding_ui_reference.previous_bid_text.text = text % [str(turn_manager_reference.get_current_player_id() + 1), current_bid]


func get_meld(hand : Array[Node2D], trump_suit : String = $"../../CardManager".trump_suit) -> int:
	var meld_run := 0
	var meld_marriage := 0
	var meld_nine_trump := 0
	var meld_hundred_aces := 0
	var meld_hundred_kings := 0
	var meld_hundred_queens := 0
	var meld_hundred_jacks := 0
	var meld_pinochle := 0
	
	var spades : Array[int] = [0, 0, 0, 0, 0, 0] # Nine, Jack, Queen, King, Ten, Ace
	var hearts : Array[int] = [0, 0, 0, 0, 0, 0]
	var clubs : Array[int] = [0, 0, 0, 0, 0, 0]
	var diamonds : Array[int] = [0, 0, 0, 0, 0, 0]
	
	var cur_suit : String
	for cur_card in hand:
		cur_suit = cur_card.card_suit
		if cur_suit == "spade":
			spades[cur_card.card_strength] += 1
		elif cur_suit == "heart":
			hearts[cur_card.card_strength] += 1
		elif cur_suit == "club":
			clubs[cur_card.card_strength] += 1
		elif cur_suit == "diamond":
			diamonds[cur_card.card_strength] += 1
	
	if trump_suit == "spade": # Adds points for a run, marriage of trump, and nine of trump
		meld_marriage = meld_marriage_value * min(spades[CARD_STRENGTH.king], spades[CARD_STRENGTH.queen]) # Marriage
		meld_run = meld_run_value * min(spades[CARD_STRENGTH.jack], spades[CARD_STRENGTH.queen], spades[CARD_STRENGTH.king], spades[CARD_STRENGTH.ten], spades[CARD_STRENGTH.ace]) # Run
		meld_nine_trump = meld_nine_trump_value * spades[CARD_STRENGTH.nine] # Nine
	elif trump_suit == "heart":
		meld_marriage = meld_marriage_value * min(hearts[CARD_STRENGTH.king], hearts[CARD_STRENGTH.queen])
		meld_run = meld_run_value * min(hearts[CARD_STRENGTH.jack], hearts[CARD_STRENGTH.queen], hearts[CARD_STRENGTH.king], hearts[CARD_STRENGTH.ten], hearts[CARD_STRENGTH.ace])
		meld_nine_trump = meld_nine_trump_value * hearts[CARD_STRENGTH.nine]
	elif trump_suit == "club":
		meld_marriage = meld_marriage_value * min(clubs[CARD_STRENGTH.king], clubs[CARD_STRENGTH.queen])
		meld_run = meld_run_value * min(clubs[CARD_STRENGTH.jack], clubs[CARD_STRENGTH.queen], clubs[CARD_STRENGTH.king], clubs[CARD_STRENGTH.ten], clubs[CARD_STRENGTH.ace])
		meld_nine_trump = meld_nine_trump_value * clubs[CARD_STRENGTH.nine]
	elif trump_suit == "diamond":
		meld_marriage = meld_marriage_value * min(hearts[CARD_STRENGTH.king], hearts[CARD_STRENGTH.queen])
		meld_run = meld_run_value * min(diamonds[CARD_STRENGTH.jack], diamonds[CARD_STRENGTH.queen], diamonds[CARD_STRENGTH.king], diamonds[CARD_STRENGTH.ten], diamonds[CARD_STRENGTH.ace])
		meld_nine_trump = meld_nine_trump_value * diamonds[CARD_STRENGTH.nine]

	meld_marriage += meld_marriage_value * min(spades[CARD_STRENGTH.king], spades[CARD_STRENGTH.queen]) # Marriage
	meld_marriage += meld_marriage_value * min(hearts[CARD_STRENGTH.king], hearts[CARD_STRENGTH.queen])
	meld_marriage += meld_marriage_value * min(clubs[CARD_STRENGTH.king], clubs[CARD_STRENGTH.queen])
	meld_marriage += meld_marriage_value * min(diamonds[CARD_STRENGTH.king], diamonds[CARD_STRENGTH.queen])
	
	meld_pinochle = meld_pinochle_value * min(diamonds[CARD_STRENGTH.jack], spades[CARD_STRENGTH.queen]) # Pinochle
	
	meld_hundred_aces = meld_hundred_aces_value * min(spades[CARD_STRENGTH.ace], hearts[CARD_STRENGTH.ace], clubs[CARD_STRENGTH.ace], diamonds[CARD_STRENGTH.ace]) # Hundred aces
	meld_hundred_kings = meld_hundred_kings_value * min(spades[CARD_STRENGTH.king], hearts[CARD_STRENGTH.king], clubs[CARD_STRENGTH.king], diamonds[CARD_STRENGTH.king]) # Hundred kings
	meld_hundred_queens = meld_hundred_queens_value * min(spades[CARD_STRENGTH.queen], hearts[CARD_STRENGTH.queen], clubs[CARD_STRENGTH.queen], diamonds[CARD_STRENGTH.queen]) # Hundred queens
	meld_hundred_jacks = meld_hundred_jacks_value * min(spades[CARD_STRENGTH.jack], hearts[CARD_STRENGTH.jack], clubs[CARD_STRENGTH.jack], diamonds[CARD_STRENGTH.jack]) # Hundred jacks
	
	if meld_run: # Prevents a marriage from counting if it is part of a run
		meld_marriage -= 4 * (meld_run / meld_run_value) # Division in case of a double run
	
	return meld_run + meld_marriage + meld_nine_trump + meld_hundred_aces + meld_hundred_kings + meld_hundred_queens + meld_hundred_jacks + meld_pinochle


func opponent_bid(bid_value : int) -> void:
	if bid_value > current_bid && bid_value >= starting_bid:
		update_high_bid(bid_value)
	else:
		update_previous_bidders_action(true)


func player_passed() -> void:
	update_previous_bidders_action(true)
	emit_signal("player_has_bid")


func update_previous_bidders_action(passed : bool) -> void:
	if passed:
		bidding_ui_reference.previous_bid_text.text = "Player %s passed" % str(turn_manager_reference.get_current_player_id() + 1)
	else:
		var text : String = "Player %s bid %s"
		bidding_ui_reference.previous_bid_text.text = text % [str(turn_manager_reference.get_current_player_id() + 1), current_bid]


func reset_bids() -> void:
	current_bid = 0
	highest_bidder = -1


func start_bidding() -> void:
	bidding_ui_reference.show_input_interface()


func update_high_bid(bid_value : int) -> void:
	current_bid = bid_value
	bidding_ui_reference.high_bid_text.text = "Highest bid: %s" % str(current_bid)
	highest_bidder = turn_manager_reference.get_current_player_id()
	bidding_ui_reference.highest_bidder_text.text = "Player %s has the high bid" % str(highest_bidder + 1)
	update_previous_bidders_action(false)
