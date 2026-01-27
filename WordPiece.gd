extends MarginContainer

signal drag_started
signal dragging(position)
signal drag_ended(position)

var is_dragging = false
var drag_offset = Vector2.ZERO
var word_text = "" : set = set_word_text

@onready var label = $Label
@onready var panel = $Panel

func _ready():
	custom_minimum_size = Vector2(100, 50)
	mouse_filter = Control.MOUSE_FILTER_STOP
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	label.text = word_text

func set_word_text(value):
	word_text = value
	if is_inside_tree():
		label.text = value

func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				start_dragging()
			elif is_dragging:
				stop_dragging()

func start_dragging():
	move_to_front()
	is_dragging = true
	drag_offset = get_global_mouse_position() - global_position
	z_index = 10 # Bring to front
	set_process(true)
	scale = Vector2(1.1, 1.1)
	drag_started.emit()

func stop_dragging():
	is_dragging = false
	z_index = 0
	set_process(false)
	scale = Vector2(1.0, 1.0)
	drag_ended.emit(global_position + size / 2.0)

func _process(_delta):
	if is_dragging:
		global_position = get_global_mouse_position() - drag_offset
		dragging.emit(global_position + size / 2.0)
