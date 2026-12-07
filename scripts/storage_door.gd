extends Area2D

@export var unlocked_state_key: StringName = &"storage_door_1_unlocked"
@export var open_state_key: StringName = &"storage_door_1_open"
@export var key_id: StringName = &""
@export var can_be_lockpicked: bool = true
@export var lockpick_item_id: StringName = &"lockpick"
@export var pick_lock_action: StringName = &"pick_lock"
@export var unlocking_animation_name: StringName = &"default"
@export var opening_animation_name: StringName = &"default"
@onready var door_unlocking: AnimatedSprite2D = $"../door_unlocking"
@onready var door_opening: AnimatedSprite2D = $"../door_opening"
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var door_blocker: CollisionShape2D = $"../DoorBlocker/CollisionShape2D"

var player_in_range: bool = false
var is_busy: bool = false

func _ready() -> void:

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false

	door_unlocking.sprite_frames.set_animation_loop(
		unlocking_animation_name, false
	)

	door_opening.sprite_frames.set_animation_loop(
		opening_animation_name, false
	)

	if GameState.is_door_open(open_state_key):

		_show_frame(
			door_opening,
			opening_animation_name,
			door_opening.sprite_frames.get_frame_count(
				opening_animation_name
			) - 1
		)

		door_unlocking.visible = false
		door_opening.visible = true

		door_blocker.set_deferred("disabled", true)

	elif GameState.is_lock_unlocked(unlocked_state_key):

		_show_frame(
			door_unlocking,
			unlocking_animation_name,
			door_unlocking.sprite_frames.get_frame_count(
				unlocking_animation_name
			) - 1
		)

		door_unlocking.visible = true
		door_opening.visible = false

		door_blocker.set_deferred("disabled", false)

	else:

		_show_frame(
			door_unlocking,
			unlocking_animation_name,
			0
		)

		door_unlocking.visible = true
		door_opening.visible = false

		door_blocker.set_deferred("disabled", false)

	_update_prompt()

func _show_frame(
	sprite: AnimatedSprite2D,
	animation_name: StringName,
	frame_index: int
) -> void:

	sprite.stop()
	sprite.animation = animation_name
	sprite.frame = max(0, frame_index)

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

	if GameState.is_door_open(open_state_key):

		prompt.visible = false
		return

	if GameState.is_lock_unlocked(unlocked_state_key):

		prompt.text = "[E] Open Door"
		prompt.visible = true
		return

	var has_key: bool = _has_key()
	var can_pick: bool = _can_lockpick()

	if has_key and can_pick and InputMap.has_action(pick_lock_action):

		prompt.text = "[E] Use Key   [F] Pick Lock"

	elif has_key:

		prompt.text = "[E] Unlock"

	elif can_pick:

		prompt.text = "[F] Pick Lock"

	elif can_be_lockpicked and GameState.has_skill(&"lockpicking"):

		prompt.text = "Need Lockpick"

	else:

		prompt.text = "Locked"

	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:

	if not player_in_range or is_busy:
		return

	if GameState.is_door_open(open_state_key):
		return

	if event.is_echo():
		return

	if event.is_action_pressed("interact"):

		if GameState.is_lock_unlocked(unlocked_state_key):

			get_viewport().set_input_as_handled()
			await _open_door()
			return

		if _has_key():

			get_viewport().set_input_as_handled()
			await _unlock_with_key()
			return

		if _can_lockpick():

			get_viewport().set_input_as_handled()
			await _pick_lock()
			return

	if (
		InputMap.has_action(pick_lock_action)
		and event.is_action_pressed(pick_lock_action)
	):

		if _can_lockpick():

			get_viewport().set_input_as_handled()
			await _pick_lock()

func _unlock_with_key() -> void:

	if not _has_key():
		return

	is_busy = true
	prompt.visible = false

	door_opening.visible = false
	door_unlocking.visible = true

	door_unlocking.play(unlocking_animation_name)

	await door_unlocking.animation_finished

	GameState.set_lock_unlocked(unlocked_state_key)

	is_busy = false
	_update_prompt()

func _pick_lock() -> void:

	if not _can_lockpick():
		return

	is_busy = true
	prompt.visible = false

	door_opening.visible = false
	door_unlocking.visible = true

	door_unlocking.play(unlocking_animation_name)

	await door_unlocking.animation_finished

	var consumed: bool = GameState.remove_item(
		lockpick_item_id, 1
	)

	if not consumed:

		push_warning("Could not consume Lockpick.")

		_show_frame(
			door_unlocking,
			unlocking_animation_name,
			0
		)

		is_busy = false
		_update_prompt()
		return

	GameState.set_lock_unlocked(unlocked_state_key)

	print("Door successfully lockpicked: ", unlocked_state_key)

	is_busy = false
	_update_prompt()

func _open_door() -> void:

	if not GameState.is_lock_unlocked(unlocked_state_key):
		return

	is_busy = true
	prompt.visible = false

	door_unlocking.visible = false
	door_opening.visible = true

	door_opening.play(opening_animation_name)

	await door_opening.animation_finished

	GameState.set_door_open(open_state_key)

	door_blocker.set_deferred("disabled", true)

	is_busy = false
	prompt.visible = false
