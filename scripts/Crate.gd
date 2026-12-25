extends RigidBody2D

class_name Crate

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	ScreenWrap.wrap_x_state(state, self)
