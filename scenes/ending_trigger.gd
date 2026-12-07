extends Area2D

@onready var ending_screen: CanvasLayer = $"../EndingScreen"

var ending_triggered: bool = false
var player_in_range: bool = false
var player_body: Node2D = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if ending_screen == null:
		push_error("EndingTrigger: EndingScreen node was not found!")
		return

func _process(_delta: float) -> void:
	if ending_triggered:
		return

	if not player_in_range:
		return

	if not is_instance_valid(player_body):
		player_in_range = false
		player_body = null
		return

	if GameState.dungeon_gate_open:
		_trigger_ending()


func _is_player(body: Node2D) -> bool:
	return (
		body.is_in_group("player")
		or body.name == "player"
		or body.name == "player2"
	)

func _on_body_entered(body: Node2D) -> void:
	if ending_triggered:
		return

	if not _is_player(body):
		return

	player_in_range = true
	player_body = body

	print(
		"EndingTrigger: Player entered. Gate open: ",
		GameState.dungeon_gate_open
	)

	if GameState.dungeon_gate_open:
		_trigger_ending()

func _on_body_exited(body: Node2D) -> void:
	if body != player_body:
		return

	if ending_triggered:
		return

	player_in_range = false
	player_body = null

func _trigger_ending() -> void:
	if ending_triggered:
		return

	if not is_instance_valid(player_body):
		return

	if ending_screen == null:
		push_error("EndingTrigger: EndingScreen reference is missing!")
		return

	ending_triggered = true

	if player_body is CharacterBody2D:
		player_body.velocity = Vector2.ZERO

	player_body.set_physics_process(false)
	player_body.set_process_input(false)
	player_body.set_process_unhandled_input(false)

	set_deferred("monitoring", false)

	print("EndingTrigger: Showing ending screen.")

	get_tree().paused = true
	ending_screen.show_ending()
