extends AnimatedSprite2D

const STATUE_STATE_ID: StringName = &"statue_horn_placed"
const DOOR_STATE_ID: StringName = &"captain_room_door"
const OPEN_ANIMATION: StringName = &"default"

@onready var door_blocker: CollisionShape2D = $CaptainDoorBlocker/CollisionShape2D
@onready var interaction_area: Area2D = $InteractionArea
@onready var prompt: Label = $InteractionArea/CanvasLayer/CenterContainer/Label

var opening_started: bool = false
var player_in_range: bool = false

func _ready() -> void:

	if sprite_frames == null:
		push_error("Captain door has no SpriteFrames!")
		set_process(false)
		return

	if not sprite_frames.has_animation(OPEN_ANIMATION):
		push_error("Captain door opening animation was not found!")
		set_process(false)
		return

	sprite_frames.set_animation_loop(OPEN_ANIMATION, false)
	animation_finished.connect(_on_animation_finished)
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	prompt.visible = false

	if GameState.is_door_open(DOOR_STATE_ID):

		_show_open_frame()
		door_blocker.set_deferred("disabled", true)

	else:

		stop()
		animation = OPEN_ANIMATION
		frame = 0

		door_blocker.set_deferred("disabled", false)

	visible = true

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

	if not player_in_range:
		prompt.visible = false
		return

	if opening_started:
		prompt.visible = false
		return

	if GameState.is_door_open(DOOR_STATE_ID):
		prompt.visible = false
		return

	if GameState.is_lock_unlocked(STATUE_STATE_ID):
		prompt.visible = false
		return

	prompt.text = "Locked"
	prompt.visible = true

func _process(_delta: float) -> void:

	if GameState.is_door_open(DOOR_STATE_ID):
		return

	if opening_started:
		return

	# Check whether the Horn was placed on the statue.

	if GameState.is_lock_unlocked(STATUE_STATE_ID):

		prompt.visible = false
		_open_captain_door()

func _open_captain_door() -> void:

	if opening_started:
		return

	opening_started = true
	prompt.visible = false

	stop()

	animation = OPEN_ANIMATION
	frame = 0

	# Play opening animation.

	play(OPEN_ANIMATION)

	print("Captain's room door is opening!")

func _on_animation_finished() -> void:

	if animation != OPEN_ANIMATION:
		return

	GameState.set_door_open(DOOR_STATE_ID)

	stop()

	frame = sprite_frames.get_frame_count(
		OPEN_ANIMATION
	) - 1

	door_blocker.set_deferred("disabled", true)

	opening_started = false

	prompt.visible = false

	print("Captain's room unlocked and opened!")

func _show_open_frame() -> void:

	stop()

	animation = OPEN_ANIMATION

	frame = sprite_frames.get_frame_count(
		OPEN_ANIMATION
	) - 1

	visible = true
