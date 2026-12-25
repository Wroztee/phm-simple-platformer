extends Node

class_name Rope

@export_range(0.0, 1.0, 0.01) var min_slack: float
@export var rope_range: float = 500
@export var piece_scene: PackedScene
@export var rope_static_scene: PackedScene

const PIECE_LENGHT: float = 25.6
var end_position: Vector2 = Vector2.ZERO
var piece_objs: Array[RopePiece] = []
@onready var end_piece_objs: Array = [$RopeEndPiece, $"../Player"]
var static_rope: Rope = null


func add_piece(angle: float = NAN, keep_end: bool = false) -> void:
	var piece_obj: RopePiece = piece_scene.instantiate()
	var piece_a_obj
	if piece_objs.size() == 0:
		piece_a_obj = end_piece_objs[0]
	else:
		piece_a_obj = piece_objs[-1]
		
	add_child(piece_obj)
	
	if keep_end:
		var new_angle: float = piece_a_obj.global_rotation + PI/3
		piece_a_obj.global_position = piece_a_obj.get_start_position() + Vector2(sin(-new_angle), cos(-new_angle)) * PIECE_LENGHT / 2
		piece_a_obj.global_rotation = new_angle

	var start_position: Vector2 = piece_a_obj.get_end_position()
	var goal_position: Vector2 = end_piece_objs[1].get_start_position()
	if is_nan(angle):
		angle = start_position.angle_to_point(goal_position) - PI / 2
	piece_obj.global_position = start_position + Vector2(sin(-angle), cos(-angle)) * PIECE_LENGHT / 2
	piece_obj.global_rotation = angle
	
	piece_objs.append(piece_obj)

	piece_obj.update_link(piece_a_obj)
	end_piece_objs[1].update_link(piece_obj)
	
func remove_piece() -> void:
	if piece_objs.size() == 1:
		return
	var piece_obj: RopePiece = piece_objs.pop_at(-1)
	piece_obj.queue_free()
	end_piece_objs[1].update_link(piece_objs[-1])
	
func create_rope(position1: Vector2, position2: Vector2) -> void:
	var min_length: float = position1.distance_to(position2) * (1. + min_slack)
	
	end_piece_objs[0].global_position = position1
	
	end_position = position1
	
	var piece_count: int = ceili(min_length / PIECE_LENGHT)
	
	var offset_piece_count: int = piece_count / 2
	var angle_offset: float = acos(((offset_piece_count * PIECE_LENGHT)*(offset_piece_count * PIECE_LENGHT) + position1.distance_squared_to(position2) - ((piece_count - offset_piece_count) * PIECE_LENGHT)*((piece_count - offset_piece_count) * PIECE_LENGHT)) / (2*(offset_piece_count * PIECE_LENGHT)*position1.distance_to(position2))) # Law of cosines
	
	var angle: float = position1.angle_to_point(position2) - PI / 2
	
	for i in range(offset_piece_count):
		add_piece(angle - (angle_offset) * sign(angle))
	
	for i in range((piece_count - offset_piece_count)):
		add_piece()
		
func create_static_rope(position1: Vector2, position2: Vector2) -> void:
	var min_length: float = position1.distance_to(position2) * (1. + min_slack)
	end_piece_objs = [$RopeEndPiece, $RopeEndPiece2]
	
	end_piece_objs[0].global_position = position1
	end_piece_objs[1].global_position = position2
	
	end_position = position1
	
	var piece_count: int = ceili(min_length / PIECE_LENGHT)
	
	var offset_piece_count: int = piece_count / 2
	var angle_offset: float = acos(((offset_piece_count * PIECE_LENGHT)*(offset_piece_count * PIECE_LENGHT) + position1.distance_squared_to(position2) - ((piece_count - offset_piece_count) * PIECE_LENGHT)*((piece_count - offset_piece_count) * PIECE_LENGHT)) / (2*(offset_piece_count * PIECE_LENGHT)*position1.distance_to(position2))) # Law of cosines
	
	var angle: float = position1.angle_to_point(position2) - PI / 2
	
	for i in range(offset_piece_count):
		add_piece(angle - (angle_offset) * sign(angle))
	
	for i in range((piece_count - offset_piece_count)):
		add_piece()
		
	for piece in piece_objs:
		piece.mass = 3
		piece.set_collision_layer_value(2, true)
		piece.set_collision_mask_value(2, false)

func remove_rope() -> void:
	for i in range(piece_objs.size()):
		var piece_obj: RopePiece = piece_objs.pop_at(-1)
		piece_obj.queue_free()
	end_piece_objs[0].global_position = Vector2(-100, -100)
	
func get_total_length() -> float:
	return piece_objs.size() * PIECE_LENGHT
	
func convert_to_static(anchor_position: Vector2) -> void:
	if static_rope != null:
		static_rope.queue_free()
		
	var rope_static: Rope = rope_static_scene.instantiate()
	get_parent().add_child(rope_static)
	
	rope_static.create_static_rope(end_position, anchor_position)
	remove_rope()
	static_rope = rope_static
