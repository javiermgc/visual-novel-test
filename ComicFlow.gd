extends Control

const VIGNETTE_SCENE = preload("res://Vignette.tscn")

@onready var slide_container = $SlideContainer

var images = [
	"res://book.png",
	"res://studying.png",
	"res://looking-door.png",
	"res://mum-arived.png"
]

var current_index = 0
var current_vignette = null
var is_animating = false

func _ready():
	$BackButton.pressed.connect(_on_back_pressed)
	_setup_first_slide()

func _setup_first_slide():
	if images.is_empty(): return
	
	current_vignette = VIGNETTE_SCENE.instantiate()
	slide_container.add_child(current_vignette)
	
	# Center the vignette
	# Since anchors are 0.5/0.5 in the scene, setting position 
	# might be relative to top-left of parent. Let's rely on anchors.
	# But for animation, we might need to manipulate offsets or position.
	# The vignette scene uses anchors_preset = 8 (Center).
	
	_load_image_to_vignette(current_vignette, images[current_index])

func _gui_input(event):
	if is_animating: return
	
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance_slide()

func _advance_slide():
	current_index += 1
	if current_index >= images.size():
		get_tree().change_scene_to_file("res://MainMenu.tscn")
	else:
		_animate_to_next_slide()

func _animate_to_next_slide():
	is_animating = true
	
	var next_vignette = VIGNETTE_SCENE.instantiate()
	slide_container.add_child(next_vignette)
	_load_image_to_vignette(next_vignette, images[current_index])
	
	# Position next_vignette off-screen to the right
	# We get the screen width to determine the offset
	var screen_width = get_viewport_rect().size.x
	
	# We need to set the initial position of the NEW slide to be strictly to the right
	# and the OLD slide is currently at center.
	
	# Since Vignette uses anchors, we should animate the 'position' property or 'global_position'.
	# But anchors try to keep it centered. We might need to override this or use offsets.
	
	# Actually, easier way: 
	# Let's just animate the offsets.
	# Center position: (screen_width/2 - vignette_width/2, ...)
	
	var center_pos = current_vignette.position
	var slide_width = screen_width # Slide the full width of screen roughly
	
	# Setup next vignette start position and initial transparency
	next_vignette.position = center_pos + Vector2(slide_width, 0)
	next_vignette.modulate.a = 0.0
	
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	
	# Move current to left and fade out
	tween.tween_property(current_vignette, "position:x", center_pos.x - slide_width * 0.5, 0.8)
	tween.tween_property(current_vignette, "modulate:a", 0.0, 0.7)
	
	# Move next to center and fade in
	tween.tween_property(next_vignette, "position:x", center_pos.x, 0.8)
	tween.tween_property(next_vignette, "modulate:a", 1.0, 0.8)
	
	await tween.finished
	
	current_vignette.queue_free()
	current_vignette = next_vignette
	is_animating = false

func _load_image_to_vignette(vignette, path):
	var texture = load(path)
	if texture and vignette.has_method("set_texture"):
		vignette.set_texture(texture)
	else:
		print("Failed to load image or set texture: ", path)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")
