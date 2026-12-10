extends Node


enum CARD_STRENGTH {
	nine,
	jack,
	queen,
	king,
	ten,
	ace
}


var cards_on_table : Array[Node2D]
var card_manager_reference : Node2D
var bidding_manager_reference : Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_manager_reference = $"../CardManager"
	bidding_manager_reference = $"../TurnManager/BiddingManager"
	cards_on_table = card_manager_reference.cards_on_table


func choose_card(hand : Array[Node2D]) -> Node2D:
	if !hand:
		return
	
	hand.sort_custom($"../PlayerHand".sort_by_strongest)
	if cards_on_table:
		var playable_cards : Array[Node2D]
		for cur_card in hand: # Adds cards of the same suit to playable cards
			if cur_card.card_suit == card_manager_reference.led_suit:
				playable_cards.append(cur_card)
		if !playable_cards: # Adds trump cards to playable cards if there are no cards of the led suit
			for cur_card in hand:
				if cur_card.card_suit == card_manager_reference.trump_suit:
					playable_cards.append(cur_card)
		
		if playable_cards:
			if playable_cards[0].card_strength > card_manager_reference.strongest_card.card_strength:
				return playable_cards[0] # Plays strongest card in hand if it will beat the strongest card on the table
			
			# TODO: Add playing pointers if teammates have strongest card
			
			return playable_cards[-1] # Plays weakest playable card if can't beat strongest card
	elif card_manager_reference.led_suit: # Will only be true on the first round the bot wins the bid
		var playable_cards : Array[Node2D]
		for cur_card in hand: # Adds trump cards to playable cards
			if cur_card.card_suit == card_manager_reference.led_suit:
				playable_cards.append(cur_card)
		if playable_cards:
			return playable_cards[0]
	elif hand[0].card_strength == CARD_STRENGTH.ace:
		if hand[0].card_suit != card_manager_reference.trump_suit || hand.size() == 1:
			return hand[0] # Plays an ace if leading the turn, unless it is an ace of trump
		else:
			return hand[1] # Plays the ace of trump if it is the last card in the hand
		# Plays weakest card if there is no ace to lead with
	
	return hand[-1]# Plays weakest card if wrong suit and not trump


func get_aces(hand : Array[Node2D]) -> int: # Returns the number of aces
	var num_aces := 0
	for cur_card in hand:
		if cur_card.card_strength == CARD_STRENGTH.ace:
			num_aces += 1
	return num_aces


func get_bid(hand : Array[Node2D], is_last_bidder : bool = false) -> int: # Returns an int of the opponent's bid
	var strongest_suit : int = get_strongest_suit(hand)
	var meld : int
	if strongest_suit == 0:
		meld = bidding_manager_reference.get_meld(hand, "spade")
	elif strongest_suit == 1:
		meld = bidding_manager_reference.get_meld(hand, "heart")
	elif strongest_suit == 2:
		meld = bidding_manager_reference.get_meld(hand, "club")
	else:
		meld = bidding_manager_reference.get_meld(hand, "diamond")
	
	var bid := meld + get_aces(hand) + 4
	var cur_bid = bidding_manager_reference.current_bid
	if is_last_bidder && bid > cur_bid: # One-ups the current bid if the opponent is the last bidder and has enough meld
			return cur_bid + 1
	if bid < cur_bid: # Pass if bid is too high
		return -1
	return  bid


