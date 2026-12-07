extends Area2D

@export_file("*.tscn") var target_scene_path: String
@export var target_spawn_marker_path: String

var transitioning: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if transitioning:
		return

	var is_player: bool = (
		body.is_in_group("player")
		or body.name == "player"
		or body.name == "player2"
	)

	if not is_player:
		return

	if target_scene_path.is_empty():
		push_warning("Target scene is not assigned!")
		return

	if target_spawn_marker_path.is_empty():
		push_warning("Target spawn marker is not assigned!")
		return

	transitioning = true

	var packed_scene := load(target_scene_path) as PackedScene

	if packed_scene == null:
		push_error("Could not load target scene!")
		transitioning = false
		return

	var preview_scene := packed_scene.instantiate()

	var marker := preview_scene.get_node_or_null(
		target_spawn_marker_path
	) as Node2D

	if marker == null:
		push_error(
			"Spawn node '%s' was not found or is not a Node2D in %s!"
			% [str(target_spawn_marker_path), target_scene_path]
		)

		preview_scene.free()
		transitioning = false
		return

	GameState.pending_spawn_position = marker.position
	GameState.has_pending_spawn = true

	preview_scene.free()

	get_tree().call_deferred(
		"change_scene_to_file",
		target_scene_path
	)
