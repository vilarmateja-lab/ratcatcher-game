extends Node2D

@onready var hammer_area: Area2D = $hammer
@onready var hammer_sprite: Sprite2D = $hammer/hammer
@onready var hammer_prompt: Label = $hammer/CanvasLayer/Label
@onready var hammer_reward: Sprite2D = $hammer/CanvasLayer/RewardIcon
@onready var hammer_notification: Label = $hammer/CanvasLayer/AcquiredLabel
@onready var nail_area: Area2D = $iron_nail
@onready var nail_sprite: Sprite2D = $iron_nail/iron_nail
@onready var nail_prompt: Label = $iron_nail/CanvasLayer/Label
@onready var nail_reward: Sprite2D = $iron_nail/CanvasLayer/RewardIcon
@onready var nail_notification: Label = $iron_nail/CanvasLayer/AcquiredLabel

var hammer_in_range: bool = false
var nail_in_range: bool = false

var hammer_collected: bool = false
var nail_collected: bool = false

var notification_showing: bool = false
var player_ref: Node2D = null

func _ready() -> void:
	hammer_area.body_entered.connect(_on_hammer_body_entered)
	hammer_area.body_exited.connect(_on_hammer_body_exited)
	nail_area.body_entered.connect(_on_nail_body_entered)
	nail_area.body_exited.connect(_on_nail_body_exited)
	hammer_prompt.visible = false
	nail_prompt.visible = false
	hammer_notification.visible = false
	nail_notification.visible = false
	hammer_reward.visible = false
	nail_reward.visible = false
	hammer_reward.centered = true
	nail_reward.centered = true

	_position_reward_icons()
	get_viewport().size_changed.connect(_position_reward_icons)

	if GameState.has_item(&"hammer"):
		_hide_hammer()

	if GameState.has_item(&"iron_nail"):
		_hide_nail()

func _position_reward_icons() -> void:
	var icon_position: Vector2 = (
		get_viewport_rect().size / 2 + Vector2(0, -110)
	)

	hammer_reward.position = icon_position
	nail_reward.position = icon_position

func _is_player(body: Node2D) -> bool:
	return (
		body.is_in_group("player")
		or body.name == "player"
		or body.name == "player2"
	)

func _on_hammer_body_entered(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_ref = body
	hammer_in_range = true
	_update_prompts()

func _on_hammer_body_exited(body: Node2D) -> void:
	if not _is_player(body):
		return

	hammer_in_range = false
	_clear_player_reference(body)
	_update_prompts()

func _on_nail_body_entered(body: Node2D) -> void:
	if not _is_player(body):
		return

	player_ref = body
	nail_in_range = true
	_update_prompts()

func _on_nail_body_exited(body: Node2D) -> void:
	if not _is_player(body):
		return

	nail_in_range = false
	_clear_player_reference(body)
	_update_prompts()

func _clear_player_reference(body: Node2D) -> void:
	if player_ref == body and not hammer_in_range and not nail_in_range:
		player_ref = null

func _update_prompts() -> void:
	hammer_prompt.visible = false
	nail_prompt.visible = false

	if notification_showing or player_ref == null:
		return

	var can_take_hammer: bool = (
		hammer_in_range and not hammer_collected
	)

	var can_take_nail: bool = (
		nail_in_range and not nail_collected
	)

	if can_take_hammer and can_take_nail:
		var hammer_distance := player_ref.global_position.distance_squared_to(
			hammer_area.global_position
		)

		var nail_distance := player_ref.global_position.distance_squared_to(
			nail_area.global_position
		)

		if hammer_distance <= nail_distance:
			hammer_prompt.text = "[E] Take Hammer"
			hammer_prompt.visible = true
		else:
			nail_prompt.text = "[E] Take Iron Nail"
			nail_prompt.visible = true

	elif can_take_hammer:
		hammer_prompt.text = "[E] Take Hammer"
		hammer_prompt.visible = true

	elif can_take_nail:
		nail_prompt.text = "[E] Take Iron Nail"
		nail_prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if notification_showing or player_ref == null:
		return

	if not event.is_action_pressed("interact"):
		return

	var target := _get_nearest_available_item()

	if target == &"":
		return

	get_viewport().set_input_as_handled()

	if target == &"hammer":
		await _collect_hammer()

	elif target == &"iron_nail":
		await _collect_nail()

func _get_nearest_available_item() -> StringName:
	var can_take_hammer := hammer_in_range and not hammer_collected
	var can_take_nail := nail_in_range and not nail_collected

	if can_take_hammer and can_take_nail:
		var hammer_distance := player_ref.global_position.distance_squared_to(
			hammer_area.global_position
		)

		var nail_distance := player_ref.global_position.distance_squared_to(
			nail_area.global_position
		)

		if hammer_distance <= nail_distance:
			return &"hammer"

		return &"iron_nail"

	if can_take_hammer:
		return &"hammer"

	if can_take_nail:
		return &"iron_nail"

	return &""

func _collect_hammer() -> void:
	if hammer_collected:
		return

	hammer_collected = true
	notification_showing = true

	hammer_prompt.visible = false

	GameState.add_item(&"hammer")

	hammer_sprite.visible = false
	hammer_area.set_deferred("monitoring", false)

	await _show_reward(
		hammer_notification,
		hammer_reward,
		hammer_sprite.texture,
		"Hammer Acquired!"
	)

	notification_showing = false
	_update_prompts()

func _collect_nail() -> void:
	if nail_collected:
		return

	nail_collected = true
	notification_showing = true

	nail_prompt.visible = false

	GameState.add_item(&"iron_nail")

	nail_sprite.visible = false
	nail_area.set_deferred("monitoring", false)

	await _show_reward(
		nail_notification,
		nail_reward,
		nail_sprite.texture,
		"Iron Nail Acquired!"
	)

	notification_showing = false
	_update_prompts()

func _show_reward(
	notification_label: Label,
	reward_icon: Sprite2D,
	item_texture: Texture2D,
	message: String
) -> void:

	print("Notification: ", message)

	reward_icon.texture = item_texture
	reward_icon.visible = item_texture != null

	notification_label.text = message
	notification_label.visible = true

	await get_tree().create_timer(2.5).timeout

	notification_label.visible = false
	reward_icon.visible = false

func _hide_hammer() -> void:
	hammer_collected = true
	hammer_sprite.visible = false
	hammer_prompt.visible = false
	hammer_notification.visible = false
	hammer_reward.visible = false
	hammer_area.monitoring = false

func _hide_nail() -> void:
	nail_collected = true
	nail_sprite.visible = false
	nail_prompt.visible = false
	nail_notification.visible = false
	nail_reward.visible = false
	nail_area.monitoring = false
