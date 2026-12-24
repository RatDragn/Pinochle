extends Node2D

signal card_played
signal deck_ready

const COLLISION_LAYER_CARD := 1
const COLLISION_LAYER_CARD_SLOT := 2

var deck_reference : Node2D
var turn_manager_reference : Node

var screen_size : Vector2
var card_being_hovered : Node2D
var card_being_dragged : Node2D
var num_cards_on_table := 0
var cards_on_table : Array[Node2D] = []
var strongest_card : Node2D
var card_slot_position : Vector2
var led_suit : String
var trump_suit : String
var hover_sound : AudioStreamPlayer
var all_cards_played : bool = false


var hand_manager_reference : Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	hand_manager_reference = $"../HandManager"
	deck_reference = $"../Deck"
	turn_manager_reference = $"../TurnManager"
	
	card_slot_position = $"../CardSlot".position
	$"../InputManager".connect("left_mouse_button_released", on_left_click_released)
	turn_manager_reference.connect("round_end", on_round_end)
	turn_manager_reference.connect("new_hand", reset_deck)
	hover_sound = $CardHoverClick


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if card_being_dragged:
		var mouse_pos : Vector2 = get_global_mouse_position()
		card_being_dragged.position = Vector2(clamp(mouse_pos.x, 0, screen_size.x), clamp(mouse_pos.y, 0, screen_size.y))
		if card_being_dragged != card_being_hovered: # Prevents dragged card not being the highlighted one due to fast mouse movements
			if card_being_hovered: # Prevents error when no card is hovered yet one is dragged due to fast mouse movements
				highlight_card(card_being_hovered, false)
			highlight_card(card_being_dragged, true)
	
	if card_being_hovered && card_being_hovered != raycast_check_for_card():
		on_hovered_off_card(card_being_hovered)


func check_if_card_is_legal(card: Node2D) -> bool:
	var hand : Array[Node2D] = hand_manager_reference.player_hands[0]
	var played_suit : String = card.card_suit
	if !hand:
		return false
	
	var playable_cards : Array[Node2D] # Used for checking for legal cards in the player's hand if the card is illegal
	var trump_cards : Array[Node2D]
	
	if !cards_on_table:
		if led_suit && card.card_suit != led_suit:
			for cur_card in hand:
				if cur_card.card_suit == trump_suit:
					trump_cards.append(cur_card)
			if trump_cards:
				return false # Card not legal if first round and player could trump but did not
		return true # Card legal if it is the first card of not first round

	for cur_card in hand:
		if cur_card.card_suit == led_suit:
			playable_cards.append(cur_card)
		if cur_card.card_suit == trump_suit:
			trump_cards.append(cur_card)
	
	if played_suit != led_suit:
		if playable_cards:
			return false# Card not legal if there are cards in the player's hand that match the led suit and played card is a different suit
		if played_suit != trump_suit && trump_cards:
			return false # Card not legal if player can trump, but did not
		return true # Card legal if player can not follow suit or trump

	var trump_strength : int
	if played_suit == strongest_card.card_suit:
		trump_strength = 0
	elif played_suit == trump_suit:
		trump_strength = 10
	if card.card_strength + trump_strength > strongest_card.card_strength:
		return true # Card legal if it beats the strongest card
	
	if playable_cards:
		playable_cards.sort_custom(hand_manager_reference.sort_by_strongest)
		if playable_cards[0].card_strength > strongest_card.card_strength:
			return false # Card not legal if the player can beat the strongest card, but did not
	elif trump_cards:
		trump_cards.sort_custom(hand_manager_reference.sort_by_strongest)
		if trump_cards[0].card_strength > strongest_card.card_strength:
			return false # Card not legal if the player can beat the strongest card, but did not
	
	return true


func connect_card_signals(card : Node2D) -> void:
	card.hovered.connect(on_hovered_over_card)


func get_highest_z_index_card(cards) -> Node2D:
	var highest_z_card : Node2D = null
	var highest_z_index : int = -999
	
	var cur_card : Node2D
	for card in cards:
		cur_card = card.collider.get_parent()
		if highest_z_index < cur_card.z_index:
			highest_z_card = cur_card
			highest_z_index = highest_z_card.z_index
	
	return highest_z_card


func highlight_card(card : Node2D, hovering : bool) -> void: # Enlarges card and brings it to front when hovered
	if hovering:
		card_being_hovered = card
		card.scale = Vector2(1.3, 1.3)
		card.z_index += 999
		if !hover_sound.playing:
			hover_sound.play()
	else:
		card_being_hovered = null
		card.scale = Vector2(1, 1)
		if card in hand_manager_reference.player_hands[0]: # Prevents z index from changing if card was played
			if card.z_index > 800: # Prevents z index from incorrectly changing when letting go of the card
				card.z_index -= 999


