extends Camera2D

@export_range(0, 750, 50) var deadzone_size: float = 300
@export var follow_speed: float = 50
@export var max_value: float = 324
@export var min_value: float = -150

@onready var player: Controller = $"../Player"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var dist_outside: float = abs(player.global_position.y - offset.y) - deadzone_size / 2.
	if dist_outside > 0:
		var move_dist: float = dist_outside*dist_outside * delta * follow_speed
		if player.global_position.y < offset.y:
			offset.y = max(offset.y - move_dist, min_value)
		else:
			offset.y = min(offset.y + move_dist, max_value)
