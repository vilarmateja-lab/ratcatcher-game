extends Area2D

@export_group("Reward Icons")
@export var horn_texture: Texture2D
@export var quill_texture: Texture2D
@export var parchment_texture: Texture2D
@export var animal_pelt_texture: Texture2D
@onready var chest_animation: AnimatedSprite2D = $ChestAnimation
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var reward_icon: Sprite2D = $CanvasLayer/RewardIcon

var player_in_range: bool = false
var is_opening: bool = false
var reward_showing: bool = false
var chest_open_animation: StringName = &"open"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	reward_icon.visible = false

	_position_reward_icon()
	get_viewport().size_changed.connect(_position_reward_icon)

	if not chest_animation.sprite_frames.has_animation(&"open"):
		if chest_animation.sprite_frames.has_animation(&"default"):
			chest_open_animation = &"default"
		else:
			push_error("Chest opening animation was not found!")
			return

	if GameState.common_chest_open:
		_show_open_chest()
	else:
		chest_animation.stop()
		chest_animation.animation = chest_open_animation
		chest_animation.frame = 0

func _position_reward_icon() -> void:
	reward_icon.position = get_viewport_rect().size / 2 + Vector2(0, -100)

func _show_open_chest() -> void:
	chest_animation.stop()
	chest_animation.animation = chest_open_animation
	chest_animation.frame = chest_animation.sprite_frames.get_frame_count(
		chest_open_animation
	) - 1

func _is_player(body: Node2D) -> bool:
	return (
		body.is_in_group("player")
		or body.name == "player"
		or body.name == "player2"
	)

func _on_body_entered(body: Node2D) -> void:
	if _is_player(body):
		player_in_range = true
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if _is_player(body):
		player_in_range = false

		if not reward_showing:
			prompt.visible = false

func _update_prompt() -> void:
	if (
		not player_in_range
		or is_opening
		or reward_showing
		or GameState.common_chest_open
	):
		prompt.visible = false
		return

	prompt.text = "[E] Open Chest"
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_opening or reward_showing:
		return

	if GameState.common_chest_open:
		return

	if not event.is_action_pressed("interact"):
		return

	get_viewport().set_input_as_handled()

	await _open_chest()

func _open_chest() -> void:
	is_opening = true
	reward_showing = true
	prompt.visible = false

	GameState.add_item(&"horn")
	GameState.add_item(&"quill")
	GameState.add_item(&"parchment")
	GameState.add_item(&"animal_pelt")

	GameState.common_chest_open = true

	chest_animation.play(chest_open_animation)

	await chest_animation.animation_finished

	is_opening = false

	await _show_item_reward("Horn", horn_texture)
	await _show_item_reward("Quill", quill_texture)
	await _show_item_reward("Parchment", parchment_texture)
	await _show_item_reward("Animal Pelt", animal_pelt_texture)

	reward_showing = false
	_update_prompt()

func _show_item_reward(
	item_name: String,
	item_texture: Texture2D
) -> void:
	reward_icon.texture = item_texture
	reward_icon.visible = item_texture != null

	prompt.text = item_name + " Acquired!"
	prompt.visible = true

	await get_tree().create_timer(1.3).timeout

	prompt.visible = false
	reward_icon.visible = false

	await get_tree().create_timer(0.15).timeout
