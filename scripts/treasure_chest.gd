extends Area2D

const KEY_ID: StringName = &"library_hidden_key"

@onready var chest_animation: AnimatedSprite2D = $ChestAnimation
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var gem_reward: AnimatedSprite2D = $CanvasLayer/GemReward

var player_in_range: bool = false
var is_opening: bool = false
var reward_showing: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	gem_reward.visible = false

	_position_gem()

	get_viewport().size_changed.connect(_position_gem)

	if GameState.treasure_chest_open:
		_show_open_chest()
	else:
		chest_animation.stop()
		chest_animation.animation = &"open"
		chest_animation.frame = 0

func _position_gem() -> void:
	gem_reward.position = get_viewport_rect().size / 2 + Vector2(0, -90)

func _show_open_chest() -> void:
	chest_animation.stop()
	chest_animation.animation = &"open"
	chest_animation.frame = chest_animation.sprite_frames.get_frame_count("open") - 1

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false

		if not reward_showing:
			prompt.visible = false

func _update_prompt() -> void:
	if not player_in_range or is_opening or reward_showing or GameState.treasure_chest_open:
		prompt.visible = false
		return

	if GameState.has_key(KEY_ID):
		prompt.text = "[E] Open Chest"
	else:
		prompt.text = "[E] Locked"

	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_opening or reward_showing:
		return

	if GameState.treasure_chest_open:
		return

	if not event.is_action_pressed("interact"):
		return

	get_viewport().set_input_as_handled()

	if not GameState.has_key(KEY_ID):
		prompt.text = "[E] Locked"
		return

	await _open_chest()

func _open_chest() -> void:
	is_opening = true
	prompt.visible = false

	chest_animation.play("open")

	await chest_animation.animation_finished

	GameState.treasure_chest_open = true

	is_opening = false

	await _show_gem_reward()

func _show_gem_reward() -> void:
	reward_showing = true

	gem_reward.visible = true
	prompt.text = "Treasure Discovered!"
	prompt.visible = true

	gem_reward.play("shine")

	await get_tree().create_timer(5.0).timeout

	gem_reward.stop()
	gem_reward.visible = false
	prompt.visible = false

	reward_showing = false

	_update_prompt()
