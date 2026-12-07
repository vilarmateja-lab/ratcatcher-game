class_name Player extends CharacterBody2D

var move_speed: float = 140.0
var last_direction: String = "down"

func _ready():
	add_to_group("player")

	if GameState.has_pending_spawn:
		position = GameState.pending_spawn_position
		GameState.has_pending_spawn = false

	$AnimatedSprite2D.play("idle_down")

func _physics_process(_delta):
	var direction: Vector2 = Vector2.ZERO

	direction.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	direction.y = Input.get_action_strength("down") - Input.get_action_strength("up")

	velocity = direction.normalized() * move_speed

	if direction != Vector2.ZERO:

		if abs(direction.x) > abs(direction.y):
			last_direction = "side"
			$AnimatedSprite2D.flip_h = direction.x > 0

		elif direction.y < 0:
			last_direction = "up"
			$AnimatedSprite2D.flip_h = false

		else:
			last_direction = "down"
			$AnimatedSprite2D.flip_h = false

		# Predvajanje animacije hoje
		var walking_animation = "walking_" + last_direction

		if $AnimatedSprite2D.animation != walking_animation:
			$AnimatedSprite2D.play(walking_animation)

	else:
		# Predvajanje idle animacije
		var idle_animation = "idle_" + last_direction

		if $AnimatedSprite2D.animation != idle_animation:
			$AnimatedSprite2D.play(idle_animation)

	move_and_slide()
