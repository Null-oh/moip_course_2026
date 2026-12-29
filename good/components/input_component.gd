extends Node

@export_category("NODES")
@export var player : CharacterBody3D
@export var hud : CanvasLayer
@export var ray: RayCast3D
@export var throw_spot: Marker3D
@export var object_pool : Node
@export var balls_node : Node3D
@export var sleep_manager : Node


var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@export_category("VARIABLES")
@export var speed : float = 20.0
@export var jump_velocity : float = 5.0
@export var throw_force : float = 15.0

@export var camera_sensitivity : float = 0.2
var twist_input: float = 0.0
var pitch_input: float = 0.0
var is_capture : bool = false
var menu_open : bool = false

var active_ball
var ray_direction : Vector3

signal pick(colour)
var is_picking: bool = false

signal throw

func _ready() -> void:
	if !player:
		print("[ic] no player")
	if !hud:
		print("[ic] no hud")
	else:
		hud.menu_switch.connect(on_menu_switch)
	if !ray:
		print("[ic] no ray")
	if !throw_spot:
		print("[ic] no throw_spot")
	if !object_pool:
		print("[ic] no object_pool")
	if !balls_node:
		print("[ic] no balls_node")
	if !sleep_manager:
		print("[ic] no sleep_manager")
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	is_capture = false

func _process(delta):
	var current_q = player.basis.get_rotation_quaternion()
	var twist_q = Quaternion(Vector3.UP, deg_to_rad(twist_input))
	var pitch_q = Quaternion(Vector3.RIGHT, deg_to_rad(pitch_input))
	var smoothed_q = current_q.slerp(twist_q * pitch_q, delta * 20.0)
	player.basis = Basis(smoothed_q)

func _physics_process(delta: float) -> void:
	var locked := menu_open or Input.is_action_pressed("ctrl")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if locked else Input.MOUSE_MODE_CAPTURED
	if locked:
		return
	
	if !player.is_on_floor():
		player.velocity.y -= gravity * delta
	
	if Input.is_key_pressed(KEY_SPACE) and player.is_on_floor():
		player.velocity.y = jump_velocity
	
	var input_dir = Vector2.ZERO
	#forward (w or arrow)
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_dir.y -= 1
	#back
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_dir.y += 1
	#left
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_dir.x -= 1
	#right
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_dir.x += 1
	
	var direction := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, speed)
		player.velocity.z = move_toward(player.velocity.z, 0, speed)
	
	player.move_and_slide()
	
	var new_hit = null
	if ray.is_colliding():
		var hit = ray.get_collider()
		if hit and hit.is_in_group("balls"):
			new_hit = hit
	
	if active_ball != null and is_instance_valid(active_ball):
		if new_hit != active_ball:
			active_ball.set_active(false)
			active_ball = null
	
	if new_hit != null:
		if active_ball == null or active_ball != new_hit:
			new_hit.set_active(true)
			active_ball = new_hit
	
	direction = ray.to_global(ray.target_position.normalized())

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if menu_open or Input.is_action_pressed("ctrl"):
			return
		twist_input -= event.screen_relative.x * camera_sensitivity
		pitch_input -= event.screen_relative.y * camera_sensitivity
		pitch_input = clamp(pitch_input, -85, 85)
	
	if event is InputEventMouseButton and event.pressed:
		if menu_open or Input.is_action_pressed("ctrl"):
			return
		
		if event.button_index == MOUSE_BUTTON_LEFT:
			pick_ball()
		
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			throw_ball()
			throw.emit()

func on_menu_switch(playing : bool):
	menu_open = !playing
	var locked := menu_open or Input.is_action_pressed("ctrl")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if locked else Input.MOUSE_MODE_CAPTURED

func pick_ball():
	if is_picking:
		return
	
	if !ray.is_colliding():
		return
	
	var hit = ray.get_collider() #ball node
	if hit == null:
		print("[ic] no hit")
		return
	
	var colour = hit.get("colour")
	if colour == null:
		return
	
	is_picking = true
	var pick_tween = create_tween()
	pick_tween.tween_property(hit, "global_position", throw_spot.global_position, 0.2)
	await pick_tween.finished
	is_picking = false
	
	if is_instance_valid(hit):
		#hit.queue_free()
		object_pool.release(hit)
	
	if Global.held_ball_colours.size() < 10:
		if Global.add_held_ball(colour):
			pick.emit(colour)

func throw_ball():
	if Global.held_ball_colours.is_empty():
		print("[ic] no colours in global")
		return
	
	var colour = Global.drop_held_ball()
	if colour == "":
		print("[ic] no colours in global")
		return
	
	if !object_pool:
		print("[ic] no object_pool")
		return
	
	var ball = object_pool.acquire(colour)
	if ball == null:
		print("[ic] no ball from pool")
		return
	
	if ball.get_parent() != balls_node:
		ball.get_parent().remove_child(ball)
		balls_node.add_child(ball)
	
	ball.global_position = throw_spot.global_position
	ball.apply_central_impulse(player.global_transform.basis.z * throw_force * -1)
	
	#if !sleep_manager.active_balls.has(ball):
		#sleep_manager.active_balls.append(ball)
