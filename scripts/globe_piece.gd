extends Area2D

const ITEM_ID: StringName = &"globe_piece"

@onready var prompt: Label = $CanvasLayer/CenterContainer/VBoxContainer/Label
@onready var item_icon: TextureRect = $CanvasLayer/CenterContainer/VBoxContainer/KeyIcon
@onready var shimmer: AnimatedSprite2D = $Shimmer

var player_in_range: bool = false
var collected: bool = false

func _ready() -> void:
	prompt.text = "[E] Pick Up"
	prompt.visible = false
	item_icon.visible = false

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if GameState.has_item(ITEM_ID):
		queue_free()
		return

	shimmer.visible = true
	shimmer.play("shimmer")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not collected:
		player_in_range = true
		prompt.text = "[E] Pick Up"
		prompt.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or collected:
		return

	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_collect_item()

func _collect_item() -> void:
	collected = true

	GameState.add_item(ITEM_ID)
	monitoring = false

	shimmer.stop()
	shimmer.visible = false

	prompt.text = "Globe Piece Acquired!"
	prompt.visible = true
	item_icon.visible = true

	print("Globe Piece Acquired!")

	await get_tree().create_timer(2.5).timeout

	queue_free()
