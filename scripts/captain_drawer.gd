extends Area2D

@export var cog_item_id: StringName = &"soot_covered_cog"
@export var dungeon_key_id: StringName = &"dungeon_key"
@export var dungeon_key_texture: Texture2D

const DRAWER_STATE_ID: StringName = &"captain_drawer_cog_inserted"

@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var reward_icon: Sprite2D = $CanvasLayer/RewardIcon
@onready var hidden_drawer: CanvasItem = get_node_or_null(
	"HiddenDrawer"
) as CanvasItem

var player_in_range: bool = false
var is_busy: bool = false
var reward_showing: bool = false

func _ready() -> void:

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	prompt.visible = false
	reward_icon.visible = false

	reward_icon.centered = true

	_position_reward_icon()

	get_viewport().size_changed.connect(_position_reward_icon)

	# Restore previously opened drawer.

	if hidden_drawer != null:
		hidden_drawer.visible = _is_drawer_open()

	_update_prompt()

func _position_reward_icon() -> void:

	reward_icon.position = (
		get_viewport_rect().size / 2
		+ Vector2(0, -100)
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

func _is_drawer_open() -> bool:

	return GameState.is_lock_unlocked(DRAWER_STATE_ID)

func _update_prompt() -> void:

	if not player_in_range or is_busy or reward_showing:
		prompt.visible = false
		return

	if GameState.has_key(dungeon_key_id):
		prompt.visible = false
		return

	if _is_drawer_open():

		prompt.text = "[E] Search"
		prompt.visible = true
		return

	prompt.text = "There seems to be something missing from this desk's mechanism..."
	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:

	if not player_in_range or is_busy or reward_showing:
		return

	if not event.is_action_pressed("interact"):
		return

	if event is InputEventKey and event.echo:
		return

	if GameState.has_key(dungeon_key_id):
		return

	get_viewport().set_input_as_handled()

	if _is_drawer_open():

		await _search_drawer()

	else:

		if GameState.has_item(cog_item_id):
			await _insert_cog()

func _insert_cog() -> void:

	if is_busy:
		return

	if _is_drawer_open():
		return

	if not GameState.has_item(cog_item_id):
		return

	is_busy = true
	prompt.visible = false

	if not GameState.remove_item(cog_item_id, 1):

		is_busy = false
		_update_prompt()
		return

	GameState.set_lock_unlocked(DRAWER_STATE_ID)

	if hidden_drawer != null:
		hidden_drawer.visible = true

	print("Captain's desk mechanism activated!")

	prompt.text = "A hidden drawer has been discovered!"
	prompt.visible = player_in_range

	await get_tree().create_timer(2.0).timeout

	is_busy = false
	_update_prompt()

func _search_drawer() -> void:

	if is_busy:
		return

	if not _is_drawer_open():
		return

	if GameState.has_key(dungeon_key_id):
		return

	is_busy = true
	reward_showing = true
	prompt.visible = false

	GameState.add_key(dungeon_key_id)

	print("Dungeon Key acquired!")

	reward_icon.texture = dungeon_key_texture
	reward_icon.visible = dungeon_key_texture != null
	prompt.text = "Dungeon Key Acquired!"
	prompt.visible = player_in_range

	await get_tree().create_timer(2.5).timeout

	reward_icon.visible = false
	prompt.visible = false

	reward_showing = false
	is_busy = false

	_update_prompt()
