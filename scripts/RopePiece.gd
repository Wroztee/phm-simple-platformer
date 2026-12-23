extends RigidBody2D

class_name RopePiece


var connected_to: Node2D 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if connected_to != null:
		$PinJoint2D.node_b = connected_to.get_path()
	
func update_link(link_node: Node2D) -> void:
	connected_to = link_node
	$PinJoint2D.node_b = connected_to.get_path()

func get_start_position() -> Vector2:
	return $PinJoint2D.global_position
	
func get_end_position() -> Vector2:
	return $EndPoint.global_position
