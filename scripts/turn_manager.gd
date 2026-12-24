extends Node

signal round_end
signal new_hand
signal last_bid

enum PLAYER_NUMBER {
	player1,
	player2,
	player3,
	player4,
	player5,
	player6,
	player7,
	player8
}

var timer : Node
var card_slot : Node2D
var hand_manager_reference : Node
var card_manager_reference : Node2D
var bidding_manager_reference : Node
var opponent_ai : Node
var num_players : int = 2
var turn_order: Array[int]
var turn_order_counter : int = 0 # Index in turn_order of the player who's turn it is
var first_player_to_play : int = 0 # Used to keep track of the index in turn_order of the player that starts the round


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_manager_reference = $"../CardManager"
	opponent_ai = $"../OpponentAI"
	bidding_manager_reference = $BiddingManager
	
	num_players = 2
	generate_turn_order()
	
	timer = $"../Timer"
	timer.one_shot = true
	timer.wait_time = 2
	hand_manager_reference = $"../HandManager"
	
	$"../ChooseTrump".connect("trump_chosen", choose_trump)
	$"../Deck".connect("cards_dealt", bidding_phase)


func bidding_phase() -> void:
	bidding_manager_reference.bidding_phase_start()
	next_bid()


func choose_trump(suit : String) -> void:
	card_manager_reference.trump_suit = suit
	card_manager_reference.led_suit = suit
	$"../TrumpSuit/SuitSprite".texture = load("res://assets/%s.png" % suit)
	$"../ChooseTrump".visible = false
	
	play_round()


func generate_turn_order() -> void:
	var insertion_indices := {
		PLAYER_NUMBER.player1: 0,
		PLAYER_NUMBER.player2: 1,
		PLAYER_NUMBER.player3: 1,
		PLAYER_NUMBER.player4: 3,
		PLAYER_NUMBER.player5: 3,
		PLAYER_NUMBER.player6: 2,
		PLAYER_NUMBER.player7: 1,
		PLAYER_NUMBER.player8: 7
	}
	
	for player in range(num_players):
		var target_index = insertion_indices[player]
		turn_order.insert(target_index, player)


func get_current_player_id() -> int:
	return turn_order[turn_order_counter]


func next_bid() -> void:
	turn_order_counter = (turn_order_counter + 1) % num_players # Increments to the next player
	if turn_order_counter == first_player_to_play:
		if bidding_manager_reference.highest_bidder != -1: # Someone has bid
			if turn_order_counter: # Dealer bids last
				timer.start() # Wait 2 seconds
				await timer.timeout
				opponent_bid(true)
			else:
				player_bid()
				await bidding_manager_reference.player_has_bid
			first_player_to_play = bidding_manager_reference.highest_bidder
			print("updated first to play")
		else:
			print("dumping")
			emit_signal("last_bid")
		await get_tree().create_timer(7).timeout
		
		turn_order_counter = first_player_to_play
		bidding_manager_reference.bidding_phase_end()
		$"../ChooseTrump".visible = true
	elif turn_order_counter: # Next opponent's bid
		timer.start() # Wait 2 seconds
		await timer.timeout
		opponent_bid()
		next_bid()
	else: # Allows the player to bid
		player_bid()
		await bidding_manager_reference.player_has_bid
		next_bid()


func opponent_bid(is_last_bidder : bool = false) -> void:
	var player : int = turn_order[turn_order_counter]
	var hand : Array[Node2D] = hand_manager_reference.player_hands[player]
	if hand:
		bidding_manager_reference.opponent_bid(opponent_ai.get_bid(hand, is_last_bidder))


func opponent_turn() -> void:
	var player : int = turn_order[turn_order_counter]
	var hand : Array[Node2D] = hand_manager_reference.player_hands[player]
	if hand:
		card_manager_reference.play_card(opponent_ai.choose_card(hand), player)


func player_bid() -> void:
	bidding_manager_reference.start_bidding()


func play_round() -> void:
	while true:
		if turn_order_counter: # Next opponent's turn
			opponent_turn()
		else: # Player's turn
			var hand : Array[Node2D] = hand_manager_reference.player_hands[PLAYER_NUMBER.player1]
			for cur_card in hand: # Re-enables the player's hand on their turn
				cur_card.collision.disabled = false
			await card_manager_reference.card_played
			
			for cur_card in hand: # Prevents playing during opponent turn
				cur_card.collision.disabled = true
		timer.start() # Wait 2 seconds
		await timer.timeout
		
		turn_order_counter = (turn_order_counter + 1) % num_players # Increments to the next player
		if turn_order_counter == first_player_to_play:
			turn_order_counter = turn_order.find(card_manager_reference.strongest_card.card_owner) # The player that won the round starts the next one
			first_player_to_play = turn_order_counter
			emit_signal("round_end")
			
			if card_manager_reference.all_cards_played:
				timer.start() # Wait 2 seconds
				await timer.timeout
				emit_signal("new_hand")
				break
