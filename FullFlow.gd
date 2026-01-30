extends Control

const SPRITE_SHEET = preload("res://lea portrait spritesheet.png")
const COLS = 4
const ROWS = 3

@onready var sprite_container = $SpriteContainer
@onready var white_overlay = $WhiteOverlay
@onready var vignette_border = $VignetteBorder

func _ready():
	$BackButton.pressed.connect(_on_back_pressed)
	# Defer setup to ensure layout is ready (for size calculations)
	call_deferred("_setup_scene")
	get_tree().root.size_changed.connect(_on_resize)

func _setup_scene():
	_setup_sprite()
	_update_hole_rect()
	$DialogueText.start_typing("Mi nombre es Lea, tengo 12 años y vivo en Ucrania.")

func _on_resize():
	_update_hole_rect()

func _setup_sprite():
	var anim_sprite = AnimatedSprite2D.new()
	sprite_container.add_child(anim_sprite)
	
	# Setup frames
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
	
	# Apply boiling line shader
	var shader = load("res://BoilingLine.gdshader")
	var shader_material = ShaderMaterial.new()
	shader_material.shader = shader
	shader_material.set_shader_parameter("amount", 2.0)
	shader_material.set_shader_parameter("speed", 15.0)
	anim_sprite.material = shader_material

	# Scale and Center Sprite
	# We want the sprite to fill the vignette area effectively.
	var vignette_size = vignette_border.size
	var scale_factor = min(vignette_size.x / frame_width, vignette_size.y / frame_height) * 0.8
	anim_sprite.scale = Vector2(scale_factor, scale_factor)
	
	# Position in the center of the screen (since SpriteContainer is full rect)
	anim_sprite.position = get_viewport_rect().size / 2.0

func _update_hole_rect():
	# Calculate hole rect in UV coordinates (0-1)
	var screen_size = get_viewport_rect().size
	var rect = vignette_border.get_rect()
	
	var uv_x = rect.position.x / screen_size.x
	var uv_y = rect.position.y / screen_size.y
	var uv_w = rect.size.x / screen_size.x
	var uv_h = rect.size.y / screen_size.y
	
	# Pass to shader
	# Y-flip is not needed for CanvasItem UVs usually, (0,0) is top-left.
	var param = Vector4(uv_x, uv_y, uv_w, uv_h)
	(white_overlay.material as ShaderMaterial).set_shader_parameter("hole_rect", param)
	
	# Also re-center sprite if screen size changed
	if sprite_container.get_child_count() > 0:
		var sprite = sprite_container.get_child(0)
		sprite.position = screen_size / 2.0

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")
