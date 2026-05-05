extends Node2D

@export var floor_atlas: Vector2i = Vector2i(7, 7)
@export var block_atlas: Vector2i = Vector2i(7, 0)
@export var mine_half_width: int = 50
@export var initial_depth: int = 30
@export var lookahead_rows: int = 20
@export var player: CharacterBody2D
@export_range(0.0, 1.0) var ore_percent: float = 0.2

@onready var floor_layer: TileMapLayer = $UndergroundFloorLayer
@onready var block_layer: TileMapLayer = $BreakableBlockLayer

var room_rect: Rect2i
var lowest_generated_y: int
var block_health: Dictionary = {}

func _ready() -> void:
	room_rect = floor_layer.get_used_rect()
	lowest_generated_y = room_rect.position.y - 1
	var bottom = room_rect.end.y + initial_depth
	for y in range(room_rect.position.y, bottom):
		_generate_row(y)

func _process(_delta: float) -> void:
	if player == null:
		return
	var tile_pos = floor_layer.local_to_map(floor_layer.to_local(player.global_position))
	while tile_pos.y > lowest_generated_y - lookahead_rows:
		_generate_row(lowest_generated_y + 1)

func _generate_row(y: int) -> void:
	if y < room_rect.position.y:
		return
	var vein_active := false
	for x in range(-mine_half_width, mine_half_width + 1):
		var cell := Vector2i(x, y)
		floor_layer.set_cell(cell, 0, floor_atlas)
		if not room_rect.has_point(cell):
			# Continue an existing vein or randomly start a new one
			var is_ore := vein_active and randf() < 0.5
			if not is_ore:
				is_ore = randf() < ore_percent
			if is_ore:
				block_layer.set_cell(cell, 1, Vector2i(0, 0))
				vein_active = true
			else:
				block_layer.set_cell(cell, 0, block_atlas)
				vein_active = false
	lowest_generated_y = max(lowest_generated_y, y)


func hit_block(tile: Vector2i) -> bool:
	if block_layer.get_cell_source_id(tile) == -1:
		return false
	if not block_health.has(tile):
		block_health[tile] = _get_tile_max_health(tile)
	block_health[tile] -= 1
	if block_health[tile] <= 0:
		block_health.erase(tile)
		block_layer.erase_cell(tile)
		return true
	return false


func _get_tile_max_health(tile: Vector2i) -> int:
	var source := block_layer.get_cell_source_id(tile)
	var atlas := block_layer.get_cell_atlas_coords(tile)
	if source == 1 and atlas == Vector2i(0, 0):
		return 3  # iron ore
	return 1  # dirt (default)
