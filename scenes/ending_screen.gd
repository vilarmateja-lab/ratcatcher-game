extends CanvasLayer

@onready var background: ColorRect = $Background
@onready var title: Label = $Background/CenterContainer/VBoxContainer/Title
@onready var return_button: Button = $Background/CenterContainer/VBoxContainer/ReturnButton

var ending_started: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	visible = false

	background.color = Color.BLACK
	background.modulate.a = 0.0

	title.text = "TO BE CONTINUED"
	return_button.text = "Return to Main Menu"

	return_button.pressed.connect(_on_return_button_pressed)

func show_ending() -> void:
	if ending_started:
		return

	ending_started = true
	visible = true

	background.modulate.a = 0.0

	var tween := create_tween()

	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	tween.tween_property(
		background,
		"modulate:a",
		1.0,
		2.0
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_return_button_pressed() -> void:
	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
        "res://scenes/main_menu.tscn"
	)

	if result != OK:
		push_error("Could not load main_menu.tscn")
