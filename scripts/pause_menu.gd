extends CanvasLayer

@export_file("*.tscn") var main_menu_scene_path: String = "res://scenes/main_menu.tscn"
@onready var ui: Control = $UI
@onready var resume_button: Button = $UI/CenterContainer/PanelContainer/VBoxContainer/ResumeButton
@onready var save_button: Button = $UI/CenterContainer/PanelContainer/VBoxContainer/SaveGameButton
@onready var main_menu_button: Button = $UI/CenterContainer/PanelContainer/VBoxContainer/MainMenuButton
@onready var quit_button: Button = $UI/CenterContainer/PanelContainer/VBoxContainer/QuitButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	ui.hide()

	resume_button.pressed.connect(_on_resume_pressed)
	save_button.pressed.connect(_on_save_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if ui.visible:
			_resume_game()
		else:
			_pause_game()

		get_viewport().set_input_as_handled()

func _pause_game() -> void:
	ui.show()
	get_tree().paused = true

func _resume_game() -> void:
	get_tree().paused = false
	ui.hide()

func _on_resume_pressed() -> void:
	_resume_game()

func _on_save_pressed() -> void:
	_show_message(
        "Save Game function is coming in a future update."
	)

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	ui.hide()

	var error := get_tree().change_scene_to_file(
		main_menu_scene_path
	)

	if error != OK:
		push_error("Could not open Main Menu: " + str(error))

func _on_quit_pressed() -> void:
	get_tree().quit()

func _show_message(message: String) -> void:
	var dialog := AcceptDialog.new()

	dialog.title = "Ratcatcher"
	dialog.dialog_text = message

	ui.add_child(dialog)

	dialog.confirmed.connect(dialog.queue_free)
	dialog.popup_centered()
