extends Area2D

@export var skill_id: StringName = &"lockpicking"

var player_in_range: bool = false

var ui_layer: CanvasLayer
var prompt_label: Label
var modal_root: Control
var book_panel: PanelContainer
var title_label: Label
var description_label: Label
var learn_button: Button

func _ready() -> void:
	_create_interface()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if not player_in_range:
		return

	if not is_instance_valid(modal_root):
		return

	if modal_root.visible:
		return

	if Input.is_action_just_pressed("interact"):
		_open_book()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	player_in_range = true
	prompt_label.show()

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	player_in_range = false
	prompt_label.hide()
	modal_root.hide()

func _create_interface() -> void:

	ui_layer = CanvasLayer.new()
	ui_layer.name = "BookshelfUI"
	add_child(ui_layer)

	prompt_label = Label.new()
	prompt_label.text = "[ E ]  READ"
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.offset_left = -130
	prompt_label.offset_top = -105
	prompt_label.offset_right = 130
	prompt_label.offset_bottom = -65

	prompt_label.hide()
	ui_layer.add_child(prompt_label)

	modal_root = Control.new()
	modal_root.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	modal_root.hide()
	ui_layer.add_child(modal_root)

	var overlay := ColorRect.new()
	overlay.color = Color(0.01, 0.008, 0.006, 0.72)

	overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	modal_root.add_child(overlay)


	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	modal_root.add_child(center)


	book_panel = PanelContainer.new()
	book_panel.custom_minimum_size = Vector2(560, 290)

	var panel_style := StyleBoxFlat.new()

	panel_style.bg_color = Color("#241914")
	panel_style.border_color = Color("#a17b4c")

	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(3)

	panel_style.shadow_color = Color(0, 0, 0, 0.8)
	panel_style.shadow_size = 16
	panel_style.shadow_offset = Vector2(0, 5)

	book_panel.add_theme_stylebox_override(
		"panel", panel_style
	)

	center.add_child(book_panel)

	var margin := MarginContainer.new()

	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)

	book_panel.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	margin.add_child(vbox)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	vbox.add_child(title_label)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = Color("#906b40")

	vbox.add_child(divider)
	description_label = Label.new()
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description_label.custom_minimum_size = Vector2(0, 100)
	vbox.add_child(description_label)
	var button_row := HBoxContainer.new()
	button_row.add_theme_constant_override("separation", 16)

	vbox.add_child(button_row)

	learn_button = Button.new()
	learn_button.text = "Learn Skill"
	learn_button.custom_minimum_size = Vector2(0, 46)
	learn_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(learn_button, true)
	learn_button.pressed.connect(_on_learn_pressed)

	button_row.add_child(learn_button)
	var close_button := Button.new()
	close_button.text = "Close"
	close_button.custom_minimum_size = Vector2(0, 46)
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(close_button, false)
	close_button.pressed.connect(_close_book)
	button_row.add_child(close_button)

func _make_button_style(
	background: Color,
	border: Color
) -> StyleBoxFlat:

	var style := StyleBoxFlat.new()

	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)

	return style

func _style_button(button: Button, primary: bool) -> void:

	if primary:

		button.add_theme_stylebox_override(
			"normal",
			_make_button_style(
				Color("#69452c"),
				Color("#c69a5a")
			)
		)

		button.add_theme_stylebox_override(
			"hover",
			_make_button_style(
				Color("#895e38"),
				Color("#e3bd78")
			)
		)

		button.add_theme_stylebox_override(
			"pressed",
			_make_button_style(
				Color("#493020"),
				Color("#a9824c")
			)
		)

	else:

		button.add_theme_stylebox_override(
			"normal",
			_make_button_style(
				Color("#302522"),
				Color("#75604b")
			)
		)

		button.add_theme_stylebox_override(
			"hover",
			_make_button_style(
				Color("#49352b"),
				Color("#b08b5c")
			)
		)

		button.add_theme_stylebox_override(
			"pressed",
			_make_button_style(
				Color("#211815"),
				Color("#80613d")
			)
		)

	button.add_theme_stylebox_override(
		"disabled",
		_make_button_style(
			Color("#302820"),
			Color("#594936")
		)
	)

func _open_book() -> void:

	title_label.text = GameState.get_skill_book_title(skill_id)

	description_label.text = GameState.get_skill_description(skill_id)

	if GameState.has_skill(skill_id):

		description_label.text += (
			"\n\nYou have already learned this skill."
		)

		learn_button.text = "Already Learned"
		learn_button.disabled = true

	else:

		learn_button.text = "Learn Skill"
		learn_button.disabled = false

	prompt_label.hide()
	modal_root.show()

func _on_learn_pressed() -> void:

	if GameState.unlock_skill(skill_id):

		description_label.text = (
			"You have successfully learned this skill!"
		)

		learn_button.text = "Learned"
		learn_button.disabled = true

func _close_book() -> void:

	modal_root.hide()

	if player_in_range:
		prompt_label.show()
