extends Node2D

const CARD_WIDTH := 80

var hand_y_position := 980
var hand_x_position : int
var player_hand : Array[Node2D] = []
var earned_cards : Array[Node2D] = []
var center_screen_x : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_x_position = get_viewport().size.x / 2


func add_card_to_hand(card) -> void:
	if card not in player_hand:
		player_hand.insert(0, card)
		player_hand.sort_custom(sort_by_strongest)
		player_hand.sort_custom(sort_by_suit)
	else:
		animate_card_to_position(card, card.hand_position)
	update_hand_positions()


func animate_card_to_position(card, new_position) -> void:
	var tween := get_tree().create_tween()
	var animation_time : float = .2
	if card in player_hand:
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_ELASTIC)
		animation_time = 1.25
	tween.tween_property(card, "position", new_position, animation_time)


func calculate_card_position(index) -> int:
	var hand_width := (player_hand.size() - 1) * (CARD_WIDTH - 10)
	var x_offset : int = hand_x_position + index * (CARD_WIDTH - 10) - hand_width / 2
	return x_offset


func remove_card_from_hand(card) -> void:
	if card in player_hand:
		player_hand.erase(card)
		update_hand_positions()


func sort_by_strongest(a : Node2D, b : Node2D) -> bool:
	if a.card_strength > b.card_strength:
		return true
	return false


func sort_by_suit(a : Node2D, b : Node2D) -> bool:
	if a.card_suit == "diamond": # Prevents 2 red suits being next to each other
		return false
	if b.card_suit == "diamond":
		return true
	
	if a.card_suit > b.card_suit:
		return true
	return false


func update_hand_positions() -> void:
	var card : Node2D
	var y_offset : int
	var rotation_offset := -player_hand.size() - 1
	for i in range(player_hand.size()):
		card = player_hand[i]
		card.z_index = i

		rotation_offset += 2
		y_offset = -pow(i, 2) + (player_hand.size() - 1) * i
		
		card.hand_position = Vector2(calculate_card_position(i), hand_y_position - y_offset)
		card.rotation_degrees = rotation_offset
		#card.collision.rotation_degrees = rotation_offset
		animate_card_to_position(card, card.hand_position)
