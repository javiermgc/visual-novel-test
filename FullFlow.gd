extends Control

const SPRITE_SHEET = preload("res://lea 1.png")
const COLS = 3
const ROWS = 4

func _ready():
	$BackButton.pressed.connect(_on_back_pressed)
	_setup_animated_vignette()

func _setup_animated_vignette():
	var vignette = $CenterVignette
	
	# Create a container for the sprite to ensure it sits on top
	var container = Control.new()
	container.name = "SpriteContainer"
	# PanelContainer children expand to fill by default
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.add_child(container)
	
	var anim_sprite = AnimatedSprite2D.new()
	container.add_child(anim_sprite)
	
	# Setup frames
	var frames = SpriteFrames.new()
	frames.remove_animation("default") # Clean default
	frames.add_animation("default")
	frames.set_animation_loop("default", true)
	frames.set_animation_speed("default", 8.0) # 8 FPS feels right for 12 frames
	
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
	
	# Fit sprite inside the vignette (400x400)
	var vignette_size = vignette.custom_minimum_size
	var scale_factor = min(vignette_size.x / frame_width, vignette_size.y / frame_height)
	anim_sprite.scale = Vector2(scale_factor, scale_factor)
	
	# Center the sprite
	anim_sprite.position = vignette_size / 2.0

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")