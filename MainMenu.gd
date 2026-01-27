extends Control

func _ready():
	$CenterContainer/VBoxContainer/ChatMechanicBtn.pressed.connect(_on_chat_mechanic_pressed)
	$CenterContainer/VBoxContainer/SumsMechanicBtn.pressed.connect(_on_sums_mechanic_pressed)

func _on_chat_mechanic_pressed():
	get_tree().change_scene_to_file("res://PuzzleLevel.tscn")

func _on_sums_mechanic_pressed():
	get_tree().change_scene_to_file("res://SumsPuzzle.tscn")
