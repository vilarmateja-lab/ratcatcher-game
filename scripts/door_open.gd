extends Area2D

@export var door_state_key: StringName = &"bedroom_door_open"
@onready var door_animation: AnimatedSprite2D = get_parent() as AnimatedSprite2D
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var door_blocker: CollisionShape2D = $"../DoorBlocker/CollisionShape2D"

var player_in_range: bool = false
var is_busy: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false

	door_animation.sprite_frames.set_animation_loop(&"default", false)

	if _door_is_open():
		_show_frame("default", door_animation.sprite_frames.get_frame_count("default") - 1)
		door_blocker.set_deferred("disabled", true)
	else:
		_show_frame("default", 0)
		door_blocker.set_deferred("disabled", false)

func _door_is_open() -> bool:
	return GameState.get(door_state_key) == true

func _set_door_open(value: bool) -> void:
	GameState.set(door_state_key, value)

func _show_frame(animation_name: StringName, frame_index: int) -> void:
	door_animation.stop()
	door_animation.animation = animation_name
	door_animation.frame = frame_index

func _is_player(body: Node2D) -> bool:
	return (
		body.is_in_group("player")
		or body.name == "player"
		or body.name == "player2"
	)

func _on_body_entered(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_in_range = true
	_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_in_range = false
	prompt.visible = false

func _update_prompt() -> void:
	if not player_in_range or is_busy or _door_is_open():
		prompt.visible = false
		return

	prompt.text = "[E] Open Door"
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_busy or _door_is_open():
		return

	if not event.is_action_pressed("interact") or event.is_echo():
		return

	get_viewport().set_input_as_handled()

	await _open_door()

func _open_door() -> void:
	is_busy = true
	prompt.visible = false

	door_animation.play("default")
	await door_animation.animation_finished

	_set_door_open(true)

	door_blocker.set_deferred("disabled", true)

	is_busy = false
	prompt.visible = false
