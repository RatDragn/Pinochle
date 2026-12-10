extends Node2D

signal trump_chosen


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_club_button_pressed() -> void:
	emit_signal("trump_chosen", "club")


func _on_diamond_button_pressed() -> void:
	emit_signal("trump_chosen", "diamond")


func _on_heart_button_pressed() -> void:
	emit_signal("trump_chosen", "heart")


func _on_spade_button_pressed() -> void:
	emit_signal("trump_chosen", "spade")
