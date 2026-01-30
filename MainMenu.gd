extends Control

func _ready():
	$CenterContainer/VBoxContainer/ChatMechanicBtn.pressed.connect(_on_chat_mechanic_pressed)
	$CenterContainer/VBoxContainer/SumsMechanicBtn.pressed.connect(_on_sums_mechanic_pressed)
	$CenterContainer/VBoxContainer/PhoneMechanicBtn.pressed.connect(_on_phone_mechanic_pressed)
	$CenterContainer/VBoxContainer/ExampleFlowBtn.pressed.connect(_on_example_flow_pressed)
	$CenterContainer/VBoxContainer/FullFlowBtn.pressed.connect(_on_full_flow_pressed)

func _on_chat_mechanic_pressed():
	get_tree().change_scene_to_file("res://PuzzleLevel.tscn")

func _on_sums_mechanic_pressed():
	get_tree().change_scene_to_file("res://SumsPuzzle.tscn")

func _on_phone_mechanic_pressed():
	get_tree().change_scene_to_file("res://PhoneMechanic.tscn")

func _on_example_flow_pressed():
	get_tree().change_scene_to_file("res://ComicFlow.tscn")

func _on_full_flow_pressed():
	get_tree().change_scene_to_file("res://FullFlow.tscn")