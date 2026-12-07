extends Area2D

@onready var prompt: Label = $CanvasLayer/CenterContainer/Label
@onready var banner_animation: AnimatedSprite2D = $BannerAnimation
@onready var blocker_shape: CollisionShape2D = $PassageBlockade/CollisionShape2D

var player_in_range: bool = false
var is_opening: bool = false

func _ready() -> void:
	prompt.text = "Some kind of contraption is blocking the way"
	prompt.visible = false

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	banner_animation.animation = &"roll_up"
	banner_animation.stop()
	banner_animation.visible = true

	if GameState.secret_passage_open:
		var last_frame = banner_animation.sprite_frames.get_frame_count("roll_up") - 1
		banner_animation.frame = last_frame

		blocker_shape.disabled = true
		monitoring = false
		prompt.visible = false

	else:
		banner_animation.frame = 0
		blocker_shape.disabled = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true

		if not GameState.secret_passage_open and not is_opening:
			prompt.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		prompt.visible = false

func open_passage() -> void:
	if GameState.secret_passage_open or is_opening:
		return

	is_opening = true
	prompt.visible = false

	banner_animation.visible = true
	banner_animation.play("roll_up")

	await banner_animation.animation_finished

	banner_animation.stop()
	banner_animation.frame = banner_animation.sprite_frames.get_frame_count("roll_up") - 1

	blocker_shape.set_deferred("disabled", true)

	GameState.secret_passage_open = true

	monitoring = false

	is_opening = false

	print("Secret passage opened!")
