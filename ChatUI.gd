extends Control

@onready var messages_container = $MainPanel/VBoxContainer/ScrollArea/Messages
@onready var sent_sound = $SentSound
@onready var received_sound = $ReceivedSound

var typing_indicator = null

func show_typing():
	if typing_indicator: return
	
	# Create a bubble similar to received message
	var panel_container = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.9, 0.9, 0.9, 1)
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_right = 15
	style.corner_radius_bottom_left = 2
	panel_container.add_theme_stylebox_override("panel", style)
	panel_container.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 15)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 15)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel_container.add_child(margin)
	
	var label = Label.new()
	label.text = "typing..."
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1)) # Lighter text
	label.add_theme_font_override("font", preload("res://IndieFlower-Regular.ttf"))
	margin.add_child(label)
	
	messages_container.add_child(panel_container)
	typing_indicator = panel_container
	
	# Animate pop-in
	panel_container.pivot_offset = Vector2(0, panel_container.size.y)
	panel_container.scale = Vector2.ZERO
	var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel_container, "scale", Vector2.ONE, 0.4)
	
	# Simple looping animation for the text opacity or something could be nice, 
	# but for now just the static bubble is fine as a prototype.

func hide_typing():
	if typing_indicator:
		typing_indicator.queue_free()
		typing_indicator = null

func add_sent_message(text: String):
	# Play sound
	sent_sound.play()
	
	# Create a new message bubble similar to the ones in the TSCN
	var panel_container = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.75, 0.85, 0.75, 1) # Pastel green
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_right = 2
	style.corner_radius_bottom_left = 15
	panel_container.add_theme_stylebox_override("panel", style)
	panel_container.size_flags_horizontal = Control.SIZE_SHRINK_END
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 15)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 15)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel_container.add_child(margin)
	
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color(0.2, 0.3, 0.2, 1))
	label.add_theme_font_override("font", preload("res://IndieFlower-Regular.ttf"))
	margin.add_child(label)
	
	messages_container.add_child(panel_container)
	
	# Animate pop-in
	panel_container.pivot_offset = Vector2(panel_container.size.x, panel_container.size.y) # Bottom right for sent
	panel_container.scale = Vector2.ZERO
	var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel_container, "scale", Vector2.ONE, 0.4)

func add_received_message(text: String):
	# Play sound
	received_sound.play()
	
	# Create a new message bubble for received messages
	var panel_container = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.9, 0.9, 0.9, 1) # Pastel gray/white
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_right = 15
	style.corner_radius_bottom_left = 2 # Tail on bottom left
	panel_container.add_theme_stylebox_override("panel", style)
	panel_container.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN # Align left
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 15)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 15)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel_container.add_child(margin)
	
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2, 1))
	label.add_theme_font_override("font", preload("res://IndieFlower-Regular.ttf"))
	margin.add_child(label)
	
	messages_container.add_child(panel_container)
	
	# Animate pop-in
	panel_container.pivot_offset = Vector2(0, panel_container.size.y) # Bottom left for received
	panel_container.scale = Vector2.ZERO
	var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel_container, "scale", Vector2.ONE, 0.4)
