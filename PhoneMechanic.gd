extends Control

func _ready():
	$MarginContainer/BackBtn.pressed.connect(_on_back_pressed)
	start_phone_shake()

func start_phone_shake():
	var phone = $CenterContainer/Phone
	var tween = create_tween().set_loops()
	tween.tween_property(phone, "rotation_degrees", 5.0, 0.05).from(0.0)
	tween.tween_property(phone, "rotation_degrees", -5.0, 0.05)
	tween.tween_property(phone, "rotation_degrees", 5.0, 0.05)
	tween.tween_property(phone, "rotation_degrees", -5.0, 0.05)
	tween.tween_property(phone, "rotation_degrees", 0.0, 0.05)
	tween.tween_interval(2.0)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")