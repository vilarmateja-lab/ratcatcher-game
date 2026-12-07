extends Area2D

@export var horn_item_id: StringName = &"horn"
@export var statue_state_id: StringName = &"statue_horn_placed"
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var horn_visual: CanvasItem = $Horn

var player_in_range: bool = false
var is_busy: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false

	horn_visual.visible = GameState.is_lock_unlocked(
		statue_state_id
	)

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

func _update_prompt() -> void:
	if not player_in_range or is_busy:
		prompt.visible = false
		return

	if GameState.is_lock_unlocked(statue_state_id):
		prompt.visible = false
		return

	prompt.text = "Something about this statue seems to be missing..."
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_busy:
		return

	if not event.is_action_pressed("interact"):
		return

	if GameState.is_lock_unlocked(statue_state_id):
		return

	if not GameState.has_item(horn_item_id):
		return

	get_viewport().set_input_as_handled()

	await _place_horn()

func _place_horn() -> void:
	if is_busy:
		return

	if not GameState.has_item(horn_item_id):
		return

	is_busy = true
	prompt.visible = false

	if not GameState.remove_item(horn_item_id, 1):
		is_busy = false
		_update_prompt()
		return

	GameState.set_lock_unlocked(statue_state_id)

	horn_visual.visible = true

	print("Horn successfully placed on the statue!")

	prompt.text = "Horn Placed!"
	prompt.visible = player_in_range

	await get_tree().create_timer(1.5).timeout

	is_busy = false
	_update_prompt()
