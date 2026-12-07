extends Area2D

const ITEM_ID: StringName = &"globe_piece"

@export var complete_globe_texture: Texture2D
@onready var globe_sprite: Sprite2D = $GlobeSprite
@onready var prompt: Label = $CanvasLayer/CenterContainer/Label

var player_in_range: bool = false
var is_busy: bool = false

func _ready() -> void:
	prompt.visible = false

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if GameState.globe_repaired:
		if complete_globe_texture != null:
			globe_sprite.texture = complete_globe_texture
		else:
			push_error("Complete globe texture is not assigned!")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		prompt.visible = false

func _update_prompt() -> void:
	if not player_in_range or is_busy or GameState.globe_repaired:
		prompt.visible = false
		return

	if GameState.has_item(ITEM_ID):
		prompt.text = "[E] Insert Piece"
	else:
		prompt.text = "[E] Inspect"

	prompt.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or is_busy:
		return

	if GameState.globe_repaired:
		return

	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()

		if GameState.has_item(ITEM_ID):
			await _insert_piece()
		else:
			await _inspect_globe()

func _inspect_globe() -> void:
	is_busy = true

	prompt.text = "The globe is missing a piece"
	prompt.visible = true

	await get_tree().create_timer(2.5).timeout

	is_busy = false
	_update_prompt()

func _insert_piece() -> void:
	if complete_globe_texture == null:
		push_error("Complete globe texture is not assigned!")
		return

	if not GameState.has_item(ITEM_ID):
		return

	is_busy = true
	prompt.visible = false

	GameState.remove_item(ITEM_ID)

	GameState.globe_repaired = true

	globe_sprite.texture = complete_globe_texture

	prompt.text = "Globe Repaired!"
	prompt.visible = true

	print("Globe Repaired!")

	await get_tree().create_timer(1.5).timeout
	prompt.visible = false

	var passage = get_tree().current_scene.get_node_or_null("secret_passage")

	if passage == null:
		push_error("Secret passage node was not found!")
	else:
		await passage.call("open_passage")

	is_busy = false
	_update_prompt()
