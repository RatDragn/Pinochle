extends Node2D

signal pass_button_pressed
signal submit_button_pressed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pass_button_pressed() -> void:
	emit_signal("pass_button_pressed")


func _on_submit_button_pressed() -> void:
	emit_signal("submit_button_pressed")


func hide_input_interface() -> void:
	$Control/PanelContainer/MarginContainer/VBoxContainer/InputContainer.visible = false


func show_input_interface() -> void:
	$Control/PanelContainer/MarginContainer/VBoxContainer/InputContainer.visible = true
