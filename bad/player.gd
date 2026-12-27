extends CharacterBody3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@export var speed : float = 20.0
@export var jump_velocity : float = 5.0

@export var camera_sensitivity : float = 0.1
var twist_input: float = 0.0
var pitch_input: float = 0.0
var is_capture : bool = false
var menu_open : bool = false

@onready var ray: RayCast3D = $Camera3D/RayCast3D
var active_ball
var ray_direction : Vector3

signal pick(colour)
var is_picking: bool = false

signal throw

@onready var throw_spot: Marker3D = $Camera3D/throw_spot

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	is_capture = false
	get_parent().menu_switch.connect(on_menu_switch)

func on_menu_switch(playing : bool):
	print("[player] on_menu_switch: ", playing)
	menu_open = !playing
	var locked := menu_open or Input.is_action_pressed("ctrl")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if locked else Input.MOUSE_MODE_CAPTURED

func _process(delta):
	var current_q = basis.get_rotation_quaternion()
	var twist_q = Quaternion(Vector3.UP, deg_to_rad(twist_input))
	var pitch_q = Quaternion(Vector3.RIGHT, deg_to_rad(pitch_input))
	var smoothed_q = current_q.slerp(twist_q * pitch_q, delta * 20.0)
	basis = Basis(smoothed_q)

func _physics_process(delta: float) -> void:
	var locked := menu_open or Input.is_action_pressed("ctrl")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if locked else Input.MOUSE_MODE_CAPTURED
	if locked:
		return
	
	if !is_on_floor():
		velocity.y -= gravity * delta
	
	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = jump_velocity
	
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
	
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	move_and_slide()
	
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

func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("ctrl"):
		#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		#is_capture = true
	#if event.is_action_released("ctrl"):
		#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		#is_capture = false
	
	if event is InputEventMouseMotion:
		#видно курсор
		if menu_open or Input.is_action_pressed("ctrl"):
			return
		
		twist_input -= event.screen_relative.x * camera_sensitivity
		pitch_input -= event.screen_relative.y * camera_sensitivity
		pitch_input = clamp(pitch_input, -85, 85)
	
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if is_picking:
				return
			
			if !ray.is_colliding():
				return
			
			var hit = ray.get_collider() #ball node
			if hit == null:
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
				hit.queue_free()
			
			pick.emit(colour)
		
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			throw.emit()
