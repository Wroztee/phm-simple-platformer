extends CharacterBody2D

class_name Controller

const GRAVITY_SCALE: float = 2.0

@export var speed: int = 400
@export var jump_force: int = 750
@export var swing_force: int = 500
@export var jump_from_rope_force: int = 500

@export var jump_buffer_time: float = 0.1
@export var coyote_buffer_time: float = 0.1

@export var acceleration: float = 600.0
@export var damping: float = 400.0

@export var jump_cut: float = 0.7
@export var air_control: float = 0.8

var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity")) * GRAVITY_SCALE
var current_speed: float = 0.0
var is_on_rope: bool = false
var is_swinging: bool = false
var is_swing_pulling: bool = false
var on_floor: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var coyote_buffer_timer: Timer = $CoyoteBufferTimer
@onready var rope_obj: Rope = $"../Rope"
@onready var swinging_obj: RigidBody2D = $"../PlayerSwinging"

var connected_to: Node2D 


func _ready() -> void:
	$AnimationPlayer.play("idle")

func _physics_process(delta: float) -> void:
	on_floor = $FloorRaycast1.is_colliding() or $FloorRaycast2.is_colliding() or $FloorRaycast3.is_colliding()
	if is_swing_pulling:
		if global_position.distance_to(rope_obj.piece_objs[-1].get_end_position()) < delta * 200:
			global_position = rope_obj.piece_objs[-1].get_end_position()
			convert_to_swinging()
			swinging_obj.get_node("PinJoint2D").node_b = rope_obj.piece_objs[-1].get_path()
			is_swing_pulling = false
		else:
			global_position += (rope_obj.piece_objs[-1].get_end_position() - global_position).normalized() * delta * 200
		#if swinging_obj.global_position.distance_to(rope_obj.piece_objs[-1].get_end_position()) < 10:
			#swinging_obj.global_position = rope_obj.piece_objs[-1].get_end_position()
			#swinging_obj.get_node("PinJoint2D").node_b = rope_obj.piece_objs[-1].get_path()
			#is_swing_pulling = false
		#swinging_obj.apply_impulse((rope_obj.piece_objs[-1].get_end_position() - swinging_obj.global_position) * 100 * delta)
	elif is_swinging:
		global_position = swinging_obj.global_position
	else:
		velocity.y += gravity * delta
		if is_on_rope:
			swinging_obj.global_position = global_position
	
	if Input.is_action_just_pressed(&"Rope") and not is_on_rope:
		shoot_rope()
	if Input.is_action_just_pressed(&"AnchorRope") and is_on_rope and on_floor:
		anchor_rope()
	if Input.is_action_just_pressed(&"ShortenRope") and is_on_rope and not is_swing_pulling:
		shorten_rope()
	if Input.is_action_just_pressed(&"ExtendRope") and is_on_rope and not is_swing_pulling:
		expand_rope()

	if Input.is_action_pressed(&"Left") and !is_swing_pulling:
		move(delta, -1)
	elif Input.is_action_pressed(&"Right") and !is_swing_pulling:
		move(delta, 1)
	else:
		move_stop(delta)

	if Input.is_action_just_pressed(&"Jump"):
		if is_swinging:
			is_on_rope = false
			rope_obj.remove_rope()
			convert_from_swinging()
			jump_from_rope()
		else:
			jump_buffer_timer.start(jump_buffer_time)
		
	if on_floor:
		coyote_buffer_timer.start(coyote_buffer_time)
		if is_swinging and not is_swing_pulling:
			convert_from_swinging()
	if not is_swinging and is_on_rope and global_position.distance_to(rope_obj.end_position) >= rope_obj.get_total_length():
		convert_to_swinging()
		
	if not jump_buffer_timer.is_stopped() and not coyote_buffer_timer.is_stopped():
		if is_on_rope:
			is_on_rope = false
			rope_obj.remove_rope()
		jump()
		
	if velocity.y < 0 and Input.is_action_just_released(&"Jump"):
		velocity.y *= jump_cut
		
	move_and_slide()
	ScreenWrap.wrap_x_cbody(self)


func move(delta: float, direction: int = 1) -> void:
	var multiplier: float = 1.0
	if not is_on_floor():
		multiplier = air_control
	if is_swinging:
		swinging_obj.apply_impulse(Vector2(direction, 0.2) * swing_force * delta)
		return
	if velocity.x * direction < 0:
		velocity.x = move_toward(velocity.x, direction * speed, delta * acceleration * 4 * multiplier)
	else:
		velocity.x = move_toward(velocity.x, direction * speed, delta * acceleration * multiplier)
		
	sprite.flip_h = direction < 0
	$AnimationPlayer.play("walk")


func move_stop(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, delta * damping)
	$AnimationPlayer.play("idle")

func jump() -> void:
	velocity.y = -jump_force
	jump_buffer_timer.stop()
	coyote_buffer_timer.stop()

func jump_from_rope() -> void:
	pass
	velocity.y = -jump_from_rope_force
	
func shoot_rope() -> void:
	var target_position: Vector2 = get_global_mouse_position()
	$RopeRaycast.target_position = (target_position - global_position).normalized() * rope_obj.rope_range
	$RopeRaycast.force_raycast_update()

	if !$RopeRaycast.is_colliding():
		return
	var ray_point: Vector2 = $RopeRaycast.get_collision_point()
	convert_to_swinging()
	is_on_rope = true
	rope_obj.create_rope(ray_point, global_position)
	
func anchor_rope() -> void:
	assert(not is_swinging)
	is_on_rope = false
	rope_obj.convert_to_static(global_position + Vector2.DOWN * 34)
	
func shorten_rope() -> void:
	rope_obj.remove_piece()
	remove_link()
	convert_to_swing_pulling()
	
func expand_rope() -> void:
	rope_obj.add_piece(NAN, true)

func update_link(link_node: Node2D) -> void:
	assert(is_on_rope)
	connected_to = link_node
	if is_swinging:
		swinging_obj.get_node("PinJoint2D").node_b = connected_to.get_path()
	else:
		$PinJoint2D.node_b = connected_to.get_path()
	
func remove_link() -> void:
	assert(is_on_rope)
	if is_swinging:
		swinging_obj.get_node("PinJoint2D").node_b = ""
	else:
		$PinJoint2D.node_b = ""

func get_start_position() -> Vector2:
	assert(is_on_rope)
	if is_swinging:
		return swinging_obj.get_node("PinJoint2D").global_position
	else:
		return $PinJoint2D.global_position

func convert_to_swinging() -> void:
	swinging_obj.global_position = global_position
	
	if is_on_rope:
		swinging_obj.get_node("PinJoint2D").node_b = $PinJoint2D.node_b
	$PinJoint2D.node_b = ""
	
	is_swinging = true
	swinging_obj.visible = true
	swinging_obj.freeze = false
	visible = false
	
	print("Converted to swinging")
	
func convert_from_swinging() -> void:
	global_position = swinging_obj.global_position
	velocity = swinging_obj.linear_velocity
	
	if is_on_rope:
		$PinJoint2D.node_b = swinging_obj.get_node("PinJoint2D").node_b
		swinging_obj.get_node("PinJoint2D").node_b = ""
	
	is_swinging = false
	swinging_obj.visible = false
	swinging_obj.freeze = true
	visible = true
	
	print("Converted to regular")
	
func convert_to_swing_pulling() -> void:
	global_position = swinging_obj.global_position
	velocity = swinging_obj.linear_velocity
	
	is_swing_pulling = true
	swinging_obj.visible = false
	swinging_obj.freeze = true
	visible = true
	
	print("Converted to swing pulling")
