extends Area2D

@export var dungeon_key_id: StringName = &"dungeon_key"

@export var gate_blocker_path: NodePath = ^"../GateBlocker/CollisionShape2D"

const GATE_ANIMATION_NAME: StringName = &"default"
const LOCKED_FRAME: int = 0
const UNLOCKED_FRAME: int = 2
const OPEN_START_FRAME: int = 3
const OPEN_FINAL_FRAME: int = 5

@onready var gate_animation: AnimatedSprite2D = $"../GateAnimation"
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var gate_blocker: CollisionShape2D = _resolve_gate_blocker()

var player_in_range: bool = false
var is_busy: bool = false
var current_prompt_state: String = ""


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false

	if not gate_animation.sprite_frames.has_animation(GATE_ANIMATION_NAME):
		push_error("DungeonGate: Animation 'default' was not found!")
		return

	var frame_count: int = gate_animation.sprite_frames.get_frame_count(
		GATE_ANIMATION_NAME
	)

	if frame_count < 6:
		push_error(
            "DungeonGate: Animation 'default' must contain 6 frames."
		)
		return

	gate_animation.sprite_frames.set_animation_loop(
		GATE_ANIMATION_NAME,
		false
	)

	if gate_blocker == null:
		push_error(
            "DungeonGate: GateBlocker CollisionShape2D is not connected."
		)
		return

	if GameState.dungeon_gate_open:
		_show_animation_frame(OPEN_FINAL_FRAME)
		gate_blocker.set_deferred("disabled", true)

	elif GameState.dungeon_gate_unlocked:
		_show_animation_frame(UNLOCKED_FRAME)
		gate_blocker.set_deferred("disabled", false)

	else:
		_show_animation_frame(LOCKED_FRAME)
		gate_blocker.set_deferred("disabled", false)

func _resolve_gate_blocker() -> CollisionShape2D:
	var blocker := get_node_or_null(gate_blocker_path)

	if blocker is CollisionShape2D:
		return blocker

	# Rezervno iskanje neposredno znotraj GateBlocker.
	var parent_node := get_parent()

	if parent_node != null:
		var blocker_root := parent_node.get_node_or_null("GateBlocker")

		if blocker_root != null:
			var collision := blocker_root.get_node_or_null(
                "CollisionShape2D"
			)

			if collision is CollisionShape2D:
				return collision

	return null

func _process(_delta: float) -> void:
	if not player_in_range or is_busy:
		return

	var new_state := _get_gate_state()

	if new_state != current_prompt_state:
		_update_prompt()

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
	current_prompt_state = ""

func _get_gate_state() -> String:
	if GameState.dungeon_gate_open:
		return "open"

	if not GameState.has_key(dungeon_key_id):
		return "locked"

	if not GameState.dungeon_gate_unlocked:
		return "unlock"

	return "open_gate"

func _update_prompt() -> void:
	var state := _get_gate_state()
	current_prompt_state = state

	match state:
		"locked":
			prompt.text = "Locked"
			prompt.visible = true

		"unlock":
			prompt.text = "[E] Unlock Door"
			prompt.visible = true

		"open_gate":
			prompt.text = "[E] Open Door"
			prompt.visible = true

		"open":
			prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_busy:
		return

	if not event.is_action_pressed("interact"):
		return

	if event is InputEventKey and event.echo:
		return

	var state := _get_gate_state()

	if state == "open":
		return

	get_viewport().set_input_as_handled()

	if state == "locked":
		return

	if state == "unlock":
		await _unlock_gate()

	elif state == "open_gate":
		await _open_gate()

func _show_animation_frame(frame_index: int) -> void:
	gate_animation.stop()
	gate_animation.animation = GATE_ANIMATION_NAME
	gate_animation.frame = frame_index

func _play_gate_frames(
	start_frame: int,
	end_frame: int
) -> void:
	gate_animation.stop()

	gate_animation.animation = GATE_ANIMATION_NAME
	gate_animation.frame = start_frame

	gate_animation.play()

	while gate_animation.frame < end_frame:
		await gate_animation.frame_changed

	gate_animation.stop()
	gate_animation.frame = end_frame

func _unlock_gate() -> void:
	if is_busy or GameState.dungeon_gate_unlocked:
		return

	if not GameState.has_key(dungeon_key_id):
		_update_prompt()
		return

	is_busy = true
	prompt.visible = false

	await _play_gate_frames(
		LOCKED_FRAME,
		UNLOCKED_FRAME
	)

	GameState.dungeon_gate_unlocked = true

	is_busy = false
	current_prompt_state = ""

	_update_prompt()

func _open_gate() -> void:
	if is_busy or not GameState.dungeon_gate_unlocked:
		return

	is_busy = true
	prompt.visible = false

	await _play_gate_frames(
		OPEN_START_FRAME,
		OPEN_FINAL_FRAME
	)

	GameState.dungeon_gate_open = true

	gate_blocker.set_deferred("disabled", true)

	is_busy = false
	prompt.visible = false
	current_prompt_state = "open"
