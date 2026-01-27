extends Control

const WordPieceScene = preload("res://WordPiece.tscn")

var dialogue_sequence = []
var current_step_index = -1
var current_sentence = ""

var words = []
var slots = []
var word_pieces = []
var puzzle_complete = false

@onready var slots_container = $SlotsContainer
@onready var pieces_container = $PiecesContainer
@onready var message_label = $MessageLabel
@onready var chat_ui = $ChatUI

func _ready():
	$BackButton.pressed.connect(_on_back_pressed)
	load_dialogue()
	next_step()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")

func load_dialogue():
	if FileAccess.file_exists("res://dialogue.json"):
		var file = FileAccess.open("res://dialogue.json", FileAccess.READ)
		var json = JSON.new()
		var error = json.parse(file.get_as_text())
		if error == OK:
			dialogue_sequence = json.data
		else:
			push_error("JSON Parse Error: " + json.get_error_message())
	else:
		push_error("dialogue.json not found")

func next_step():
	current_step_index += 1
	if current_step_index >= dialogue_sequence.size():
		print("Dialogue finished")
		return

	var step = dialogue_sequence[current_step_index]
	
	if step["type"] == "received":
		# Add a small natural delay before showing received message
		var delay = 1.0 if current_step_index > 0 else 0.5
		await get_tree().create_timer(delay).timeout
		
		# Show typing indicator
		chat_ui.show_typing()
		
		# Wait for "typing" duration (randomized slightly for realism)
		var typing_duration = randf_range(1.5, 2.5)
		await get_tree().create_timer(typing_duration).timeout
		
		chat_ui.hide_typing()
		chat_ui.add_received_message(step["text"])
		
		# Wait a bit before proceeding to the next event (reading time)
		await get_tree().create_timer(1.5).timeout 
		next_step()
		
	elif step["type"] == "puzzle":
		setup_puzzle(step["text"])

func setup_puzzle(text):
	current_sentence = text
	words = Array(current_sentence.split(" "))
	message_label.text = ""
	puzzle_complete = false
	
	# Reset visibility (in case it was faded out)
	slots_container.modulate.a = 1.0
	pieces_container.modulate.a = 1.0
	message_label.modulate.a = 1.0
	
	# Clear existing
	for child in slots_container.get_children(): child.queue_free()
	for child in pieces_container.get_children(): child.queue_free()
	
	slots.clear()
	word_pieces.clear()
	
	# Create slots
	for i in range(words.size()):
		var slot = Control.new()
		slot.set_script(load("res://WordSlot.gd"))
		slot.custom_minimum_size = Vector2(100, 50)
		slots_container.add_child(slot)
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
			randf_range(screen_size.y * 0.8, screen_size.y - 100)
		)
		
		piece.rotation = 0
		
		piece.dragging.connect(_on_piece_dragging.bind(piece))
		piece.drag_ended.connect(_on_piece_dropped.bind(piece))

func _on_piece_dragging(drop_pos, piece):
	var closest_slot = get_closest_available_slot(drop_pos, piece)
	
	for slot in slots:
		slot.is_highlighted = (slot == closest_slot)

func _on_piece_dropped(drop_pos, piece):
	# Clear all highlights
	for slot in slots:
		slot.is_highlighted = false
		
	var closest_slot = get_closest_available_slot(drop_pos, piece)
	
	if closest_slot:
		piece.global_position = closest_slot.global_position
	
	check_win_condition()

func get_closest_available_slot(pos, piece):
	var closest_slot = null
	var min_dist = 60.0 # Snap threshold
	
	for slot in slots:
		var slot_center = slot.global_position + slot.size / 2.0
		var dist = pos.distance_to(slot_center)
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
	return closest_slot

func check_win_condition():
	if puzzle_complete: return
	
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
		puzzle_complete = true
		message_label.text = "Message Sent."
		message_label.modulate = Color.GREEN
		chat_ui.add_sent_message(current_sentence)
		
		# Animation Sequence: Gentle Heartbeat (Lub-Dub) -> Fade Out
		var tween = create_tween()
		
		# 1. "Lub" (Small, quick expand)
		tween.set_parallel(true)
		for piece in word_pieces:
			tween.tween_property(piece, "scale", Vector2(1.05, 1.05), 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			
		# 2. Relax slightly
		tween.chain().set_parallel(true)
		for piece in word_pieces:
			tween.tween_property(piece, "scale", Vector2(1.02, 1.02), 0.1)
			
		# 3. "Dub" (Larger, smoother expand)
		tween.chain().set_parallel(true)
		for piece in word_pieces:
			tween.tween_property(piece, "scale", Vector2(1.12, 1.12), 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			
		# 4. Return to normal (Slow exhale)
		tween.chain().set_parallel(true)
		for piece in word_pieces:
			tween.tween_property(piece, "scale", Vector2(1.0, 1.0), 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			
		# 5. Fade Out
		tween.chain().set_parallel(true)
		tween.tween_property(slots_container, "modulate:a", 0.0, 1.5) # Slower fade
		tween.tween_property(pieces_container, "modulate:a", 0.0, 1.5)
		tween.tween_property(message_label, "modulate:a", 0.0, 1.5).set_delay(1.5)
		
		# Optional: disable further dragging
		for piece in word_pieces:
			piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
			
		tween.finished.connect(next_step)
	else:
		message_label.text = ""