func get_strongest_suit(hand : Array[Node2D]) -> int: # 0 = spades, 1 = hearts, 2 = clubs, 3 = diamonds
	var suits : Array[int] = get_runs(hand) # [spades, hearts, clubs, diamonds]
	var runs : Array[int] # Indices of suits that have runs
	for i in range(len(runs)): # Double run
		if suits[i] == 2:
			runs.append(i)
	if !runs: # Single run
		for i in range(len(runs)):
			if suits[i]:
				runs.append(i)
	if len(runs) == 1: # Returns the suit that has the most runs if a single suit has the most runs
		return runs[0]
	
	var suit_lengths := [0, 0, 0, 0] # [spades, hearts, clubs, diamonds]
	var suit_strengths := [0, 0, 0, 0] # [spades, hearts, clubs, diamonds]
	var cur_suit : String
	var cur_strength : int
	
	for cur_card in hand: # Adds cards of the same suit to playable cards
		cur_suit = cur_card.card_suit
		cur_strength = cur_card.card_strength
		if cur_suit == "spade":
			suit_lengths[0] += 1
			suit_strengths[0] += cur_strength
		elif cur_suit == "heart":
			suit_lengths[1] += 1
			suit_strengths[1] += cur_strength
		elif cur_suit == "club":
			suit_lengths[2] += 1
			suit_strengths[2] += cur_strength
		else:
			suit_lengths[3] += 1
			suit_strengths[3] += cur_strength
	
	var longest_length : int
	var strongest_strength : int 
	var strongest_longs : Array[int]
	var meld_if_spades := 0; var meld_if_hearts := 0; var meld_if_clubs := 0; var meld_if_diamonds := 0
	var max_potential_meld
	if runs: # Only searches the suits with runs
		var longest_runs : Array[int]
		for index in runs:
			longest_runs.append(suit_lengths[index])
		longest_length = longest_runs.max()
		if longest_runs.count(longest_length) == 1: # Returns the suit with the most cards if no tie for most cards
			for suits_index in runs:
				if suit_lengths[suits_index] == longest_length:
					return suits_index
		
		for suits_index in runs: # Prepares the array for returning the strongest suit
			if suit_lengths[suits_index] == longest_length:
				strongest_longs.append(suit_strengths[suits_index])
		strongest_strength = strongest_longs.max()
		for suits_index in runs:
			if suit_strengths[suits_index] == strongest_strength:
				if strongest_longs.count(strongest_strength) == 1: # Returns the strongest suit if there is no tie
					return suits_index
				if suits_index == 0:
					meld_if_spades = bidding_manager_reference.get_meld(hand, "spade")
				elif suits_index == 1:
					meld_if_hearts = bidding_manager_reference.get_meld(hand, "heart")
				elif suits_index == 2:
					meld_if_clubs = bidding_manager_reference.get_meld(hand, "club")
				else:
					meld_if_diamonds = bidding_manager_reference.get_meld(hand, "diamond")
	else:
		longest_length = suit_lengths.max()
		if suit_lengths.count(longest_length) == 1: # Returns the suit with the most cards if no tie for most cards
			return suit_lengths.find(longest_length)
		for suits_index in range(len(suit_lengths)):# Prepares the array for returning the strongest suit
			if suit_lengths[suits_index] == longest_length:
				strongest_longs.append(suit_strengths[suits_index])
		strongest_strength = strongest_longs.max()
		for suits_index in range(4):
			if suit_strengths[suits_index] == strongest_strength && suit_lengths[suits_index] == longest_length:
				if strongest_longs.count(strongest_strength) == 1: # Returns the strongest suit if there is no tie
					return suits_index
				if suits_index == 0:
					meld_if_spades = bidding_manager_reference.get_meld(hand, "spade")
				elif suits_index == 1:
					meld_if_hearts = bidding_manager_reference.get_meld(hand, "heart")
				elif suits_index == 2:
					meld_if_clubs = bidding_manager_reference.get_meld(hand, "club")
				else:
					meld_if_diamonds = bidding_manager_reference.get_meld(hand, "diamond")
	max_potential_meld = max(meld_if_spades, meld_if_hearts, meld_if_clubs, meld_if_diamonds)
	if meld_if_spades == max_potential_meld: # Returns the suit that would provide the most meld if trump if there is a tie between longest and strongest suits
		return 0
	if meld_if_hearts == max_potential_meld:
		return 1
	if meld_if_clubs == max_potential_meld:
		return 2
	else:
		return 3


func get_runs(hand : Array[Node2D]) -> Array[int]: # [spades, hearts, clubs, diamonds]
	var suits : Array[int] = [0, 0, 0, 0] # [spades, hearts, clubs, diamonds]
	var spades : Array[int] = [0, 0, 0, 0, 0, 0] # [Nine, Jack, Queen, King, Ten, Ace]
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
	
	suits[0] = min(spades[CARD_STRENGTH.jack], spades[CARD_STRENGTH.queen], spades[CARD_STRENGTH.king], spades[CARD_STRENGTH.ten], spades[CARD_STRENGTH.ace])
	suits[1] = min(hearts[CARD_STRENGTH.jack], hearts[CARD_STRENGTH.queen], hearts[CARD_STRENGTH.king], hearts[CARD_STRENGTH.ten], hearts[CARD_STRENGTH.ace])
	suits[2] = min(clubs[CARD_STRENGTH.jack], clubs[CARD_STRENGTH.queen], clubs[CARD_STRENGTH.king], clubs[CARD_STRENGTH.ten], clubs[CARD_STRENGTH.ace])
	suits[3] = min(hearts[CARD_STRENGTH.jack], diamonds[CARD_STRENGTH.queen], diamonds[CARD_STRENGTH.king], diamonds[CARD_STRENGTH.ten], diamonds[CARD_STRENGTH.ace])
	
	return suits
