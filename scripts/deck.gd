extends Node2D

const PLAYER_CARD_SCENE_PATH := "res://scenes/card.tscn"
const OPPONENT_CARD_SCENE_PATH := "res://scenes/opponent_card.tscn"

const CARD_SCENES := [
	PLAYER_CARD_SCENE_PATH,
	OPPONENT_CARD_SCENE_PATH
]

var game_deck := [
	"ace_club", "ace_diamond", "ace_spade", "ace_heart",
	"ten_club", "ten_diamond", "ten_spade", "ten_heart",
	"king_club", "king_diamond", "king_spade", "king_heart",
	"queen_club", "queen_diamond", "queen_spade", "queen_heart",
	"jack_club", "jack_diamond", "jack_spade", "jack_heart",
	"nine_club", "nine_diamond", "nine_spade", "nine_heart"
]

var card_database_reference : Script
var num_players : int
var player_array : Array[Node2D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	num_players = $"../TurnManager".num_players
	player_array.append($"../PlayerHand")
	player_array.append($"../OpponentHand")
	game_deck.shuffle()
	card_database_reference = preload("res://scripts/card_database.gd")
	#game_deck.append_array(game_deck)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func draw_card() -> void:
	if game_deck.size() >= num_players: # Edge case if somehow the deck runs out of cards while drawing
		for player in num_players:
			var card_drawn_name : String = game_deck[0]
			game_deck.erase(card_drawn_name)
			
			if game_deck.size() == 0:
				$Area2D/CollisionShape2D.disabled = true
				$Sprite2D.visible = false
			
			var card_scene : Object
			if player == 0:
					card_scene = preload(CARD_SCENES[0])
			elif player == 1:
					card_scene = preload(CARD_SCENES[1])
			
			var new_card : Node2D = card_scene.instantiate()
			var card_image_path := "res://assets/%s.png" % card_drawn_name.get_slice('_', 0)
			new_card.get_node("Sprite").texture = load(card_image_path)
			var card_suit_image_path : String = "res://assets/%s.png" % card_database_reference.CARDS[card_drawn_name][1] # Adds suit to card
			new_card.get_node("Sprite/SpriteSuit").texture = load(card_suit_image_path)
			new_card.set("card_strength", card_database_reference.CARDS[card_drawn_name][0])
			new_card.set("card_suit", card_database_reference.CARDS[card_drawn_name][1])
			new_card.set("card_owner", player)
			
			$"../CardManager".add_child(new_card)
			new_card.name = card_drawn_name
			if player == 0: # Disables the player's hand until trump is chosen
				new_card.collision.disabled = true
			player_array[player].add_card_to_hand(new_card)
