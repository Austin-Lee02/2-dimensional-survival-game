extends CharacterBody2D

@export var speed := 200
@export var reach: int = 2

var can_swing := true
var iron_counter := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = Vector2(0, 0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	velocity = direction * speed # delta is built into velocity
	move_and_slide()
	
	#swing input
	if Input.is_action_just_pressed("swing") and can_swing:
		can_swing = false
		$SwingTimer.start()
		_try_break_block()


func _try_break_block() -> void:
	var block_layer: TileMapLayer = get_parent().get_node_or_null("BreakableBlockLayer")
	if block_layer == null:
		return
	var dir := (get_global_mouse_position() - global_position).normalized()
	var tile_size := float(block_layer.tile_set.tile_size.x)
	var player_tile := block_layer.local_to_map(block_layer.to_local(global_position))
	var last_tile := player_tile
	var dist := 0.0
	while dist <= reach * tile_size:
		var tile := block_layer.local_to_map(block_layer.to_local(global_position + dir * dist))
		if tile != last_tile:
			last_tile = tile
			if tile != player_tile and block_layer.get_cell_source_id(tile) != -1:
				var source_id := block_layer.get_cell_source_id(tile)
				var atlas_coords := block_layer.get_cell_atlas_coords(tile)
				if get_parent().hit_block(tile):
					if source_id == 1 and atlas_coords == Vector2i(0, 0):
						iron_counter += 1
						print(iron_counter)
				return
		dist += 4.0


func _on_swing_timer_timeout() -> void:
	can_swing = true
