extends CharacterBody2D

const GRAVITY_SCALE: float = 2.0

@export var speed: int = 400
@export var jump_force: int = 750

var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity")) * GRAVITY_SCALE

@onready var sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta

	if Input.is_action_pressed(&"Left"):
		move_left()
	elif Input.is_action_pressed(&"Right"):
		move_right()
	else:
		move_stop()

	if Input.is_action_just_pressed(&"Jump"):
		jump()

	move_and_slide()
	ScreenWrap.wrap_x_cbody(self)


func move_left() -> void:
	velocity.x = -speed
	sprite.flip_h = true


func move_right() -> void:
	velocity.x = speed
	sprite.flip_h = false


func move_stop() -> void:
	velocity.x = 0.0


func jump() -> void:
	velocity.y = -jump_force
