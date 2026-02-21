## AssetManager — Named-key asset registry with lazy loading and caching.
## Autoloaded singleton. All asset access flows through here so that
## raw ResourceLoader.load() calls are never scattered across the codebase.
extends Node

## Maps asset keys to their resource paths.
var _registry: Dictionary = {}

## Loaded resource cache, keyed by the same asset key.
var _cache: Dictionary = {}


func _ready() -> void:
	print("[AssetManager] Initialized")


## Register a resource path under a human-readable key.
## The resource is NOT loaded until get_asset() is called (lazy loading).
func register(key: String, path: String) -> void:
	_registry[key] = path


## Return the cached Resource for [param key], loading it on first access.
## Returns [code]null[/code] and pushes a warning if the key is unknown or
## the resource fails to load.
func get_asset(key: String) -> Resource:
	if _cache.has(key):
		return _cache[key]

	if not _registry.has(key):
		push_warning("[AssetManager] Unknown asset key: %s" % key)
		return null

	var path: String = _registry[key]
	var resource: Resource = ResourceLoader.load(path)
	if resource == null:
		push_warning("[AssetManager] Failed to load: %s (%s)" % [key, path])
		return null

	_cache[key] = resource
	return resource


## Batch-preload a list of already-registered keys into the cache.
func preload_assets(keys: PackedStringArray) -> void:
	for key in keys:
		if _registry.has(key) and not _cache.has(key):
			var resource: Resource = ResourceLoader.load(_registry[key])
			if resource:
				_cache[key] = resource
			else:
				push_warning("[AssetManager] Preload failed for key: %s" % key)
		elif not _registry.has(key):
			push_warning("[AssetManager] Cannot preload unregistered key: %s" % key)


## Drop every cached resource so memory can be reclaimed.
func clear_cache() -> void:
	_cache.clear()
