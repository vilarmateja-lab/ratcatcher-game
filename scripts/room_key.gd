extends Area2D

const KEY_ID: StringName = &"room_key"

@onready var prompt: Label = $CanvasLayer/CenterContainer/VBoxContainer/Label
@onready var key_icon: TextureRect = $CanvasLayer/CenterContainer/VBoxContainer/KeyIcon
@onready var shimmer: AnimatedSprite2D = $Shimmer

var player_in_range: bool = false
var collected: bool = false

func _ready() -> void:
	prompt.text = "[E] Inspect"
	prompt.visible = false
	key_icon.visible = false

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if GameState.has_key(KEY_ID):
		queue_free()
		return

	shimmer.visible = true
	shimmer.play("shimmer")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not collected:
		player_in_range = true
		prompt.text = "[E] Inspect"
		prompt.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact") and not collected:
		get_viewport().set_input_as_handled()
		_collect_key()

func _collect_key() -> void:
	collected = true

	GameState.add_key(KEY_ID)

	monitoring = false

	shimmer.stop()
	shimmer.visible = false

	prompt.text = "Room Key Acquired!"
	prompt.visible = true
	key_icon.visible = true

	print("Room Key Acquired!")

	await get_tree().create_timer(2.5).timeout

	queue_free()
