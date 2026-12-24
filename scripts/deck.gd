extends Node2D

signal cards_dealt

const CARD_SCENE_PATH := "res://scenes/card.tscn"

var game_deck := [
	"ace_club", "ace_diamond", "ace_spade", "ace_heart",
	"ten_club", "ten_diamond", "ten_spade", "ten_heart",
	"king_club", "king_diamond", "king_spade", "king_heart",
	"queen_club", "queen_diamond", "queen_spade", "queen_heart",
	"jack_club", "jack_diamond", "jack_spade", "jack_heart",
	"nine_club", "nine_diamond", "nine_spade", "nine_heart"
]

var game_deck_nodes : Array[Node2D] = []

var card_database_reference : Script
var num_players : int
var hand_manager_reference : Node
var turn_manager_reference : Node
var card_manager_reference : Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	turn_manager_reference = $"../TurnManager"
	hand_manager_reference = $"../HandManager"
	card_manager_reference = $"../CardManager"
	num_players = turn_manager_reference.num_players
	
	game_deck.append_array(game_deck)
	if turn_manager_reference.num_players > 4:
		game_deck.append_array(game_deck)
	
	card_database_reference = preload("res://scripts/card_database.gd")
	card_manager_reference.connect("deck_ready", deck_visible)
	
	for i in range(game_deck.size()): # Initialize cards
		var card_drawn_name : String = game_deck[i]
		var card_scene : Object = preload(CARD_SCENE_PATH)
		var new_card : Node2D = card_scene.instantiate()
		var card_image_path := "res://assets/%s.png" % card_drawn_name.get_slice('_', 0)
		new_card.get_node("Sprite").texture = load(card_image_path)
		var card_suit_image_path : String = "res://assets/%s.png" % card_database_reference.CARDS[card_drawn_name][1] # Adds suit to card
		new_card.get_node("Sprite/SpriteSuit").texture = load(card_suit_image_path)
		new_card.set("card_strength", card_database_reference.CARDS[card_drawn_name][0])
		new_card.set("card_suit", card_database_reference.CARDS[card_drawn_name][1])
		
		card_manager_reference.add_child(new_card)
		new_card.name = card_drawn_name
		new_card.visible = false
		new_card.collision.disabled = true
		
		game_deck_nodes.append(new_card)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func draw_cards() -> void:
	var player := 0
	game_deck_nodes.shuffle()
	for i in range(game_deck_nodes.size()): # Move cards from deck to player hands
		var card : Node2D = game_deck_nodes[i]
		card.visible = true
		if player: # Hides opponent's cards from the player
			card.get_node("SpriteCardBack").visible = true
		else:
			card.get_node("SpriteCardBack").visible = false
		hand_manager_reference.add_card_to_hand(card, player)
		card.card_owner = player
		
		player = (player + 1) % num_players
	
	$Area2D/CollisionShape2D.disabled = true# Hide deck after cards are dealt
	$Sprite2D.visible = false
	
	emit_signal("cards_dealt")


func deck_visible() -> void:
	$Area2D/CollisionShape2D.disabled = false
	$Sprite2D.visible = true
