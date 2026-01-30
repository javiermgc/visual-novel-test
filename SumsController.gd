extends Node

signal sums_finished

const SumPlaceholder = preload("res://SumPlaceholder.gd")
const FONT = preload("res://IndieFlower-Regular.ttf")

var sums_root: Control
var sums_list: VBoxContainer
var options_list: HBoxContainer

var current_sum_index = 0
var sum_rows = []
var sum_data = [
	{ "expression": "12 + 15", "answer": 27 },
	{ "expression": "10 + 20", "answer": 30 },
	{ "expression": "5 + 5", "answer": 10 },
	{ "expression": "100 - 50", "answer": 50 }
]
var option_values = [27, 30, 25, 18, 10, 50, 40, 5]

func setup(parent: Control, screen_size: Vector2):
	sums_root = Control.new()
	sums_root.name = "SumsRoot"
	sums_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sums_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(sums_root)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 30)
	sums_root.add_child(vbox)
	
	vbox.custom_minimum_size = Vector2(screen_size.x, 200)
	vbox.position = Vector2(0, screen_size.y / 2.0 + 150)
	
	sums_list = VBoxContainer.new()
	sums_list.alignment = BoxContainer.ALIGNMENT_CENTER
	sums_list.add_theme_constant_override("separation", 20)
	vbox.add_child(sums_list)
	
	options_list = HBoxContainer.new()
	options_list.alignment = BoxContainer.ALIGNMENT_CENTER
	options_list.add_theme_constant_override("separation", 20)
	vbox.add_child(options_list)
	
	_populate_sums()

func _populate_sums():
	sum_rows.clear()
	current_sum_index = 0
	
	for i in range(sum_data.size()):
		var sum_info = sum_data[i]
		var row = HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 15)
		
		if i > 0:
			row.modulate.a = 0.0
			row.hide()
		
		var label = Label.new()
		label.text = sum_info["expression"] + " ="
		label.add_theme_font_override("font", FONT)
		label.add_theme_font_size_override("font_size", 48)
		label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
		row.add_child(label)
		
		var p_container = CenterContainer.new()
		p_container.custom_minimum_size = Vector2(60, 60)
		
		var placeholder = SumPlaceholder.new()
		placeholder.custom_minimum_size = Vector2(60, 60)
		placeholder.set_state("inactive")
		
		var ans_label = Label.new()
		ans_label.text = ""
		ans_label.add_theme_font_override("font", FONT)
		ans_label.add_theme_font_size_override("font_size", 48)
		ans_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
		
		p_container.add_child(placeholder)
		p_container.add_child(ans_label)
		
		row.add_child(p_container)
		sums_list.add_child(row)
		
		sum_rows.append({
			"expression_label": label,
			"placeholder": placeholder,
			"answer_label": ans_label,
			"data": sum_info,
			"row_node": row
		})
	
	# Options
	for opt_val in option_values:
		var btn = Button.new()
		btn.text = str(opt_val)
		btn.custom_minimum_size = Vector2(60, 60)
		btn.add_theme_font_override("font", FONT)
		btn.add_theme_font_size_override("font_size", 32)
		
		var style_normal = StyleBoxFlat.new()
		style_normal.bg_color = Color(1, 1, 1, 0.8)
		style_normal.border_color = Color(0.6, 0.6, 0.6, 0.5)
		style_normal.set_border_width_all(2)
		style_normal.set_corner_radius_all(30)
		
		var style_hover = style_normal.duplicate()
		style_hover.bg_color = Color(0.95, 0.95, 0.95, 1.0)
		style_hover.border_color = Color(0.4, 0.6, 0.9, 0.8)
		
		btn.add_theme_stylebox_override("normal", style_normal)
		btn.add_theme_stylebox_override("hover", style_hover)
		btn.add_theme_stylebox_override("pressed", style_hover)
		btn.add_theme_stylebox_override("focus", style_normal)
		btn.add_theme_color_override("font_hover_color", Color(0, 0, 0))
		btn.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
		
		btn.pressed.connect(_on_option_selected.bind(opt_val, btn))
		options_list.add_child(btn)

	_update_active_row()

func _update_active_row():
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
		current_row["placeholder"].set_state("correct")
		current_row["answer_label"].text = str(value)
		
		var tween = create_tween()
		current_row["answer_label"].scale = Vector2(0.1, 0.1)
		current_row["answer_label"].pivot_offset = current_row["answer_label"].size / 2
		tween.tween_property(current_row["answer_label"], "scale", Vector2(1.2, 1.2), 0.1)
		tween.tween_property(current_row["answer_label"], "scale", Vector2(1.0, 1.0), 0.1)
		
		# Fade out current row
		var out_tween = create_tween()
		out_tween.tween_property(current_row["row_node"], "modulate:a", 0.0, 0.5)
		out_tween.tween_callback(current_row["row_node"].hide)
		
		var btn_tween = create_tween()
		btn_tween.tween_property(btn, "modulate:a", 0.0, 0.2)
		btn_tween.tween_property(btn, "scale", Vector2(0.0, 0.0), 0.2)
		btn_tween.tween_callback(btn.hide)
		
		await out_tween.finished
		
		current_sum_index += 1
		_update_active_row()
		
		if current_sum_index < sum_rows.size():
			var next_row = sum_rows[current_sum_index]
			next_row["row_node"].show()
			var in_tween = create_tween()
			in_tween.tween_property(next_row["row_node"], "modulate:a", 1.0, 0.5)
		else:
			sums_finished.emit()
	else:
		current_row["placeholder"].set_state("wrong")
		
		var placeholder = current_row["placeholder"]
		var tween = create_tween()
		for i in range(5):
			var offset = 5.0 if i % 2 == 0 else -5.0
			tween.tween_property(placeholder, "visual_offset:x", offset, 0.05)
		tween.tween_property(placeholder, "visual_offset:x", 0.0, 0.05)
		
		var t2 = create_tween()
		t2.tween_interval(0.5)
		t2.tween_callback(func(): 
			if current_sum_index < sum_rows.size() and sum_rows[current_sum_index] == current_row:
				current_row["placeholder"].set_state("active")
		)
