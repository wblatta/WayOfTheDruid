class_name InventorySystem
extends Node

var items: Array[String] = []


func _ready() -> void:
	EventBus.inventory_item_added.connect(_on_item_added)
	EventBus.inventory_item_removed.connect(_on_item_removed)
	EventBus.inventory_item_used.connect(_on_item_used)
	print("[InventorySystem] Initialized")


func _on_item_added(id) -> void:
	# TODO: Handle external item added events
	pass


func _on_item_removed(id) -> void:
	# TODO: Handle external item removed events
	pass


func _on_item_used(id) -> void:
	# TODO: Handle external item used events
	pass


func add_item(id: String) -> void:
	# TODO: Add item to inventory, emit inventory_item_added
	pass


func remove_item(id: String) -> void:
	# TODO: Remove item from inventory, emit inventory_item_removed
	pass


func has_item(id: String) -> bool:
	# TODO: Check if item exists in inventory
	return id in items


func use_item(id: String) -> void:
	# TODO: Apply item effect, emit inventory_item_used
	pass


func get_items() -> Array:
	# TODO: Return copy of items array
	return items.duplicate()
