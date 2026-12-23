extends StaticBody2D

class_name RopeEndPiece


var connected_to: Node2D 

func update_link(link_node: Node2D):
	connected_to = link_node
	$PinJoint2D.node_b = connected_to.get_path()

func get_start_position() -> Vector2:
	return $PinJoint2D.global_position
	
func get_end_position() -> Vector2:
	return $EndPoint.global_position
