extends Node2D

@onready var sprite = $Sprite
@onready var sprite_card_back = $SpriteCardBack

var card_strength : int
var card_suit : String
var hand_position : Vector2
var card_owner : int


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$SpriteCardBack.visible = true
	$Sprite.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