func on_hovered_off_card(card : Node2D) -> void:
	if !card_being_dragged && card == card_being_hovered:
		highlight_card(card, false)
		
		#Check if moving mouse to a different card
		var new_card_hovered : Node2D = raycast_check_for_card()
		if new_card_hovered:
			highlight_card(new_card_hovered, true)
		else:
			card_being_hovered = null


func on_hovered_over_card(card : Node2D) -> void:
	if !card_being_dragged && !card_being_hovered:
		highlight_card(card, true)


func on_left_click_released() -> void:
	if card_being_dragged:
		stop_dragging()


func on_round_end() -> void:
	var owner : int = strongest_card.card_owner
	hand_manager_reference.player_earned_cards[owner].append_array(cards_on_table)
	var slot : Node2D = $"../EarnedCardSlots/".get_node("EarnedCardSlot%s" % str(owner))
	for card in cards_on_table:
		hand_manager_reference.animate_card_to_position(card, slot.position, owner)
		card.rotation_degrees = slot.rotation_degrees
	
	for cur_card in cards_on_table:
		cur_card.sprite_card_back.visible = true
	cards_on_table.clear()
	
	led_suit = ""
	$"../LeadSuit/SuitSprite".texture = null
	strongest_card = null
	$"../StrongestCard".texture = load("res://assets/blankCard.png")
	$"../StrongestCard/StrongestSuit".texture = null
	num_cards_on_table = 0
	
	if !hand_manager_reference.player_hands[0]:
		all_cards_played = true


func play_card(card: Node2D, player : int) -> void:
	if num_cards_on_table == 0:
		led_suit = card.get("card_suit")
		$"../LeadSuit/SuitSprite".texture = load("res://assets/%s.png" % led_suit)
	
	card.sprite_card_back.visible = false
	card.sprite.visible = true
	
	card.collision.disabled = true
	hand_manager_reference.remove_card_from_hand(card, player)
	hand_manager_reference.animate_card_to_position(card, card_slot_position, player)
	cards_on_table.append(card)
	num_cards_on_table += 1
	card.z_index = num_cards_on_table # Makes last card put down, appear on top
	card.rotation_degrees = 0
	update_strongest_card()


func raycast_check_for_card() -> Node2D:
	var space_state : Object = get_world_2d().direct_space_state
	var parameters : Object = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_LAYER_CARD
	var result : Array[Dictionary] = space_state.intersect_point(parameters)
	
	if result.size() > 0:
		return get_highest_z_index_card(result)
	return null


func raycast_check_for_card_slot() -> Node2D:
	var space_state : Object = get_world_2d().direct_space_state
	var parameters : Object = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_LAYER_CARD_SLOT
	var result : Array[Dictionary] = space_state.intersect_point(parameters)
	
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null


func reset_deck() -> void:
	for player in hand_manager_reference.player_hands:
		for card in player.earned_cards:
			card.position = deck_reference.position
			card.rotation_degrees = 0
			card.visible = false
		player.earned_cards.clear()
	all_cards_played = false
	emit_signal("deck_ready")


func start_dragging(card : Node2D) -> void:
	card_being_dragged = card
	card.rotation_degrees = 0
	
	var active_tweens = get_tree().get_processed_tweens()
	for tween in active_tweens: # Stops tweens if one is playing when the player grabs a card
		if tween.is_valid() and tween.is_running():
			tween.custom_step(2)


func stop_dragging() -> void:
	var card_slot_found : Node2D = raycast_check_for_card_slot()
	if card_slot_found && check_if_card_is_legal(card_being_dragged):
		play_card(card_being_dragged, 0)
		emit_signal("card_played")
	else:
		hand_manager_reference.add_card_to_hand(card_being_dragged, 0)
	
	card_being_dragged = null


func update_strongest_card() -> void:
	if !strongest_card:
		strongest_card = cards_on_table[0]
	var highest_strength : int = strongest_card.card_strength
	
	for cur_card in cards_on_table:
		var cur_suit : String = cur_card.card_suit
		var trump_suit_bonus_strength := -10
		if cur_suit == trump_suit && strongest_card.card_suit != cur_suit:
			trump_suit_bonus_strength = 10
		elif cur_suit == led_suit || cur_suit == strongest_card.card_suit:
			trump_suit_bonus_strength = 0
		if highest_strength < cur_card.card_strength + trump_suit_bonus_strength:
			strongest_card = cur_card
			highest_strength = strongest_card.card_strength
	$"../StrongestCard".texture = load("res://assets/%s.png" % strongest_card.name.get_slice('_', 0))
	$"../StrongestCard/StrongestSuit".texture = load("res://assets/%s.png" % strongest_card.card_suit)
