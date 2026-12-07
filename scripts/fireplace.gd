extends Area2D

@export var water_pot_item_id: StringName = &"water_pot"
@export var tongs_item_id: StringName = &"tongs"
@export var hidden_item_id: StringName = &"soot_covered_cog"
@export var hidden_item_display_name: String = "Soot-Covered Cog"
@export var hidden_item_texture: Texture2D
@onready var fireplace: AnimatedSprite2D = get_parent() as AnimatedSprite2D
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var reward_icon: Sprite2D = $CanvasLayer/RewardIcon

var player_in_range: bool = false
var is_busy: bool = false
var current_prompt_state: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	reward_icon.visible = false

	reward_icon.centered = true
	_position_reward_icon()

	get_viewport().size_changed.connect(_position_reward_icon)

	fireplace.sprite_frames.set_animation_loop(&"default", false)

	if GameState.fireplace_extinguished:
		_show_extinguished_fireplace()
	else:
		fireplace.stop()
		fireplace.animation = &"default"
		fireplace.frame = 0

func _position_reward_icon() -> void:
	reward_icon.position = get_viewport_rect().size / 2 + Vector2(0, -110)

func _process(_delta: float) -> void:
	if player_in_range and not is_busy:
		var new_state := _get_prompt_state()

		if new_state != current_prompt_state:
			_update_prompt()

func _is_player(body: Node2D) -> bool:
	return (
		body.is_in_group("player")
		or body.name == "player"
		or body.name == "player2"
	)

func _get_prompt_state() -> String:
	if GameState.fireplace_searched:
		return "searched"

	if not GameState.fireplace_hint_seen:
		return "clue"

	if GameState.fireplace_extinguished:
		return "search"

	if GameState.has_item(water_pot_item_id):
		return "extinguish"

	return "waiting"

func _show_extinguished_fireplace() -> void:
	fireplace.stop()
	fireplace.animation = &"default"
	fireplace.frame = fireplace.sprite_frames.get_frame_count(&"default") - 1

func _on_body_entered(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_in_range = true

	if is_busy:
		return

	if not GameState.fireplace_hint_seen:
		await _show_initial_hint()
	else:
		current_prompt_state = ""
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_in_range = false
	prompt.visible = false
	current_prompt_state = ""

func _show_initial_hint() -> void:
	is_busy = true

	prompt.text = "There seems to be something hiding in the flames"
	prompt.visible = true

	await get_tree().create_timer(2.5).timeout

	GameState.fireplace_hint_seen = true
	is_busy = false

	if player_in_range:
		current_prompt_state = ""
		_update_prompt()
	else:
		prompt.visible = false

func _update_prompt() -> void:
	var state := _get_prompt_state()
	current_prompt_state = state

	match state:
		"clue":
			prompt.text = "There seems to be something hiding in the flames"
			prompt.visible = true

		"extinguish":
			prompt.text = "[E] Extinguish Fire"
			prompt.visible = true

		"search":
			prompt.text = "[E] Search"
			prompt.visible = true

		"waiting":
			prompt.visible = false

		"searched":
			prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_busy:
		return

	if not event.is_action_pressed("interact"):
		return

	var state := _get_prompt_state()

	if state == "extinguish":
		get_viewport().set_input_as_handled()
		await _extinguish_fire()

	elif state == "search":
		get_viewport().set_input_as_handled()
		await _search_fireplace()

func _extinguish_fire() -> void:
	is_busy = true
	prompt.visible = false

	fireplace.stop()
	fireplace.animation = &"default"
	fireplace.frame = 0
	fireplace.play(&"default")

	await fireplace.animation_finished

	fireplace.stop()
	fireplace.frame = fireplace.sprite_frames.get_frame_count(&"default") - 1

	GameState.fireplace_extinguished = true

	is_busy = false
	current_prompt_state = ""
	_update_prompt()

func _search_fireplace() -> void:
	is_busy = true
	prompt.visible = false

	if not GameState.has_item(tongs_item_id):
		await _show_temporary_message(
            "It's too hot to search. You need something to move the ashes."
		)
		return

	if hidden_item_id == &"":
		push_warning("Set hidden_item_id in the fireplace Inspector.")

		await _show_temporary_message(
            "There is something hidden in the ashes."
		)
		return

	GameState.add_item(hidden_item_id)
	GameState.fireplace_searched = true

	await _show_found_item()

func _show_found_item() -> void:

	reward_icon.texture = hidden_item_texture
	reward_icon.visible = hidden_item_texture != null
	prompt.text = hidden_item_display_name + " Acquired!"
	prompt.visible = player_in_range

	await get_tree().create_timer(2.5).timeout

	reward_icon.visible = false
	prompt.visible = false

	is_busy = false

	if player_in_range:
		current_prompt_state = ""
		_update_prompt()

func _show_temporary_message(message: String) -> void:
	prompt.text = message
	prompt.visible = player_in_range

	await get_tree().create_timer(2.5).timeout

	is_busy = false

	if player_in_range:
		current_prompt_state = ""
		_update_prompt()
	else:
		prompt.visible = false
