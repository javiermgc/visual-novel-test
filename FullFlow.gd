extends Control

const SPRITE_SHEET = preload("res://lea portrait spritesheet.png")
const WALKING_SPRITE = preload("res://lea walking.png")
const STEP_BUTTONS_SHEET = preload("res://step button spritesheet.png")
const WRITING_SPRITE = preload("res://lea writting spritesheet.png")
const COLS = 4
const ROWS = 3
const FONT = preload("res://IndieFlower-Regular.ttf")

@onready var sprite_container = $SpriteContainer
@onready var white_overlay = $WhiteOverlay
@onready var vignette_border = $VignetteBorder
@onready var dialogue_text = $DialogueText

var can_advance = false
var next_vignette_border: Panel = null
var next_sprite_container: Control = null
var next_buttons_container: Control = null

# Controllers
var walking_controller: Node
var sums_controller: Node

func _ready():
	$BackButton.pressed.connect(_on_back_pressed)
	dialogue_text.typing_finished.connect(_on_typing_finished)
	
	# Initial shader state
	(white_overlay.material as ShaderMaterial).set_shader_parameter("hole_rect2", Vector4(0,0,0,0))
	
	# Defer setup to ensure layout is ready
	call_deferred("_setup_scene")
	get_tree().root.size_changed.connect(_on_resize)

func _setup_scene():
	_setup_sprite()
	_update_shader_rects()
	dialogue_text.start_typing("Mi nombre es Lea, tengo 12 años y vivo en Ucrania.")

func _on_resize():
	_update_shader_rects()

func _on_typing_finished():
	can_advance = true

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if can_advance:
			_advance_slide()

func _advance_slide():
	can_advance = false
	
	# Fade out text
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(dialogue_text, "modulate:a", 0.0, 0.5)
	
	var screen_size = get_viewport_rect().size
	
	# Create next vignette border
	next_vignette_border = vignette_border.duplicate()
	add_child(next_vignette_border)
	
	# Make it wider
	next_vignette_border.size.x *= 2.0
	
	# Position off-screen right, higher up
	var target_y = (screen_size.y - next_vignette_border.size.y) / 2.0 - 100
	next_vignette_border.position = Vector2(screen_size.x + 50, target_y)
	
	# Create next sprite container
	next_sprite_container = Control.new()
	next_sprite_container.name = "NextSpriteContainer"
	add_child(next_sprite_container)
	move_child(next_sprite_container, 1) # Behind overlay
	next_sprite_container.position = next_vignette_border.position
	
	# Setup walking sprite
	var walking_sprite = Sprite2D.new()
	walking_sprite.texture = WALKING_SPRITE
	next_sprite_container.add_child(walking_sprite)
	
	# Apply boiling line shader
	var shader = load("res://BoilingLine.gdshader")
	var shader_material = ShaderMaterial.new()
	shader_material.shader = shader
	shader_material.set_shader_parameter("amount", 2.0)
	shader_material.set_shader_parameter("speed", 15.0)
	walking_sprite.material = shader_material
	
	# Scale and Position leftmost and bottom
	var scale_factor = (next_vignette_border.size.y / walking_sprite.texture.get_height()) * 0.9
	walking_sprite.scale = Vector2(scale_factor, scale_factor)
	walking_sprite.position = Vector2(
		(walking_sprite.texture.get_width() * scale_factor) / 2.0 + 20, # 20px margin
		next_vignette_border.size.y - (walking_sprite.texture.get_height() * scale_factor) / 2.0
	)
	
	# --- Create Buttons Container ---
	next_buttons_container = HBoxContainer.new()
	next_buttons_container.name = "StepButtons"
	next_buttons_container.add_theme_constant_override("separation", 50)
	add_child(next_buttons_container)
	
	var btn_size = 150
	
	# Helper to create button texture
	var create_btn_tex = func(row, col):
		var atlas = AtlasTexture.new()
		atlas.atlas = STEP_BUTTONS_SHEET
		atlas.region = Rect2(col * 1080, row * 1080, 1080, 1080)
		return atlas
	
	# Left Button
	var left_btn = TextureButton.new()
	left_btn.texture_normal = create_btn_tex.call(1, 0)
	left_btn.texture_pressed = create_btn_tex.call(1, 1)
	left_btn.ignore_texture_size = true
	left_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	left_btn.custom_minimum_size = Vector2(btn_size, btn_size)
	next_buttons_container.add_child(left_btn)
	
	# Right Button
	var right_btn = TextureButton.new()
	right_btn.texture_normal = create_btn_tex.call(0, 0)
	right_btn.texture_pressed = create_btn_tex.call(0, 1)
	right_btn.ignore_texture_size = true
	right_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	right_btn.custom_minimum_size = Vector2(btn_size, btn_size)
	next_buttons_container.add_child(right_btn)
	
	# Set start position of buttons
	var buttons_width = 350
	next_buttons_container.position = Vector2(
		next_vignette_border.position.x + (next_vignette_border.size.x - buttons_width) / 2.0,
		target_y + next_vignette_border.size.y + 40
	)
	
	# --- Animation Targets ---
	var current_start_x = vignette_border.position.x
	var current_end_x = -vignette_border.size.x - 50
	var next_end_x = (screen_size.x - next_vignette_border.size.x) / 2.0
	
	var buttons_end_x = next_end_x + (next_vignette_border.size.x - buttons_width) / 2.0
	
	# Move existing vignette higher up too for consistency during slide
	tween.tween_property(vignette_border, "position:y", target_y, 0.3)
	tween.tween_property(sprite_container, "position:y", target_y, 0.3)
	
	# Animate borders
	tween.tween_property(vignette_border, "position:x", current_end_x, 1.5)
	tween.tween_property(next_vignette_border, "position:x", next_end_x, 1.5)
	
	# Animate sprites
	var current_sprite_dist = current_end_x - current_start_x
	tween.tween_property(sprite_container, "position:x", sprite_container.position.x + current_sprite_dist, 1.5)
	tween.tween_property(next_sprite_container, "position:x", next_end_x, 1.5)
	
	# Animate buttons
	tween.tween_property(next_buttons_container, "position:x", buttons_end_x, 1.5)
	tween.tween_property(next_buttons_container, "position:y", target_y + next_vignette_border.size.y + 40, 1.5)
	
	# Update shader every frame during tween
	tween.tween_method(_update_shader_rects_during_tween, 0.0, 1.0, 1.5)
	
	await tween.finished
	
	# Cleanup
	vignette_border.queue_free()
	sprite_container.queue_free()
	
	vignette_border = next_vignette_border
	sprite_container = next_sprite_container
	
	next_vignette_border = null
	next_sprite_container = null
	
	_update_shader_rects()
	
	# Initialize Walking Controller
	walking_controller = load("res://WalkingController.gd").new()
	add_child(walking_controller)
	walking_controller.walk_finished.connect(_end_slide)
	
	# Calculate limit: vignette width - 50
	var limit = vignette_border.size.x - 50
	walking_controller.start(walking_sprite, next_buttons_container, limit)

