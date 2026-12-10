extends Node2D

signal left_mouse_button_clicked
signal left_mouse_button_released

const COLLISION_LAYER_CARD := 1
const COLLISION_LAYER_DECK := 4

var card_manager_reference : Node2D
var deck_reference : Node2D


func _ready() -> void:
	card_manager_reference = $"../CardManager"
	deck_reference = $"../Deck"


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			emit_signal("left_mouse_button_clicked")
			raycast_at_cursor()
		else:
			emit_signal("left_mouse_button_released")


func raycast_at_cursor() -> void:
	var space_state : Object = get_world_2d().direct_space_state
	var parameters : Object = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	var result : Array[Dictionary] = space_state.intersect_point(parameters)
	
	if result.size() > 0:
		var result_collision_mask : int = result[0].collider.collision_layer
		if result_collision_mask == COLLISION_LAYER_CARD: # card clicked
			var card_found : Node2D = card_manager_reference.get_highest_z_index_card(result)
			if card_found:
				card_manager_reference.start_dragging(card_found)
		elif result_collision_mask == COLLISION_LAYER_DECK: # deck clicked
			#while deck_reference.game_deck:
			deck_reference.draw_cards()
			#$"../ChooseTrump".visible = true
			#$"../TurnManager/BiddingManager/BiddingUI".visible = true
			#$"../TurnManager".bidding_phase()
