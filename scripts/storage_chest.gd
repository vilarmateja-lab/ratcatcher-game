extends Area2D

@export var memory_stone_texture: Texture2D
@onready var chest: AnimatedSprite2D = get_parent() as AnimatedSprite2D
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var reward_icon: Sprite2D = $CanvasLayer/RewardIcon
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var player_in_range: bool = false
var is_busy: bool = false
var reward_showing: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	reward_icon.visible = false

	reward_icon.centered = true
	_position_reward_icon()

	get_viewport().size_changed.connect(_position_reward_icon)

	chest.sprite_frames.set_animation_loop(&"default", false)

	if GameState.memory_stone_found:
		_show_open_chest()
		_disable_chest_interaction()
	else:
		chest.stop()
		chest.animation = &"default"
		chest.frame = 0

func _position_reward_icon() -> void:
	reward_icon.position = get_viewport_rect().size / 2 + Vector2(0, -110)

func _is_player(body: Node2D) -> bool:
	return (
		body.is_in_group("player")
		or body.name == "player"
		or body.name == "player2"
	)

func _show_open_chest() -> void:
	chest.stop()
	chest.animation = &"default"
	chest.frame = chest.sprite_frames.get_frame_count(&"default") - 1

func _disable_chest_interaction() -> void:
	monitoring = false
	monitorable = false
	collision_shape.set_deferred("disabled", true)

func _on_body_entered(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_in_range = true
	_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_in_range = false

	if not reward_showing:
		prompt.visible = false

func _update_prompt() -> void:
	if not player_in_range or is_busy:
		prompt.visible = false
		return

	if GameState.memory_stone_found:
		prompt.visible = false
		return

	prompt.text = "[E] Open Chest"
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_busy:
		return

	if GameState.memory_stone_found:
		return

	if not event.is_action_pressed("interact"):
		return

	get_viewport().set_input_as_handled()

	await _open_chest()

func _open_chest() -> void:
	is_busy = true
	prompt.visible = false

	chest.stop()
	chest.animation = &"default"
	chest.frame = 0
	chest.play(&"default")

	await chest.animation_finished

	_show_open_chest()

	GameState.obtain_memory_stone()

	_disable_chest_interaction()

	await _show_reward()

func _show_reward() -> void:
	reward_showing = true
	reward_icon.texture = memory_stone_texture
	reward_icon.visible = memory_stone_texture != null
	prompt.text = "Memory Stone Acquired!\nSecond Skill Slot Unlocked!"
	prompt.visible = true

	await get_tree().create_timer(2.5).timeout

	prompt.visible = false
	reward_icon.visible = false
	reward_showing = false
	is_busy = false

	_update_prompt()
