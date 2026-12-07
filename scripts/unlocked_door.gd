extends Area2D

@export var door_state_id: StringName = &"warehouse_door_open"
@export var opening_animation_name: StringName = &"default"
@export var closed_frame: int = 0
@onready var door_animation: AnimatedSprite2D = get_parent() as AnimatedSprite2D
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var door_blocker: CollisionShape2D = $"../DoorBlocker/CollisionShape2D"

var player_in_range: bool = false
var is_busy: bool = false

func _ready() -> void:

	if door_animation == null:
		push_error("Door parent must be an AnimatedSprite2D!")
		set_process(false)
		return

	if door_state_id == &"":
		push_error("Door State ID must be assigned!")
		set_process(false)
		return

	if door_animation.sprite_frames == null:
		push_error("Door has no SpriteFrames!")
		set_process(false)
		return

	if not door_animation.sprite_frames.has_animation(opening_animation_name):
		push_error("Door opening animation was not found!")
		set_process(false)
		return

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false

	door_animation.sprite_frames.set_animation_loop(
		opening_animation_name,
		false
	)

	if GameState.is_door_open(door_state_id):

		_show_open_frame()

		door_blocker.set_deferred("disabled", true)

	else:

		door_animation.stop()
		door_animation.animation = opening_animation_name
		door_animation.frame = closed_frame

		door_blocker.set_deferred("disabled", false)

	door_animation.animation_finished.connect(
		_on_animation_finished
	)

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

	if not player_in_range or is_busy:
		prompt.visible = false
		return

	if GameState.is_door_open(door_state_id):
		prompt.visible = false
		return

	prompt.text = "[E] Open Door"
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:

	if not player_in_range or is_busy:
		return

	if GameState.is_door_open(door_state_id):
		return

	if not event.is_action_pressed("interact"):
		return

	if event is InputEventKey and event.echo:
		return

	get_viewport().set_input_as_handled()

	await _open_door()

func _open_door() -> void:

	if is_busy:
		return

	if GameState.is_door_open(door_state_id):
		return

	is_busy = true
	prompt.visible = false

	door_animation.stop()
	door_animation.animation = opening_animation_name
	door_animation.frame = closed_frame

	door_animation.play(opening_animation_name)

	print("Door opening: ", door_state_id)

func _on_animation_finished() -> void:

	if not is_busy:
		return

	if door_animation.animation != opening_animation_name:
		return

	GameState.set_door_open(door_state_id)

	door_animation.stop()

	door_animation.frame = (
		door_animation.sprite_frames.get_frame_count(
			opening_animation_name
		) - 1
	)

	door_blocker.set_deferred("disabled", true)

	is_busy = false

	prompt.visible = false

	print("Door opened: ", door_state_id)

func _show_open_frame() -> void:

	door_animation.stop()

	door_animation.animation = opening_animation_name

	door_animation.frame = (
		door_animation.sprite_frames.get_frame_count(
			opening_animation_name
		) - 1
	)

	door_animation.visible = true