func _end_slide():
	# Wait a bit then slide everything left
	await get_tree().create_timer(0.5).timeout
	
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	
	var end_x = -vignette_border.size.x - 50
	var sprite_dist = end_x - vignette_border.position.x
	
	tween.tween_property(vignette_border, "position:x", end_x, 1.5)
	tween.tween_property(sprite_container, "position:x", sprite_container.position.x + sprite_dist, 1.5)
	
	if is_instance_valid(next_buttons_container):
		var buttons_end_x = end_x + (vignette_border.size.x - next_buttons_container.size.x) / 2.0
		tween.tween_property(next_buttons_container, "position:x", buttons_end_x, 1.5)
	
	tween.tween_method(_update_shader_rects_during_tween, 0.0, 1.0, 1.5)
	
	await tween.finished
	
	vignette_border.queue_free()
	sprite_container.queue_free()
	if is_instance_valid(next_buttons_container):
		next_buttons_container.queue_free()
	if is_instance_valid(walking_controller):
		walking_controller.queue_free()
	
	_update_shader_rects()
	
	# Setup Writing Sprite
	_setup_writing_sprite()
	
	# Slight delay before sums appear
	await get_tree().create_timer(0.5).timeout
	
	# Initialize Sums Controller
	sums_controller = load("res://SumsController.gd").new()
	add_child(sums_controller)
	sums_controller.setup(self, get_viewport_rect().size)
	sums_controller.sums_finished.connect(_on_sums_finished)

func _on_sums_finished():
	var tween = create_tween().set_parallel(true)
	
	# Fade out Writing Container
	var writing = get_node_or_null("WritingContainer")
	if writing:
		tween.tween_property(writing, "modulate:a", 0.0, 1.0)
	
	# Fade out Sums
	if is_instance_valid(sums_controller):
		var sums_root = sums_controller.get("sums_root")
		if sums_root:
			tween.tween_property(sums_root, "modulate:a", 0.0, 1.0)
	
	await tween.finished
	
	if writing: writing.queue_free()
	if is_instance_valid(sums_controller): sums_controller.queue_free()
	
	# Show "Gracias por jugar la demo"
	var label = Label.new()
	label.text = "Gracias por jugar la demo"
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.modulate.a = 0.0
	add_child(label)
	
	var t2 = create_tween()
	t2.tween_property(label, "modulate:a", 1.0, 1.0)

