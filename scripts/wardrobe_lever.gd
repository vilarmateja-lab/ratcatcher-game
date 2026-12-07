extends Area2D

@onready var lever_animation: AnimatedSprite2D = $lever_animation
@onready var prompt_label: Label = $CanvasLayer/CenterContainer/Label
@onready var wardrobe_animation: AnimatedSprite2D = $"../wardrobe_animation"
@onready var blocker_shape: CollisionShape2D = $"../WardrobeBlocker/CollisionShape2D"

var player_in_range: bool = false
var activating: bool = false

func _ready() -> void:
	prompt_label.text = "[E] Pull Lever"
	prompt_label.visible = false

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	lever_animation.animation_finished.connect(_on_lever_animation_finished)
	wardrobe_animation.animation_finished.connect(_on_wardrobe_animation_finished)

	lever_animation.stop()
	lever_animation.animation = "pull"
	lever_animation.frame = 0

	wardrobe_animation.stop()
	wardrobe_animation.animation = "default"
	wardrobe_animation.frame = 0

	if GameState.wardrobe_open:
		_set_open_state()
	else:
		blocker_shape.disabled = false
		_update_prompt()

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range:
		return

	if activating or GameState.wardrobe_open:
		return

	# Aktivacija z E
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_E:
			get_viewport().set_input_as_handled()
			_activate_lever()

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
	_update_prompt()

func _update_prompt() -> void:
	prompt_label.visible = (
		player_in_range
		and not activating
		and not GameState.wardrobe_open
	)

func _activate_lever() -> void:
	activating = true
	prompt_label.visible = false

	lever_animation.play("pull")

func _on_lever_animation_finished() -> void:
	if not activating:
		return

	if lever_animation.animation != "pull":
		return

	wardrobe_animation.frame = 0
	wardrobe_animation.play("default")

func _on_wardrobe_animation_finished() -> void:
	if not activating:
		return

	if wardrobe_animation.animation != "default":
		return

	wardrobe_animation.stop()
	wardrobe_animation.frame = (
		wardrobe_animation.sprite_frames.get_frame_count("default") - 1
	)

	GameState.wardrobe_open = true

	blocker_shape.set_deferred("disabled", true)

	activating = false
	_update_prompt()

func _set_open_state() -> void:
	wardrobe_animation.stop()
	wardrobe_animation.animation = "default"
	wardrobe_animation.frame = (
		wardrobe_animation.sprite_frames.get_frame_count("default") - 1
	)

	lever_animation.stop()
	lever_animation.animation = "pull"
	lever_animation.frame = (
		lever_animation.sprite_frames.get_frame_count("pull") - 1
	)

	blocker_shape.set_deferred("disabled", true)
	prompt_label.visible = false
