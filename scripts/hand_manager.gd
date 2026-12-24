extends Node

const CARD_WIDTH := 80

var center_screen_x : int
var player_hands : Array[Array]
var player_hand_positions : Array[Array] # [[coords : Vector2, rotation_degrees : int], [coords : Vector2, rotation_degrees : int]]
var player_earned_cards : Array[Array]
var cur_hand : Array[Node2D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var new_hand : Array[Node2D]
	var earned_cards : Array[Node2D]
	var coords : Vector2
	var rotation_degrees : int
	for i in range(8):
		new_hand = [] # Prevents all hands being the same reference
		player_hands.append(new_hand)
		
		earned_cards = []
		player_earned_cards.append(earned_cards)
		
		rotation_degrees = $"../EarnedCardSlots".get_node("EarnedCardSlot%s" % i).rotation_degrees - 90 # Gets the rotation from the corresponding card slot
		if i == 0: # Positions of each player's hand
			coords.x = get_viewport().size.x / 2
			coords.y = 980
		elif i == 1:
			coords.x = get_viewport().size.x / 2
			coords.y = 50
		elif i == 2:
			coords.x = 50
			coords.y = get_viewport().size.y / 2
		elif i == 3:
			coords.x = 1870
			coords.y = get_viewport().size.y / 2
		elif i == 4:
			coords.x = 1650
			coords.y = 110
		elif i == 5:
			coords.x = 270
			coords.y = 110
		elif i == 6:
			coords.x = 270
			coords.y = 970
		elif i == 7:
			coords.x = 1650
			coords.y = 970
		
		player_hand_positions.append([coords, rotation_degrees])
	


func add_card_to_hand(card : Node2D, player_num : int) -> void:
	cur_hand = player_hands[player_num]
	if card not in cur_hand:
		cur_hand.append(card)
		cur_hand.sort_custom(sort_by_strongest)
		sort_by_suit_stable(cur_hand)
	else:
		animate_card_to_position(card, card.hand_position, player_num)
	update_hand_positions(player_num)


func animate_card_to_position(card : Node2D, new_position : Vector2, player_num : int) -> void:
	cur_hand = player_hands[player_num]
	var tween := get_tree().create_tween()
	var animation_time : float = .2
	if !player_num && card in cur_hand:
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_ELASTIC)
		animation_time = 1.25
	tween.tween_property(card, "position", new_position, animation_time)


func calculate_card_position(index : int, player_num : int) -> int:
	var card_separator : int
	if player_num:
		card_separator = 50
	else:
		card_separator = 15
	var hand_width := (cur_hand.size() - 1) * (CARD_WIDTH - card_separator)
	var x_offset : int = player_hand_positions[player_num][0].x + index * (CARD_WIDTH - card_separator) - hand_width / 2
	return x_offset


func remove_card_from_hand(card : Node2D, player_num : int) -> void:
	cur_hand = player_hands[player_num]
	if card in cur_hand:
		cur_hand.erase(card)
		update_hand_positions(player_num)


func sort_by_strongest(a : Node2D, b : Node2D) -> bool:
	if a.card_strength > b.card_strength:
		return true
	return false


func sort_by_suit_stable(cards : Array[Node2D]): # Counting sort
	var suit_counts : Array[int] = [0, 0, 0, 0]
	
	for card in cards:
		if card.card_suit == "spade":
			suit_counts[0] += 1
		elif card.card_suit == "heart":
			suit_counts[1] += 1
		elif card.card_suit == "club":
			suit_counts[2] += 1
		elif card.card_suit == "diamond":
			suit_counts[3] += 1
	
	for i in range(1, suit_counts.size()):
		suit_counts[i] += suit_counts[i-1]
	
	suit_counts.pop_back()
	suit_counts.push_front(0)
	
	var new_array : Array[Node2D] = cards.duplicate()
	
	for i in range(cards.size()):
		var card : Node2D  = cards[i]
		if card.card_suit == "spade":
			new_array[suit_counts[0]] = cards[i]
			suit_counts[0] += 1
		elif card.card_suit == "heart":
			new_array[suit_counts[1]] = cards[i]
			suit_counts[1] += 1
		elif card.card_suit == "club":
			new_array[suit_counts[2]] = cards[i]
			suit_counts[2] += 1
		elif card.card_suit == "diamond":
			new_array[suit_counts[3]] = cards[i]
			suit_counts[3] += 1
	
	cards.assign(new_array)


func update_hand_positions(player_num : int) -> void:
	cur_hand = player_hands[player_num]
	var card : Node2D
	var y_offset : int = 0
	var rotation_offset : int
	if player_num:
		rotation_offset = 0
	else:
		rotation_offset = -cur_hand.size() - 1
	var hand_center : Vector2 = player_hand_positions[player_num][0]
	var base_rotation : int = player_hand_positions[player_num][1]
	
	for i in range(cur_hand.size()):
		card = cur_hand[i]
		card.z_index = i

		if !player_num:
			rotation_offset += 2
			y_offset = -pow(i, 2) + (cur_hand.size() - 1) * i
		
		var x_offset : int = calculate_card_position(i, player_num) - hand_center.x
		var local_offset := Vector2(x_offset, -y_offset).rotated(deg_to_rad(base_rotation))
		card.hand_position = hand_center + local_offset
		
		card.rotation_degrees = rotation_offset + base_rotation
		animate_card_to_position(card, card.hand_position, player_num)
