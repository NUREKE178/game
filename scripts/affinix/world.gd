extends Node2D
const Visual = preload("res://scripts/affinix/world_visual.gd")
const Terrain = preload("res://scripts/affinix/terrain.gd")
const Lake = preload("res://scripts/affinix/lake_shape.gd")
## Six fixed regions with authored landmarks and deterministic resource placement.
const CELL := 16
const WIDTH := 120
const HEIGHT := 80
const REGIONS := ["Whispering Forest", "Crystal Lake", "Autumn Valley", "Forgotten Village", "Secret Underground", "Misty Mountains"]
var objects: Array[Dictionary] = []
var animals: Array[Dictionary] = []
var hero: CharacterBody2D
var obstacles: Dictionary = {}
var visuals: Dictionary = {}
var visual_root: Node2D
var building_signature := ""

func _ready() -> void:
	var ground := Terrain.new()
	ground.name = "Terrain"
	add_child(ground)
	build_map()
	AffState.changed.connect(queue_redraw)
	AffState.changed.connect(_sync_obstacles)
	AffState.changed.connect(refresh_visuals)

func region(pos: Vector2) -> String:
	var col := clampi(floori(pos.x / (40.0 * CELL)), 0, 2)
	var row := 1 if pos.y >= 40 * CELL else 0
	return REGIONS[col + row * 3]

func is_water(pos: Vector2) -> bool:
	return Lake.normalized_distance(pos) < 1.0

func add_obj(id: String, kind: String, x: float, y: float) -> void:
	objects.append({"id":id, "kind":kind, "pos":Vector2(x * CELL, y * CELL)})

