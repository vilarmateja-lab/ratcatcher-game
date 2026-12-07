extends Area2D

@export var lockpick_texture: Texture2D

@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var reward_icon: Sprite2D = $CanvasLayer/RewardIcon

var player_in_range: bool = false
var reward_showing: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	reward_icon.visible = false

	reward_icon.centered = true
	_position_reward_icon()

	get_viewport().size_changed.connect(_position_reward_icon)


func _position_reward_icon() -> void:
	reward_icon.position = get_viewport_rect().size / 2 + Vector2(0, -110)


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

	if not reward_showing:
		prompt.visible = false

func _update_prompt() -> void:
	if not player_in_range:
		prompt.visible = false
		return

	if GameState.nightstand_searched or reward_showing:
		prompt.visible = false
		return

	prompt.text = "[E] Search Drawer"
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or reward_showing:
		return

	if GameState.nightstand_searched:
		return

	if not event.is_action_pressed("interact") or event.is_echo():
		return

	get_viewport().set_input_as_handled()

	await _search_drawer()

func _search_drawer() -> void:
	GameState.nightstand_searched = true
	GameState.add_item(&"lockpick")

	prompt.visible = false

	await _show_reward()

func _show_reward() -> void:
	reward_showing = true

	reward_icon.texture = lockpick_texture
	reward_icon.visible = lockpick_texture != null

	prompt.text = "Lockpick Acquired!"
	prompt.visible = true

	await get_tree().create_timer(2.5).timeout

	if not is_inside_tree():
		return

	prompt.visible = false
	reward_icon.visible = false

	reward_showing = false

	_update_prompt()
