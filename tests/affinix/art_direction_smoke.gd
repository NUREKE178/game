extends SceneTree
## Data/physics checks only, not a substitute for renderer-backed visual review.
func _initialize() -> void:
	call_deferred("_run")

func _fingerprint(objects: Array) -> String:
	var rows := []
	for o in objects:
		rows.append([o.id, o.kind, o.pos.x, o.pos.y])
	return JSON.stringify(rows).sha256_text()

func _water_collision_at(world: Node2D, water_shape: CollisionPolygon2D, point: Vector2) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = 1
	for hit in world.get_world_2d().direct_space_state.intersect_point(query, 32):
		var body = hit.collider
		if body is CollisionObject2D:
			var owner_id: int = body.shape_find_owner(hit.shape)
			if body.shape_owner_get_owner(owner_id) == water_shape:
				return true
	return false

func _run() -> void:
	var state = root.get_node("AffState")
	var lake = load("res://scripts/affinix/lake_shape.gd")
	var previous: Dictionary = state.data.duplicate(true)
	state.new_game()
	# Saves without the new layout flag must keep the old resource positions/IDs.
	state.data.erase("world_layout")
	var old = load("res://scripts/affinix/world.gd").new()
	root.add_child(old)
	await process_frame
	assert(old.objects.size() == 304)
	assert(_fingerprint(old.objects) == "21cef07a5d7dad8d3b3503b4da3e9a5dc65a1bfbb50215ef470f5808cb6fec8b")
	var legacy_identity := []
	for o in old.objects:
		legacy_identity.append([o.id, o.kind])
	assert(is_equal_approx(lake.radius_at(0.7), 1.0))
	old.queue_free()
	await process_frame
	state.new_game()
	var world = load("res://scripts/affinix/world.gd").new()
	root.add_child(world)
	await process_frame
	assert(world.objects.size() == 304)
	for i in range(world.objects.size()):
		assert([world.objects[i].id, world.objects[i].kind] == legacy_identity[i])
	assert(not is_equal_approx(lake.radius_at(0.7), 1.0))
	var polygon := PackedVector2Array()
	for i in range(96):
		polygon.append(lake.point(TAU * float(i) / 96.0))
	for i in range(96):
		var angle := TAU * (float(i) + 0.5) / 96.0
		assert(world.is_water(lake.point(angle, 0.97)))
		assert(not world.is_water(lake.point(angle, 1.03)))
		assert(Geometry2D.is_point_in_polygon(lake.point(angle, 0.97), polygon))
		assert(not Geometry2D.is_point_in_polygon(lake.point(angle, 1.03), polygon))
	var water_shape: CollisionPolygon2D = null
	for child in world.get_children():
		if child is StaticBody2D:
			for shape in child.get_children():
				if shape is CollisionPolygon2D:
					water_shape = shape
	assert(water_shape != null)
	assert(water_shape.polygon == polygon)
	await physics_frame
	await physics_frame
	for i in range(16):
		var angle := TAU * (float(i) + 0.5) / 16.0
		assert(_water_collision_at(world, water_shape, lake.point(angle, 0.96)))
		assert(not _water_collision_at(world, water_shape, lake.point(angle, 1.04)))
	for o in world.objects:
		if str(o.id).begins_with("cell_"):
			assert(not world.is_water(o.pos))
	world.queue_free()
	await process_frame
	state.data = previous
	print("AFFINIX art-direction and legacy-layout checks passed")
	quit(0)
