extends Node2D

signal pass_button_pressed
signal submit_button_pressed

@onready var high_bid_text : Label = $Control/PanelContainer/MarginContainer/VBoxContainer/MarginHighBid/VBoxContainer/HighBidText
@onready var highest_bidder_text : Label = $Control/PanelContainer/MarginContainer/VBoxContainer/MarginHighBid/VBoxContainer/HighestBidderID
@onready var previous_bid_text : Label = $Control/PanelContainer/MarginContainer/VBoxContainer/MarginPreviousBid/PreviousBidText
@onready var bid_input_box : SpinBox = $Control/PanelContainer/MarginContainer/VBoxContainer/InputContainer/BidInputBox
@onready var invalid_bid_text : Label = $Control/InvalidBidText

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pass_button_pressed() -> void:
	emit_signal("pass_button_pressed")
	hide_input_interface()


func _on_submit_button_pressed() -> void:
	emit_signal("submit_button_pressed")


func hide_input_interface() -> void:
	$Control/PanelContainer/MarginContainer/VBoxContainer/InputContainer.visible = false


func show_input_interface() -> void:
	$Control/PanelContainer/MarginContainer/VBoxContainer/InputContainer.visible = true