func build_map() -> void:
	objects.clear()
	add_obj("home", "home", 18, 18)
	add_obj("rowan", "npc", 49, 20)
	add_obj("ada", "npc", 20, 55)
	add_obj("lake", "lake", 51, 20)
	add_obj("note", "note", 25, 55)
	add_obj("board", "board", 24, 58)
	for entry in [["tree",13,18],["tree",23,17],["stone",14,23],["stone",23,23],["berry",16,23],["mushroom",22,25],["branch",17,24],["branch",19,24],["branch",21,24],["leaves",15,25]]:
		add_obj("starter_" + str(objects.size()), str(entry[0]), float(entry[1]), float(entry[2]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 72901
	for y in range(3, HEIGHT - 3, 3):
		for x in range(3, WIDTH - 3, 3):
			if rng.randf() > 0.36 or abs(y - 20) < 2 or abs(y - 60) < 2 or abs(x - 20) < 2 or abs(x - 60) < 2 or abs(x - 100) < 2:
				continue
			var p := Vector2(x * CELL, y * CELL)
			# Keep the original RNG sequence and ID-to-kind mapping across versions.
			var old_water := Vector2((p.x / CELL - 62.0) / 10.0, (p.y / CELL - 20.0) / 8.0)
			if old_water.length_squared() < 1.0:
				continue
			var near_landmark := false
			for o in objects:
				if p.distance_to(o["pos"]) < 28.0:
					near_landmark = true
					break
			if near_landmark:
				continue
			var roll := rng.randf()
			var kind := "tree"
			var biome := region(p)
			if biome == "Misty Mountains":
				kind = "mineral" if roll < 0.55 else "stone"
			elif biome == "Secret Underground":
				kind = "crystal" if roll < 0.45 else "stone"
			elif roll < 0.2:
				kind = "berry"
			elif roll < 0.35:
				kind = "mushroom"
			elif roll < 0.46:
				kind = "branch"
			elif roll < 0.56:
				kind = "leaves"
			elif roll < 0.63:
				kind = "herb"
			add_obj("cell_%d_%d" % [x, y], kind, x, y)
	# Pull the existing stable resource IDs gently toward authored groves, without
	# moving landmarks or creating new blocking collisions. Original IDs/kinds are
	# deliberately retained so depletion and quest progress remain compatible.
	var groves := [Vector2(120,120), Vector2(460,125), Vector2(110,520), Vector2(520,505),
		Vector2(740,125), Vector2(1220,125), Vector2(750,545), Vector2(1200,545),
		Vector2(1370,130), Vector2(1800,135), Vector2(1410,520), Vector2(1810,515),
		Vector2(125,740), Vector2(500,750), Vector2(120,1150), Vector2(500,1140),
		Vector2(720,730), Vector2(1200,750), Vector2(720,1150), Vector2(1200,1140),
		Vector2(1390,750), Vector2(1810,730), Vector2(1400,1150), Vector2(1810,1150)]
	for o in objects:
		if not str(o["id"]).begins_with("cell_"):
			continue
		var original: Vector2 = o["pos"]
		var cell: Vector2 = original / CELL
		if int(AffState.data.get("world_layout", 1)) < 2:
			# This is exactly the position formula used by pre-overhaul saves.
			o["pos"] += Vector2(float(posmod(int(cell.x) * 19 + int(cell.y) * 7, 7)) - 3.0, float(posmod(int(cell.x) * 11 + int(cell.y) * 13, 7)) - 3.0)
			continue
		var closest: Vector2 = groves[0]
		for grove in groves:
			if original.distance_squared_to(grove) < original.distance_squared_to(closest):
				closest = grove
		var jitter := Vector2(float(posmod(int(cell.x) * 19 + int(cell.y) * 7, 9)) - 4.0, float(posmod(int(cell.x) * 11 + int(cell.y) * 13, 9)) - 4.0)
		var delta := (closest - original).limit_length(34.0) + jitter
		var candidate := original + delta
		var allowed: bool = region(candidate) == region(original) and Lake.normalized_distance(candidate) > 1.22 and not get_node("Terrain")._terrain_at(6, candidate)
		if allowed:
			for other in objects:
				if other != o and candidate.distance_to(other["pos"]) < 30.0:
					allowed = false
					break
		o["pos"] = candidate if allowed else original + jitter
		if Lake.normalized_distance(o["pos"]) < 1.10:
			var v: Vector2 = (o["pos"] - Lake.CENTER) / Lake.RADII
			o["pos"] = Lake.point(v.angle(), 1.18).round()
	add_obj("hidden_cache_1", "treasure", 11, 68)
	add_obj("hidden_cache_2", "treasure", 109, 25)
	for i in range(12):
		animals.append({"origin":Vector2(rng.randf_range(40, 1800), rng.randf_range(40, 1200)), "kind":["rabbit", "fox", "bird"][i % 3], "phase":rng.randf_range(0, TAU)})
	_build_collision()

func _build_collision() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	# Concave static polygon uses the same contour as terrain and build checks.
	var water_collision := CollisionPolygon2D.new()
	var points := PackedVector2Array()
	for i in range(96):
		points.append(Lake.point(TAU * float(i) / 96.0))
	water_collision.polygon = points
	body.add_child(water_collision)
	for o in objects:
		if o["kind"] != "tree":
			continue
		var trunk := CollisionShape2D.new()
		var trunk_shape := CircleShape2D.new()
		trunk_shape.radius = 5.0
		trunk.shape = trunk_shape
		trunk.position = o["pos"]
		body.add_child(trunk)
		obstacles[o["id"]] = trunk
	var cabin_shape := RectangleShape2D.new()
	cabin_shape.size = Vector2(48, 25)
	var cabin_collision := CollisionShape2D.new()
	cabin_collision.shape = cabin_shape
	cabin_collision.position = Vector2(18 * CELL, 18 * CELL - 24)
	body.add_child(cabin_collision)
	_sync_obstacles()
	for data in [{"p":Vector2(960,-10),"s":Vector2(1940,20)}, {"p":Vector2(960,1290),"s":Vector2(1940,20)}, {"p":Vector2(-10,640),"s":Vector2(20,1280)}, {"p":Vector2(1930,640),"s":Vector2(20,1280)}]:
		var boundary := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = data["s"]
		boundary.shape = shape
		boundary.position = data["p"]
		body.add_child(boundary)

func _sync_obstacles() -> void:
	for id in obstacles:
		var shape: CollisionShape2D = obstacles[id]
		var until_day := int(AffState.data["depleted"].get(id, 0))
		shape.set_deferred("disabled", until_day > int(AffState.data["day"]))

func active(o: Dictionary) -> bool:
	return int(AffState.data["depleted"].get(o["id"], 0)) <= int(AffState.data["day"])

func nearest(pos: Vector2) -> Dictionary:
	var best := 28.0
	var result: Dictionary = {}
	for o in objects:
		if not active(o):
			continue
		var distance: float = pos.distance_to(o["pos"])
		if distance < best:
			best = distance
			result = o
	return result

func attach_visuals(root: Node2D) -> void:
	visual_root = root
	for o in objects:
		var sprite := Visual.new()
		sprite.setup(o, self)
		root.add_child(sprite)
		visuals[o["id"]] = sprite
	# Hand-composed beds: small uneven clusters, leaving paths and clearings legible.
	var beds := [Vector2(196,260), Vector2(395,365), Vector2(120,535), Vector2(495,125),
		Vector2(745,170), Vector2(805,420), Vector2(1192,414), Vector2(1160,137),
		Vector2(1380,245), Vector2(1760,150), Vector2(1460,525), Vector2(1830,465),
		Vector2(112,740), Vector2(417,833), Vector2(520,1120), Vector2(128,1125),
		Vector2(730,780), Vector2(1160,775), Vector2(735,1130), Vector2(1180,1140),
		Vector2(1390,770), Vector2(1780,800), Vector2(1430,1140), Vector2(1810,1100)]
	var offsets := [Vector2(-7,3), Vector2(4,-4), Vector2(12,5)]
	for i in range(beds.size()):
		for j in range(offsets.size()):
			var p: Vector2 = beds[i] + offsets[j]
			if is_water(p):
				continue
			var flower := Visual.new()
			flower.setup({"id":"bed_%d_%d" % [i,j], "kind":"flower", "pos":p}, self)
			root.add_child(flower)
	# Irregular, clustered shoreline groups, with an open approach at the west.
	var reed_angles := [0.16,0.24,0.31,0.85,0.92,1.02,1.80,1.87,1.95,4.15,4.22,4.30,5.02,5.10,5.82,5.92]
	for i in range(reed_angles.size()):
		var reed := Visual.new()
		reed.setup({"id":"reed_%d" % i, "kind":"reed", "pos":Lake.point(reed_angles[i], 1.10)}, self)
		root.add_child(reed)
	for i in range(9):
		var angle: float = [0.54,0.61,1.47,1.56,2.22,3.85,4.73,5.31,5.39][i]
		var shore_rock := Visual.new()
		shore_rock.setup({"id":"shore_rock_%d" % i, "kind":"story_stone", "pos":Lake.point(angle, 1.15)}, self)
		root.add_child(shore_rock)
	# A silent, abandoned shore rest: cold stone ring and logs, no free buildable fire.
	for entry in [["story_stone",Vector2(818,421)], ["story_stone",Vector2(837,421)],
		["story_log",Vector2(809,438)], ["story_log",Vector2(845,437)]]:
		var detail := Visual.new()
		detail.setup({"id":"shore_camp_%d" % root.get_child_count(), "kind":entry[0], "pos":entry[1]}, self)
		root.add_child(detail)
	# Fallen wood at selected old groves across the map, not as free pickups.
	var log_targets := [Vector2(120,120),Vector2(460,125),Vector2(110,520),Vector2(750,125),
		Vector2(1200,545),Vector2(1410,520),Vector2(120,740),Vector2(500,1140),
		Vector2(720,750),Vector2(1200,1140),Vector2(1390,750),Vector2(1810,1150)]
	var used_trees: Dictionary = {}
	for target in log_targets:
		var chosen: Dictionary = {}
		var best := 150.0
		for o in objects:
			if o["kind"] != "tree" or used_trees.has(o["id"]):
				continue
			var distance: float = target.distance_to(o["pos"])
			if distance < best:
				chosen = o
				best = distance
		if not chosen.is_empty():
			used_trees[chosen["id"]] = true
			var log := Visual.new()
			log.setup({"id":"old_log_" + str(chosen["id"]), "kind":"story_log", "pos":chosen["pos"] + Vector2(22, 8)}, self)
			root.add_child(log)
	for data in animals:
		var animal := Visual.new()
		animal.setup(data, self, false, true)
		root.add_child(animal)
	# Buildings must share the same y-sort parent as characters and foliage.
	refresh_visuals()

func refresh_visuals() -> void:
	if not is_instance_valid(visual_root):
		return
	for o in objects:
		var item: Node2D = visuals.get(o["id"])
		if is_instance_valid(item):
			item.visible = active(o)
	var signature := JSON.stringify(AffState.data["buildings"])
	if signature == building_signature:
		return
	building_signature = signature
	for child in visual_root.get_children():
		if child.has_meta("aff_building"):
			visual_root.remove_child(child)
			child.queue_free()
	for building in AffState.data["buildings"]:
		var sprite := Visual.new()
		var descriptor: Dictionary = building.duplicate()
		descriptor["pos"] = Vector2(float(building["x"]), float(building["y"]))
		sprite.setup(descriptor, self, true)
		sprite.set_meta("aff_building", true)
		visual_root.add_child(sprite)
