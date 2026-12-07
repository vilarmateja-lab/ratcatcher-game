extends Control

@export_file("*.tscn") var new_game_scene_path: String = "res://scenes/world01.tscn"

const MENU_WIDTH: float = 1280.0
const MENU_HEIGHT: float = 720.0

@onready var background: TextureRect = $Background

func _ready() -> void:
	_setup_background()
	_create_menu_buttons()

func _setup_background() -> void:
	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _create_menu_buttons() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var scale_x: float = viewport_size.x / MENU_WIDTH
	var scale_y: float = viewport_size.y / MENU_HEIGHT

	_create_invisible_button(
		"NewGameButton",
		Rect2(214, 290, 363, 74),
		_on_new_game_pressed,
		scale_x,
		scale_y
	)

	_create_invisible_button(
		"LoadGameButton",
		Rect2(214, 382, 363, 74),
		_on_load_game_pressed,
		scale_x,
		scale_y
	)

	_create_invisible_button(
		"QuitButton",
		Rect2(214, 477, 363, 74),
		_on_quit_pressed,
		scale_x,
		scale_y
	)

func _create_invisible_button(
	button_name: String,
	rect: Rect2,
	callback: Callable,
	scale_x: float,
	scale_y: float
) -> void:

	var button := Button.new()

	button.name = button_name
	button.text = ""
	button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	button.position = Vector2(
		rect.position.x * scale_x,
		rect.position.y * scale_y
	)

	button.size = Vector2(
		rect.size.x * scale_x,
		rect.size.y * scale_y
	)

	button.add_theme_stylebox_override(
		"normal", StyleBoxEmpty.new()
	)

	button.add_theme_stylebox_override(
		"hover", StyleBoxEmpty.new()
	)

	button.add_theme_stylebox_override(
		"pressed", StyleBoxEmpty.new()
	)

	button.add_theme_stylebox_override(
		"disabled", StyleBoxEmpty.new()
	)

	button.add_theme_stylebox_override(
		"focus", StyleBoxEmpty.new()
	)

	button.focus_mode = Control.FOCUS_NONE

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	button.pressed.connect(callback)

	add_child(button)

func _on_new_game_pressed() -> void:
	if new_game_scene_path.is_empty():
		_show_message(
            "Začetna scena igre ni nastavljena."
		)
		return

	if not ResourceLoader.exists(new_game_scene_path):
		_show_message(
            "Začetna scena ni bila najdena: "
			+ new_game_scene_path
		)
		return

	var error := get_tree().change_scene_to_file(
		new_game_scene_path
	)

	if error != OK:
		push_error(
            "Napaka pri odpiranju začetne scene: "
			+ str(error)
		)

func _on_load_game_pressed() -> void:
	_show_message(
        "Load Game function is coming in a future update."
	)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _show_message(message: String) -> void:
	var dialog := AcceptDialog.new()

	dialog.title = "Ratcatcher"
	dialog.dialog_text = message

	add_child(dialog)

	dialog.confirmed.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)

	dialog.popup_centered()
