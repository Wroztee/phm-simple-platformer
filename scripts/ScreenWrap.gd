extends Node


func wrap_x_cbody(body: CharacterBody2D) -> void:
	var wrapped_x: float = _wrapped_x(body.position.x, body.get_viewport_rect().size.x)
	if wrapped_x != body.position.x:
		body.position.x = wrapped_x


func wrap_x_state(state: PhysicsDirectBodyState2D, body: RigidBody2D) -> void:
	var world_transform: Transform2D = state.transform
	var wrapped_x: float = _wrapped_x(world_transform.origin.x, body.get_viewport_rect().size.x)
	if wrapped_x != world_transform.origin.x:
		world_transform.origin.x = wrapped_x
		state.transform = world_transform


func _wrapped_x(x: float, width: float) -> float:
	if x > width:
		return 0.0
	if x < 0.0:
		return width
	return x
