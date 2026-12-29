extends RigidBody3D

@export_enum("red", "green", "orange", "yellow") var colour : String
@export var sleep_speed_threshold : float = 0.5
@export var sleep_time_threshold: float = 0.5

@onready var sphere_mesh: MeshInstance3D = $sphere_mesh
@onready var cube_mesh: MeshInstance3D = $cube_mesh

var is_me : bool = false
signal active_changed

var near_player : bool = true
var sleep_timer : float = 0.0

func _ready() -> void:
	can_sleep = false
	
	assign_colour(colour)
	set_range()
	Global.detail_distance_changed.connect(set_range)
	near_player = false

func set_range():
	sphere_mesh.visibility_range_end = Global.detail_distance
	cube_mesh.visibility_range_begin = Global.detail_distance

func assign_colour(_colour : String):
	sphere_mesh.material_override = Global.ball_materials_preloads.get(_colour)
	cube_mesh.material_override = Global.ball_materials_preloads.get(_colour)
	colour = _colour

func reset_colour():
	sphere_mesh.material_override = null
	cube_mesh.material_override = null
	colour = ""

func set_active(active: bool): #outline if hover
	if is_me != active:
		is_me = active
		if is_me:
			sphere_mesh.material_overlay = Global.outline_material
		else:
			sphere_mesh.material_overlay = null
		active_changed.emit(self)

func wake_up():
	print("[ball]", self.name)
	print("wake up called")
	near_player = true
	sleep_timer = 0.0
	sleeping = false

func sleep():
	print("[ball]", self.name)
	print("sleep called")
	near_player = false

func _physics_process(delta: float) -> void:
	if near_player:
		sleep_timer = 0.0
		return
	if sleeping:
		return
	if linear_velocity.length() < sleep_speed_threshold:
		sleep_timer += delta
		if sleep_timer >= sleep_time_threshold:
			linear_velocity = Vector3.ZERO
			angular_velocity = Vector3.ZERO
			sleeping = true
			sleep_timer = 0.0
	else:
		sleep_timer = 0.0
