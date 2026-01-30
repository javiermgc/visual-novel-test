extends Node

signal walk_finished

var walking_sprite: Sprite2D
var limit_x: float
var step_distance = 50.0

var walking_active = false
var last_pressed_button = -1 # -1: None, 0: Left, 1: Right

func start(sprite: Sprite2D, buttons: HBoxContainer, limit: float):
	walking_sprite = sprite
	limit_x = limit
	walking_active = true
	
	# Connect buttons
	# Assuming buttons are children 0 (Left) and 1 (Right)
	var left_btn = buttons.get_child(0)
	var right_btn = buttons.get_child(1)
	
	# Disconnect any previous connections if reusing (though we recreate usually)
	if left_btn.pressed.is_connected(_on_button_pressed):
		left_btn.pressed.disconnect(_on_button_pressed)
	if right_btn.pressed.is_connected(_on_button_pressed):
		right_btn.pressed.disconnect(_on_button_pressed)
		
	left_btn.pressed.connect(_on_button_pressed.bind(0))
	right_btn.pressed.connect(_on_button_pressed.bind(1))

func _on_button_pressed(idx):
	if not walking_active or walking_sprite == null:
		return

	# First step or alternating step
	if last_pressed_button == -1 or idx != last_pressed_button:
		last_pressed_button = idx
		_move_sprite_forward()

func _move_sprite_forward():
	if walking_sprite:
		var tween = create_tween()
		tween.tween_property(walking_sprite, "position:x", walking_sprite.position.x + step_distance, 0.2)
		
		# Check if reached end
		if walking_sprite.position.x > limit_x:
			walking_active = false
			walk_finished.emit()
