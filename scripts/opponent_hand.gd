extends Node2D

const CARD_WIDTH := 80

var hand_y_position := 20
var hand_x_position : int
var player_hand : Array[Node2D]
var center_screen_x : int
var earned_cards : Array[Node2D] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_x_position = get_viewport().size.x / 2


func add_card_to_hand(card) -> void:
	if card not in player_hand:
		player_hand.insert(0, card)
		update_hand_positions()
	else:
		animate_card_to_position(card, card.hand_position)


func animate_card_to_position(card, new_position) -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(card, "position", new_position, 0.2)


func calculate_card_position(index) -> int:
	var hand_width := (player_hand.size() - 1) * (CARD_WIDTH - 30)
	var x_offset : int = hand_x_position + index * (CARD_WIDTH - 30) - hand_width / 2
	return x_offset


func remove_card_from_hand(card) -> void:
	if card in player_hand:
		player_hand.erase(card)
		update_hand_positions()


func update_hand_positions() -> void:
	player_hand.sort_custom($"../PlayerHand".sort_by_strongest)
	for i in range(player_hand.size()):
		var card : Object = player_hand[i]
		card.z_index = i
		card.hand_position = Vector2(calculate_card_position(i), hand_y_position)
		animate_card_to_position(card, card.hand_position)
