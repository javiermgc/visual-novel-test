extends Control

const WordPieceScene = preload("res://WordPiece.tscn")

var sentence = "I wish you were here"
var words = []
var slots = []
var word_pieces = []

@onready var slots_container = $SlotsContainer
@onready var pieces_container = $PiecesContainer
@onready var message_label = $MessageLabel

func _ready():
	words = Array(sentence.split(" "))
	setup_puzzle()

func setup_puzzle():
	# Clear existing
	for child in slots_container.get_children(): child.queue_free()
	for child in pieces_container.get_children(): child.queue_free()
	
	slots.clear()
	word_pieces.clear()
	
	# Create slots
	for i in range(words.size()):
		var slot = Control.new()
		slot.custom_minimum_size = Vector2(100, 50)
		slots_container.add_child(slot)
		
		# Add a visual outline for the slot
		var panel = Panel.new()
		var style = StyleBoxFlat.new()
		style.draw_center = false
		style.border_width_left = 2
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
		style.border_color = Color(0.8, 0.8, 0.8, 0.5)
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_right = 8
		style.corner_radius_bottom_left = 8
		panel.add_theme_stylebox_override("panel", style)
		panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		slot.add_child(panel)
		
		slots.append(slot)
	
	# Create pieces
	var shuffled_words = words.duplicate()
	shuffled_words.shuffle()
	
	for word in shuffled_words:
		var piece = WordPieceScene.instantiate()
		piece.word_text = word
		pieces_container.add_child(piece)
		word_pieces.append(piece)
		
		# Scatter piece
		var screen_size = get_viewport_rect().size
		piece.global_position = Vector2(
			randf_range(50, screen_size.x - 150),
			randf_range(screen_size.y * 0.6, screen_size.y - 100)
		)
		
		piece.drag_ended.connect(_on_piece_dropped.bind(piece))

func _on_piece_dropped(drop_pos, piece):
	var closest_slot = null
	var min_dist = 60.0 # Snap threshold
	
	for slot in slots:
		var slot_center = slot.global_position + slot.size / 2.0
		var dist = drop_pos.distance_to(slot_center)
		if dist < min_dist:
			# Check if slot is already occupied by ANOTHER piece
			var occupied = false
			for other in word_pieces:
				if other != piece and other.global_position.distance_to(slot.global_position) < 5:
					occupied = true
					break
			
			if not occupied:
				closest_slot = slot
				min_dist = dist
	
	if closest_slot:
		piece.global_position = closest_slot.global_position
	
	check_win_condition()

func check_win_condition():
	var all_correct = true
	for i in range(words.size()):
		var slot = slots[i]
		var target_word = words[i]
		
		var piece_in_slot = null
		for piece in word_pieces:
			if piece.global_position.distance_to(slot.global_position) < 5:
				piece_in_slot = piece
				break
		
		if not piece_in_slot or piece_in_slot.word_text != target_word:
			all_correct = false
			break
	
	if all_correct:
		message_label.text = "Message Sent."
		message_label.modulate = Color.GREEN
		# Optional: disable further dragging
		for piece in word_pieces:
			piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		message_label.text = ""
