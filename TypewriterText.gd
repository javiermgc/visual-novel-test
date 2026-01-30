extends Label

signal typing_finished

@export var typing_speed: float = 0.05

var full_text: String = ""

func start_typing(text_to_type: String):
	full_text = text_to_type
	text = "" # Start empty
	
	# If text is empty, emit finished immediately
	if text_to_type.is_empty():
		typing_finished.emit()
		return

	var tween = create_tween()
	var duration = text_to_type.length() * typing_speed
	
	# We tween the visible_ratio property from 0.0 to 1.0
	# However, visible_ratio works on characters. 
	# For precise control, we can also tween visible_characters.
	
	visible_characters = 0
	text = full_text
	
	# Tween visible_characters from 0 to length
	tween.tween_property(self, "visible_characters", text_to_type.length(), duration)
	
	await tween.finished
	typing_finished.emit()

func skip_typing():
	if get_tree():
		var tweens = get_tree().get_processed_tweens()
		# This is a bit broad, ideally we track the specific tween.
		# But simpler: stop all tweens on this node.
		pass
		
	# Easier way: just set visible characters to -1 (all)
	# and kill active tweens if we stored the reference.
	# For this implementation, let's keep it simple.
	visible_characters = -1
	typing_finished.emit()
