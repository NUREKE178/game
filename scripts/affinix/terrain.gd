extends Node2D
## Layered corner-autotiled terrain. Each layer uses the same four-corner atlas
## and matching Godot terrain metadata; shared vertex samples guarantee seams agree.
const Lake = preload("res://scripts/affinix/lake_shape.gd")
const ATLAS = preload("res://assets/affinix/moss/terrain.png")
const LAKE_ATLAS = preload("res://assets/affinix/moss/lake_edges.png")
const CELL := 16
const WIDTH := 120
const HEIGHT := 80
const LAYER_NAMES := ["Grass", "Autumn", "Village", "Cave", "Mountain", "Shore", "Dirt", "Water", "Stone", "ForestFloor"]
const BITS := [TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER, TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER]
# Explicit landmark-to-landmark routes. The lake is skirted, never crossed.
const ROUTES := [
	[Vector2(0,350), Vector2(120,350), Vector2(200,340), Vector2(288,320), Vector2(410,335), Vector2(540,300), Vector2(690,310), Vector2(816,320)],
	[Vector2(816,320), Vector2(813,380), Vector2(850,462), Vector2(965,482), Vector2(1105,470), Vector2(1190,416), Vector2(1190,342), Vector2(1310,320), Vector2(1450,302), Vector2(1600,325), Vector2(1760,310), Vector2(1920,350)],
	[Vector2(288,320), Vector2(295,430), Vector2(355,510), Vector2(325,640), Vector2(305,755), Vector2(320,880), Vector2(315,960), Vector2(285,1100), Vector2(320,1280)],
	[Vector2(0,990), Vector2(140,970), Vector2(315,960), Vector2(470,935), Vector2(620,960), Vector2(780,970), Vector2(950,950), Vector2(1100,975), Vector2(1280,945), Vector2(1440,950), Vector2(1600,960), Vector2(1760,980), Vector2(1920,955)],
	[Vector2(965,482), Vector2(930,600), Vector2(970,735), Vector2(950,855), Vector2(950,950), Vector2(975,1090), Vector2(945,1280)],
	[Vector2(1600,0), Vector2(1580,150), Vector2(1600,325), Vector2(1570,460), Vector2(1610,620), Vector2(1585,780), Vector2(1600,960), Vector2(1580,1100), Vector2(1620,1280)]
]

var layers: Array[TileMapLayer] = []
var vertex_cache: Array[PackedByteArray] = []
var tileset: TileSet
var elapsed := 0.0
var ripple_refresh := 0.0
var shore_detail: TileMapLayer
var water_detail: TileMapLayer

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_tileset()
	_cache_vertices()
	for row in range(LAYER_NAMES.size()):
		var layer := TileMapLayer.new()
		layer.name = LAYER_NAMES[row]
		layer.navigation_enabled = false # These decorative tiles carry no navigation polygons.
		layer.tile_set = tileset
		layer.position = Vector2(8, 8)
		add_child(layer)
		layers.append(layer)
	for y in range(HEIGHT):
		for x in range(WIDTH):
			var cell := Vector2i(x, y)
			var v := posmod(x * 13 + y * 7 + int(x / 4) * 3, 4)
			layers[0].set_cell(cell, 0, Vector2i(16 + v, 0))
			for row in range(1, LAYER_NAMES.size()):
				if row in [5, 7]:
					continue
				var mask := _mask(row, x, y)
				if mask == 0:
					continue
				var tile := 16 + v if mask == 15 else mask
				layers[row].set_cell(cell, 0, Vector2i(tile, row))
	_build_lake_layers()
	var water_fx := Node2D.new()
	water_fx.name = "WaterRipples"
	water_fx.set_script(load("res://scripts/affinix/water_fx.gd"))
	add_child(water_fx)

func _build_lake_layers() -> void:
	var lake_set := TileSet.new()
	lake_set.tile_size = Vector2i(4, 4)
	var source := TileSetAtlasSource.new()
	source.texture = LAKE_ATLAS
	source.texture_region_size = Vector2i(4, 4)
	lake_set.add_source(source, 0)
	for row in range(2):
		lake_set.add_terrain_set()
		lake_set.set_terrain_set_mode(row, TileSet.TERRAIN_MODE_MATCH_CORNERS)
		lake_set.add_terrain(row)
		lake_set.set_terrain_name(row, 0, "Sand" if row == 0 else "Water")
		for col in range(1, 16):
			var coords := Vector2i(col, row)
			source.create_tile(coords)
			var data := source.get_tile_data(coords, 0)
			data.terrain_set = row
			data.terrain = 0 if _bit_count(col) >= 2 else -1
			for i in range(4):
				data.set_terrain_peering_bit(BITS[i], 0 if col & (1 << i) else -1)
	shore_detail = TileMapLayer.new()
	shore_detail.name = "ShoreDetail"
	shore_detail.navigation_enabled = false
	shore_detail.tile_set = lake_set
	shore_detail.position = Vector2(2,2)
	add_child(shore_detail)
	water_detail = TileMapLayer.new()
	water_detail.name = "LakeDetail"
	water_detail.navigation_enabled = false
	water_detail.tile_set = lake_set
	water_detail.position = Vector2(2,2)
	add_child(water_detail)
	for y in range(38, 123):
		for x in range(198, 299):
			for row in range(2):
				var mask := _lake_mask(x, y, 1.16 if row == 0 else 1.0)
				if mask != 0:
					(shore_detail if row == 0 else water_detail).set_cell(Vector2i(x,y), 0, Vector2i(mask,row))

