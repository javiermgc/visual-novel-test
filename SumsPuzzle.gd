extends Control

@onready var sums_container = $CenterContainer/VBoxContainer/SumsContainer
@onready var options_container = $CenterContainer/VBoxContainer/OptionsContainer
@onready var back_button = $BackButton

const SumPlaceholder = preload("res://SumPlaceholder.gd")
const FONT = preload("res://IndieFlower-Regular.ttf")

var level_data = {}
var current_sum_index = 0
var sum_rows = [] # Array of dictionaries: { "expression_label": Label, "placeholder": Control, "answer_label": Label, "data": {} }

func _ready():
	back_button.pressed.connect(_on_back_pressed)
	load_level_data()
	setup_level()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")

func load_level_data():
	var file = FileAccess.open("res://sums.json", FileAccess.READ)
	if file:
		var content = file.get_as_text()
		var json = JSON.new()
		var error = json.parse(content)
		if error == OK:
			var data = json.data
			if data.size() > 0:
				level_data = data[0] # Just take the first level for now
		else:
			print("JSON Parse Error: ", json.get_error_message())

func setup_level():
	# Clear existing
	for child in sums_container.get_children():
		child.queue_free()
	for child in options_container.get_children():
		child.queue_free()
	
	sum_rows.clear()
	current_sum_index = 0
	
	if not level_data.has("sums"): return
	
	# Create Sum Rows
	for sum_info in level_data["sums"]:
		var row = HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 15)
		
		# Expression "2 + 2 ="
		var label = Label.new()
		label.text = sum_info["expression"] + " ="
		label.add_theme_font_override("font", FONT)
		label.add_theme_font_size_override("font_size", 48)
		label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
		row.add_child(label)
		
		# Placeholder container (to hold the custom drawing and the answer label)
		var p_container = CenterContainer.new()
		p_container.custom_minimum_size = Vector2(60, 60)
		
		var placeholder = SumPlaceholder.new()
		placeholder.custom_minimum_size = Vector2(60, 60)
		placeholder.set_state("inactive")
		
		# Answer Label (Hidden initially or empty)
		var ans_label = Label.new()
		ans_label.text = ""
		ans_label.add_theme_font_override("font", FONT)
		ans_label.add_theme_font_size_override("font_size", 48)
		ans_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
		
		p_container.add_child(placeholder)
		p_container.add_child(ans_label)
		
		row.add_child(p_container)
		sums_container.add_child(row)
		
		sum_rows.append({
			"expression_label": label,
			"placeholder": placeholder,
			"answer_label": ans_label,
			"data": sum_info,
			"row_node": row
		})
	
	# Create Options
	if level_data.has("options"):
		for opt_val in level_data["options"]:
			var btn = Button.new()
			btn.text = str(opt_val)
			btn.custom_minimum_size = Vector2(60, 60)
			btn.add_theme_font_override("font", FONT)
			btn.add_theme_font_size_override("font_size", 32)
			
			# Style the button to look like a bubble
			var style_normal = StyleBoxFlat.new()
			style_normal.bg_color = Color(1, 1, 1, 0.8)
			style_normal.border_color = Color(0.6, 0.6, 0.6, 0.5)
			style_normal.set_border_width_all(2)
			style_normal.set_corner_radius_all(30) # Circle/Bubble
			
			var style_hover = style_normal.duplicate()
			style_hover.bg_color = Color(0.95, 0.95, 0.95, 1.0)
			style_hover.border_color = Color(0.4, 0.6, 0.9, 0.8)
			
			btn.add_theme_stylebox_override("normal", style_normal)
			btn.add_theme_stylebox_override("hover", style_hover)
			btn.add_theme_stylebox_override("pressed", style_hover)
			btn.add_theme_stylebox_override("focus", style_normal) # Remove focus ring
			
			btn.add_theme_color_override("font_hover_color", Color(0, 0, 0))
			
			btn.pressed.connect(_on_option_selected.bind(opt_val, btn))
			options_container.add_child(btn)

	update_active_row()

func update_active_row():
	for i in range(sum_rows.size()):
		var row_data = sum_rows[i]
		if i == current_sum_index:
			row_data["placeholder"].set_state("active")
		elif i < current_sum_index:
			row_data["placeholder"].set_state("correct")
		else:
			row_data["placeholder"].set_state("inactive")

func _on_option_selected(value, btn):
	if current_sum_index >= sum_rows.size(): return
	
	var current_row = sum_rows[current_sum_index]
	var correct_answer = current_row["data"]["answer"]
	
	if value == correct_answer:
		# Correct
		current_row["placeholder"].set_state("correct")
		current_row["answer_label"].text = str(value)
		
		# Animate answer appearing
		var tween = create_tween()
		current_row["answer_label"].scale = Vector2(0.1, 0.1)
		current_row["answer_label"].pivot_offset = current_row["answer_label"].size / 2
		tween.tween_property(current_row["answer_label"], "scale", Vector2(1.2, 1.2), 0.1)
		tween.tween_property(current_row["answer_label"], "scale", Vector2(1.0, 1.0), 0.1)
		
		# Make the button disappear
		var btn_tween = create_tween()
		btn_tween.tween_property(btn, "modulate:a", 0.0, 0.2)
		btn_tween.tween_property(btn, "scale", Vector2(0.0, 0.0), 0.2)
		btn_tween.tween_callback(btn.hide)
		
		current_sum_index += 1
		update_active_row()
		
		if current_sum_index >= sum_rows.size():
			print("All done!")
			# Optional: Show a "Level Complete" message
	else:
		# Wrong
		current_row["placeholder"].set_state("wrong")
		
		# Shake animation
		var placeholder = current_row["placeholder"]
		var tween = create_tween()
		for i in range(5):
			var offset = 5.0 if i % 2 == 0 else -5.0
			tween.tween_property(placeholder, "visual_offset:x", offset, 0.05)
		tween.tween_property(placeholder, "visual_offset:x", 0.0, 0.05)
		
		# Return to active after delay
		var t2 = create_tween()
		t2.tween_interval(0.5)
		t2.tween_callback(func(): 
			if current_sum_index < sum_rows.size() and sum_rows[current_sum_index] == current_row:
				current_row["placeholder"].set_state("active")
		)