func _setup_writing_sprite():
	var screen_size = get_viewport_rect().size
	
	var writing_container = Control.new()
	writing_container.name = "WritingContainer"
	add_child(writing_container)
	# Place on top of everything
	move_child(writing_container, get_child_count() - 1) 
	writing_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	writing_container.modulate.a = 0.0 # Start invisible
	
	var anim_sprite = AnimatedSprite2D.new()
	writing_container.add_child(anim_sprite)
	
	var frames = SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("default")
	frames.set_animation_loop("default", true)
	frames.set_animation_speed("default", 8.0)
	
	var texture = WRITING_SPRITE
	var frame_width = texture.get_width() / 4
	var frame_height = texture.get_height() / 3
	
	for y in range(3):
		for x in range(4):
			var atlas_tex = AtlasTexture.new()
			atlas_tex.atlas = texture
			atlas_tex.region = Rect2(x * frame_width, y * frame_height, frame_width, frame_height)
			frames.add_frame("default", atlas_tex)
			
	anim_sprite.sprite_frames = frames
	anim_sprite.play("default")
	
	var shader = load("res://BoilingLine.gdshader")
	var shader_material = ShaderMaterial.new()
	shader_material.shader = shader
	shader_material.set_shader_parameter("amount", 2.0)
	shader_material.set_shader_parameter("speed", 15.0)
	anim_sprite.material = shader_material

	var scale_factor = 400.0 / frame_height
	anim_sprite.scale = Vector2(scale_factor, scale_factor)
	anim_sprite.position = Vector2(screen_size.x / 2.0, screen_size.y / 2.0 - 100)
	
	var tween = create_tween()
	tween.tween_property(writing_container, "modulate:a", 1.0, 1.0)

func _setup_sprite():
	var anim_sprite = AnimatedSprite2D.new()
	sprite_container.add_child(anim_sprite)
	
	var frames = SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("default")
	frames.set_animation_loop("default", true)
	frames.set_animation_speed("default", 8.0)
	
	var texture = SPRITE_SHEET
	var frame_width = texture.get_width() / COLS
	var frame_height = texture.get_height() / ROWS
	
	for y in range(ROWS):
		for x in range(COLS):
			var atlas_tex = AtlasTexture.new()
			atlas_tex.atlas = texture
			atlas_tex.region = Rect2(x * frame_width, y * frame_height, frame_width, frame_height)
			frames.add_frame("default", atlas_tex)
			
	anim_sprite.sprite_frames = frames
	anim_sprite.play("default")
	
	var shader = load("res://BoilingLine.gdshader")
	var shader_material = ShaderMaterial.new()
	shader_material.shader = shader
	shader_material.set_shader_parameter("amount", 2.0)
	shader_material.set_shader_parameter("speed", 15.0)
	anim_sprite.material = shader_material

	var vignette_size = vignette_border.size
	var scale_factor = min(vignette_size.x / frame_width, vignette_size.y / frame_height) * 0.8
	anim_sprite.scale = Vector2(scale_factor, scale_factor)
	
	anim_sprite.position = vignette_size / 2.0
	sprite_container.position = vignette_border.position
	sprite_container.size = vignette_border.size

func _update_shader_rects_during_tween(_val):
	_update_shader_rects()

func _update_shader_rects():
	var screen_size = get_viewport_rect().size
	var mat = white_overlay.material as ShaderMaterial
	
	if is_instance_valid(vignette_border):
		var rect = vignette_border.get_rect()
		var param = Vector4(rect.position.x / screen_size.x, rect.position.y / screen_size.y, rect.size.x / screen_size.x, rect.size.y / screen_size.y)
		mat.set_shader_parameter("hole_rect1", param)
	else:
		mat.set_shader_parameter("hole_rect1", Vector4(0,0,0,0))
		
	if is_instance_valid(next_vignette_border):
		var rect = next_vignette_border.get_rect()
		var param = Vector4(rect.position.x / screen_size.x, rect.position.y / screen_size.y, rect.size.x / screen_size.x, rect.size.y / screen_size.y)
		mat.set_shader_parameter("hole_rect2", param)
	else:
		mat.set_shader_parameter("hole_rect2", Vector4(0,0,0,0))

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")