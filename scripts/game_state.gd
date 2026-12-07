extends Node

signal skills_changed
signal skill_unlocked(skill_id: StringName)
signal item_quantity_changed(item_id: StringName, new_quantity: int)

var has_pending_spawn: bool = false
var pending_spawn_position: Vector2 = Vector2.ZERO
var treasure_chest_open: bool = false
var noble_room_unlocked: bool = false
var noble_room_open: bool = false
var wardrobe_open: bool = false
var common_chest_open: bool = false
var tongs_drawer_searched: bool = false
var backpack_note_pending: bool = false
var backpack_searched: bool = false
var nightstand_searched: bool = false
var globe_repaired: bool = false
var secret_passage_open: bool = false
var kitchen_door_open: bool = false
var dining_door_open: bool = false
var common_door_open: bool = false
var bedroom_door_open: bool = false
var dungeon_gate_unlocked: bool = false
var dungeon_gate_open: bool = false
var fireplace_extinguished: bool = false
var fireplace_searched: bool = false
var fireplace_hint_seen: bool = false
var collected_keys: Array[StringName] = []
var collected_items: Array[StringName] = []
var item_quantities: Dictionary = {}

const VALID_SKILLS = [
	&"lockpicking",
	&"skeleton_key",
	&"true_sight",
	&"night_vision"
]

var unlocked_skills: Array[StringName] = []
var active_skill_1: StringName = &""
var active_skill_2: StringName = &""
var memory_stone_found: bool = false

func unlock_skill(skill_id: StringName) -> bool:
	if not VALID_SKILLS.has(skill_id):
		push_warning("Unknown skill: " + str(skill_id))
		return false

	if unlocked_skills.has(skill_id):
		return false

	unlocked_skills.append(skill_id)

	skill_unlocked.emit(skill_id)
	skills_changed.emit()

	print("Skill unlocked: ", skill_id)

	return true

func has_skill(skill_id: StringName) -> bool:
	return unlocked_skills.has(skill_id)

func equip_skill(slot: int, skill_id: StringName) -> bool:
	if not has_skill(skill_id):
		return false

	if slot == 1:
		if active_skill_2 == skill_id:
			return false

		active_skill_1 = skill_id

	elif slot == 2:
		if not memory_stone_found:
			return false

		if active_skill_1 == skill_id:
			return false

		active_skill_2 = skill_id

	else:
		push_warning("Invalid skill slot!")
		return false

	skills_changed.emit()

	print("Equipped skill: ", skill_id, " in slot ", slot)

	return true

func clear_skill_slot(slot: int) -> void:
	if slot == 1:
		active_skill_1 = &""

	elif slot == 2:
		active_skill_2 = &""

	skills_changed.emit()

func get_active_skill(slot: int) -> StringName:
	if slot == 1:
		return active_skill_1

	if slot == 2:
		return active_skill_2

	return &""

func has_active_skill(skill_id: StringName) -> bool:
	return (
		active_skill_1 == skill_id
		or active_skill_2 == skill_id
	)


func get_max_active_skill_slots() -> int:
	return 2 if memory_stone_found else 1

func get_skill_book_title(skill_id: StringName) -> String:
	match skill_id:
		&"lockpicking":
			return "The Locked Room"

		&"skeleton_key":
			return "The Nightingales"

		&"true_sight":
			return "The All-Seeing Eye"

		&"night_vision":
			return "Candlelight"

	return "Unknown Book"

func get_skill_description(skill_id: StringName) -> String:
	match skill_id:
		&"lockpicking":
			return "The art of Lockpicking is used to open locked doors and containers faster and with fewer broken lockpicks."

		&"skeleton_key":
			return "The power of the Skeleton's Key is very simple, indeed. With it, any non-magically locked door or chest is instantly accessible to even the clumsiest of lockpickers."

		&"true_sight":
			return "When invoked, True Sight reveals hidden objects, secret mechanisms, and important clues that would otherwise remain unseen."

		&"night_vision":
			return "When cast, Candlelight produces a hovering orb of light that follows the caster, staying luminous."

	return ""

func obtain_memory_stone() -> void:
	if memory_stone_found:
		return

	memory_stone_found = true
	add_item(&"memory_stone")

	skills_changed.emit()

	print("Memory Stone acquired! Second skill slot unlocked.")

var unlocked_locks: Array[StringName] = []
var opened_doors: Array[StringName] = []

func is_lock_unlocked(lock_id: StringName) -> bool:
	return unlocked_locks.has(lock_id)

func set_lock_unlocked(lock_id: StringName) -> void:
	if lock_id == &"":
		return

	if not unlocked_locks.has(lock_id):
		unlocked_locks.append(lock_id)

func is_door_open(door_id: StringName) -> bool:
	return opened_doors.has(door_id)

func set_door_open(door_id: StringName) -> void:
	if door_id == &"":
		return

	if not opened_doors.has(door_id):
		opened_doors.append(door_id)

func add_key(key_id: StringName) -> void:
	if not collected_keys.has(key_id):
		collected_keys.append(key_id)

func has_key(key_id: StringName) -> bool:
	return collected_keys.has(key_id)

func add_item(item_id: StringName, amount: int = 1) -> void:
	if item_id == &"" or amount <= 0:
		return

	var new_count: int = get_item_count(item_id) + amount

	item_quantities[item_id] = new_count

	if not collected_items.has(item_id):
		collected_items.append(item_id)

	item_quantity_changed.emit(item_id, new_count)

	print(
		"Added ", amount, "x ", item_id,
		" | Total: ", new_count
	)

func has_item(item_id: StringName) -> bool:
	return get_item_count(item_id) > 0

func get_item_count(item_id: StringName) -> int:
	if item_quantities.has(item_id):
		return int(item_quantities[item_id])

	# Backward compatibility with previously collected items.

	if collected_items.has(item_id):
		return 1

	return 0

func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if item_id == &"" or amount <= 0:
		return false

	var current_count: int = get_item_count(item_id)

	if current_count < amount:
		return false

	var remaining: int = current_count - amount

	if remaining == 0:
		item_quantities.erase(item_id)
		collected_items.erase(item_id)

	else:
		item_quantities[item_id] = remaining

	item_quantity_changed.emit(item_id, remaining)

	print(
		"Removed ", amount, "x ", item_id,
		" | Remaining: ", remaining
	)

	return true
