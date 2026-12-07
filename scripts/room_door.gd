extends Area2D

@onready var door_animation: AnimatedSprite2D = $door_animation
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var door_blocker: CollisionShape2D = $BedroomDoorBlocker/CollisionShape2D

var player_in_range: bool = false
var is_busy: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	door_blocker.set_deferred("disabled", GameState.noble_room_open)

	if GameState.noble_room_open:
		_show_frame("open", door_animation.sprite_frames.get_frame_count("open") - 1)

	elif GameState.noble_room_unlocked:
		_show_frame("unlock", door_animation.sprite_frames.get_frame_count("unlock") - 1)

	else:
		_show_frame("unlock", 0)

func _show_frame(animation_name: StringName, frame_index: int) -> void:
	door_animation.stop()
	door_animation.animation = animation_name
	door_animation.frame = frame_index

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		prompt.visible = false

func _update_prompt() -> void:
	if not player_in_range or is_busy:
		prompt.visible = false
		return

	if GameState.noble_room_open:
		prompt.visible = false

	elif GameState.noble_room_unlocked:
		prompt.text = "[E] Open Door"
		prompt.visible = true

	elif GameState.has_key(&"room_key"):
		prompt.text = "[E] Unlock"
		prompt.visible = true

	else:
		prompt.text = "[E] Locked"
		prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_busy:
		return

	if not event.is_action_pressed("interact"):
		return

	if GameState.noble_room_open:
		return

	get_viewport().set_input_as_handled()

	if GameState.noble_room_unlocked:
		await _open_door()

	elif GameState.has_key(&"room_key"):
		await _unlock_door()

func _unlock_door() -> void:
	is_busy = true
	prompt.visible = false

	door_animation.play("unlock")
	await door_animation.animation_finished

	GameState.noble_room_unlocked = true

	is_busy = false
	_update_prompt()

func _open_door() -> void:
	is_busy = true
	prompt.visible = false

	door_animation.play("open")
	await door_animation.animation_finished

	GameState.noble_room_open = true

	door_blocker.set_deferred("disabled", true)

	is_busy = false
	prompt.visible = false
