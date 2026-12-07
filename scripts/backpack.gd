extends Area2D

@export var lockpick_texture: Texture2D
@export var hidden_note_texture: Texture2D

@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var reward_icon: Sprite2D = $CanvasLayer/RewardIcon

const NOTE_TEXT := "The key to the dungeons is kept in the Captain's Room. Make sure no one discovers where it is hidden."

enum State {
	READY,
	SHOWING_LOCKPICK,
	WAITING_FOR_NOTE,
	SHOWING_NOTE,
	FINISHED
}

var current_state: State = State.READY
var player_in_range: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	reward_icon.visible = false

	reward_icon.centered = true
	_position_reward_icon()

	get_viewport().size_changed.connect(_position_reward_icon)

	if GameState.backpack_note_pending:
		current_state = State.WAITING_FOR_NOTE
		_show_hidden_note()
	elif GameState.backpack_searched:
		current_state = State.FINISHED

func _position_reward_icon() -> void:
	reward_icon.position = get_viewport_rect().size / 2 + Vector2(0, -120)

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

	if current_state == State.READY:
		prompt.visible = false

func _update_prompt() -> void:
	if not player_in_range or current_state != State.READY:
		return

	prompt.text = "[E] Search Backpack"
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or event.is_echo():
		return

	match current_state:
		State.READY:
			if not player_in_range:
				return

			get_viewport().set_input_as_handled()
			await _search_backpack()

		State.WAITING_FOR_NOTE:
			get_viewport().set_input_as_handled()
			_read_note()

		State.SHOWING_NOTE:
			get_viewport().set_input_as_handled()
			_close_note()

func _search_backpack() -> void:
	current_state = State.SHOWING_LOCKPICK

	GameState.backpack_searched = true
	GameState.backpack_note_pending = true

	GameState.add_item(&"lockpick")

	prompt.visible = false

	await _show_lockpick_reward()

func _show_lockpick_reward() -> void:
	reward_icon.texture = lockpick_texture
	reward_icon.visible = lockpick_texture != null

	prompt.text = "Lockpick Acquired!"
	prompt.visible = true

	await get_tree().create_timer(2.5).timeout

	if not is_inside_tree():
		return

	reward_icon.visible = false

	_show_hidden_note()

func _show_hidden_note() -> void:
	current_state = State.WAITING_FOR_NOTE

	reward_icon.texture = hidden_note_texture
	reward_icon.visible = hidden_note_texture != null

	prompt.text = "Hidden Note\n[E] Read"
	prompt.visible = true

func _read_note() -> void:
	current_state = State.SHOWING_NOTE

	reward_icon.visible = false

	prompt.text = NOTE_TEXT + "\n\n[E] Close"
	prompt.visible = true

func _close_note() -> void:
	current_state = State.FINISHED

	GameState.backpack_note_pending = false

	prompt.visible = false
	reward_icon.visible = false
