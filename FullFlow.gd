extends Control

const SPRITE_SHEET = preload("res://lea portrait spritesheet.png")
const COLS = 4
const ROWS = 3

@onready var sprite_container = $SpriteContainer
@onready var white_overlay = $WhiteOverlay
@onready var vignette_border = $VignetteBorder
@onready var dialogue_text = $DialogueText

var can_advance = false
var next_vignette_border: Panel = null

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
	
	# Create next vignette border
	next_vignette_border = vignette_border.duplicate()
	add_child(next_vignette_border)
	# Position off-screen right
	var screen_size = get_viewport_rect().size
	next_vignette_border.position = Vector2(screen_size.x + 50, (screen_size.y - next_vignette_border.size.y) / 2.0)
	
	# Calculate target positions
	var current_start_x = vignette_border.position.x
	var current_end_x = -vignette_border.size.x - 50
	var next_end_x = (screen_size.x - next_vignette_border.size.x) / 2.0
	
	# Animate borders
	tween.tween_property(vignette_border, "position:x", current_end_x, 1.5)
	tween.tween_property(next_vignette_border, "position:x", next_end_x, 1.5)
	
	# Animate sprite container with the current vignette
	# Sprite is centered, so we move it relative to the vignette movement
	var sprite_move_dist = current_end_x - current_start_x
	var sprite_start_pos = sprite_container.position
	tween.tween_property(sprite_container, "position:x", sprite_start_pos.x + sprite_move_dist, 1.5)
	
	# Update shader every frame during tween
	# We use a dummy property or method call
	tween.tween_method(_update_shader_rects_during_tween, 0.0, 1.0, 1.5)
	
	await tween.finished
	
	# Cleanup
	vignette_border.queue_free()
	vignette_border = next_vignette_border
	next_vignette_border = null
	
	# Reset shader to use only hole 1 (which is now the new border)
	# The update function handles this naturally if we update references
	_update_shader_rects()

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
	
	anim_sprite.position = get_viewport_rect().size / 2.0

func _update_shader_rects_during_tween(_val):
	_update_shader_rects()

func _update_shader_rects():
	var screen_size = get_viewport_rect().size
	var mat = white_overlay.material as ShaderMaterial
	
	# Update hole 1 (Current)
	if is_instance_valid(vignette_border):
		var rect = vignette_border.get_rect()
		var param = Vector4(
			rect.position.x / screen_size.x,
			rect.position.y / screen_size.y,
			rect.size.x / screen_size.x,
			rect.size.y / screen_size.y
		)
		mat.set_shader_parameter("hole_rect1", param)
	else:
		mat.set_shader_parameter("hole_rect1", Vector4(0,0,0,0))
		
	# Update hole 2 (Next)
	if is_instance_valid(next_vignette_border):
		var rect = next_vignette_border.get_rect()
		var param = Vector4(
			rect.position.x / screen_size.x,
			rect.position.y / screen_size.y,
			rect.size.x / screen_size.x,
			rect.size.y / screen_size.y
		)
		mat.set_shader_parameter("hole_rect2", param)
	else:
		mat.set_shader_parameter("hole_rect2", Vector4(0,0,0,0))

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")