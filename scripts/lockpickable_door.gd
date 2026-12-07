extends Area2D

@export var door_id: StringName = &"door_01"
@export var key_id: StringName = &""
@export var can_be_lockpicked: bool = false
@export var lockpick_item_id: StringName = &"lockpick"
@export var pick_lock_action: StringName = &"pick_lock"
@export var unlock_animation: StringName = &"unlock"
@export var open_animation: StringName = &"open"

@onready var door_animation: AnimatedSprite2D = $door_animation
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var door_blocker: CollisionShape2D = $BedroomDoorBlocker/CollisionShape2D

var player_in_range: bool = false
var is_busy: bool = false

func _ready() -> void:

	if door_id == &"":
		push_error("Door ID must be assigned!")
		return

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false

	door_blocker.set_deferred(
		"disabled",
		GameState.is_door_open(door_id)
	)

	if GameState.is_door_open(door_id):

		var frame_count := door_animation.sprite_frames.get_frame_count(
			open_animation
		)

		_show_frame(open_animation, frame_count - 1)

	elif GameState.is_lock_unlocked(door_id):

		var frame_count := door_animation.sprite_frames.get_frame_count(
			unlock_animation
		)

		_show_frame(unlock_animation, frame_count - 1)

	else:

		_show_frame(unlock_animation, 0)

	_update_prompt()

	if not InputMap.has_action(pick_lock_action):
		push_warning(
			"Missing Input Map action: " + str(pick_lock_action)
		)

func _show_frame(
	animation_name: StringName,
	frame_index: int
) -> void:

	door_animation.stop()
	door_animation.animation = animation_name

	door_animation.frame = max(0, frame_index)

func _on_body_entered(body: Node2D) -> void:

	if body.is_in_group("player"):
		player_in_range = true
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:

	if body.is_in_group("player"):
		player_in_range = false
		prompt.visible = false

func _has_key() -> bool:

	return (
		key_id != &""
		and GameState.has_key(key_id)
	)


func _can_lockpick() -> bool:

	return (
		can_be_lockpicked
		and GameState.has_skill(&"lockpicking")
		and GameState.has_item(lockpick_item_id)
	)

func _update_prompt() -> void:

	if not player_in_range or is_busy:
		prompt.visible = false
		return

	if GameState.is_door_open(door_id):
		prompt.visible = false
		return

	if GameState.is_lock_unlocked(door_id):
		prompt.text = "[E] Open Door"
		prompt.visible = true
		return

	var has_key := _has_key()
	var can_pick := _can_lockpick()

	if has_key and can_pick:

		prompt.text = "[E] Use Key   [F] Pick Lock"

	elif has_key:

		prompt.text = "[E] Unlock"

	elif can_pick:

		prompt.text = "[E] Pick Lock"

	elif (
		can_be_lockpicked
		and GameState.has_skill(&"lockpicking")
	):

		prompt.text = "[E] Requires Lockpick"

	else:

		prompt.text = "[E] Locked"

	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:

	if not player_in_range or is_busy:
		return

	if GameState.is_door_open(door_id):
		return

	if event.is_echo():
		return

	if event.is_action_pressed("interact"):

		get_viewport().set_input_as_handled()

		if GameState.is_lock_unlocked(door_id):

			await _open_door()

		elif _has_key():

			await _unlock_with_key()

		elif _can_lockpick():

			await _pick_lock()

	elif event.is_action_pressed(pick_lock_action):

		if not GameState.is_lock_unlocked(door_id):
			if _can_lockpick():

				get_viewport().set_input_as_handled()
				await _pick_lock()

func _unlock_with_key() -> void:

	if not _has_key():
		return

	is_busy = true
	prompt.visible = false

	door_animation.play(unlock_animation)
	await door_animation.animation_finished

	GameState.set_lock_unlocked(door_id)

	is_busy = false
	_update_prompt()

func _pick_lock() -> void:

	if not _can_lockpick():
		return

	is_busy = true
	prompt.visible = false

	door_animation.play(unlock_animation)
	await door_animation.animation_finished

	if not GameState.has_item(lockpick_item_id):

		push_warning("Lockpick is no longer available!")

		is_busy = false
		_update_prompt()
		return

	GameState.remove_item(lockpick_item_id)

	GameState.set_lock_unlocked(door_id)

	print("Door successfully lockpicked: ", door_id)

	is_busy = false
	_update_prompt()

func _open_door() -> void:

	if not GameState.is_lock_unlocked(door_id):
		return

	is_busy = true
	prompt.visible = false

	door_animation.play(open_animation)
	await door_animation.animation_finished

	GameState.set_door_open(door_id)

	door_blocker.set_deferred("disabled", true)

	is_busy = false
	prompt.visible = false