func _lake_mask(x: int, y: int, radius: float) -> int:
	var corners := [Vector2(x, y), Vector2(x + 1, y), Vector2(x + 1, y + 1), Vector2(x, y + 1)]
	var result := 0
	for i in range(4):
		var p: Vector2 = corners[i] * 4.0
		if Lake.normalized_distance(p) < radius:
			result |= 1 << i
	return result

func _build_tileset() -> void:
	tileset = TileSet.new()
	tileset.tile_size = Vector2i(CELL, CELL)
	var source := TileSetAtlasSource.new()
	source.texture = ATLAS
	source.texture_region_size = Vector2i(CELL, CELL)
	tileset.add_source(source, 0)
	for row in range(LAYER_NAMES.size()):
		tileset.add_terrain_set()
		tileset.set_terrain_set_mode(row, TileSet.TERRAIN_MODE_MATCH_CORNERS)
		tileset.add_terrain(row)
		tileset.set_terrain_name(row, 0, LAYER_NAMES[row])
		for col in range(1, 20):
			var atlas_coords := Vector2i(col, row)
			source.create_tile(atlas_coords)
			var tile := source.get_tile_data(atlas_coords, 0)
			var mask := 15 if col >= 16 else col
			tile.terrain_set = row
			tile.terrain = 0 if _bit_count(mask) >= 2 else -1
			for i in range(4):
				tile.set_terrain_peering_bit(BITS[i], 0 if mask & (1 << i) else -1)

func _bit_count(mask: int) -> int:
	var count := 0
	for i in range(4):
		if mask & (1 << i):
			count += 1
	return count

func _cache_vertices() -> void:
	# Adjacent cells share corners. Sample once rather than repeating route and
	# biome calculations four times per cell, keeping world startup responsive.
	vertex_cache.clear()
	for row in range(LAYER_NAMES.size()):
		var values := PackedByteArray()
		values.resize((WIDTH + 1) * (HEIGHT + 1))
		if row > 0:
			for y in range(HEIGHT + 1):
				for x in range(WIDTH + 1):
					values[y * (WIDTH + 1) + x] = 1 if _terrain_at(row, Vector2(x * CELL, y * CELL)) else 0
		vertex_cache.append(values)

func _mask(row: int, x: int, y: int) -> int:
	var result := 0
	var corners := [Vector2i(x, y), Vector2i(x + 1, y), Vector2i(x + 1, y + 1), Vector2i(x, y + 1)]
	for i in range(4):
		var c: Vector2i = corners[i]
		var filled := false
		if vertex_cache.size() == LAYER_NAMES.size() and c.x >= 0 and c.x <= WIDTH and c.y >= 0 and c.y <= HEIGHT:
			filled = vertex_cache[row][c.y * (WIDTH + 1) + c.x] != 0
		else:
			filled = _terrain_at(row, Vector2(c) * CELL)
		if filled:
			result |= 1 << i
	return result

func _terrain_at(row: int, p: Vector2) -> bool:
	# Broad bands follow the original region layout but meander at their edges.
	var x1 := 640.0 + sin(p.y / 100.0) * 52.0 + sin(p.y / 47.0) * 14.0
	var x2 := 1280.0 + sin(p.y / 110.0 + 1.2) * 57.0 + sin(p.y / 53.0) * 15.0
	var y1 := 640.0 + sin(p.x / 130.0) * 46.0 + sin(p.x / 57.0) * 14.0
	var lake := Lake.normalized_distance(p)
	match row:
		1: return p.x >= x2 and p.y < y1
		2: return p.x < x1 and p.y >= y1
		3: return p.x >= x1 and p.x < x2 and p.y >= y1
		4: return p.x >= x2 and p.y >= y1
		5: return lake < 1.16
		6: return lake >= 1.16 and (_near_path(p) or p.distance_to(Vector2(288, 320)) < 35.0)
		7: return lake < 1.0
		8: return p.x > x2 and p.y > y1 and sin(p.x / 47.0) + cos(p.y / 61.0) > 1.2
		9:
			var shade := sin(p.x / 82.0) + cos(p.y / 91.0) + 0.5 * sin((p.x + p.y) / 53.0)
			return p.x < x1 and p.y < y1 and p.distance_to(Vector2(288, 288)) > 105.0 and lake > 1.2 and not _terrain_at(6, p) and shade > 0.65
	return false

func _near_path(p: Vector2) -> bool:
	for route in ROUTES:
		for i in range(route.size() - 1):
			var a: Vector2 = route[i]
			var b: Vector2 = route[i + 1]
			# Cheap rejection matters: the sampler runs at every shared tile corner.
			if p.x < minf(a.x, b.x) - 19.0 or p.x > maxf(a.x, b.x) + 19.0 or p.y < minf(a.y, b.y) - 19.0 or p.y > maxf(a.y, b.y) + 19.0:
				continue
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < 19.0 * 19.0:
				return true
	return false
