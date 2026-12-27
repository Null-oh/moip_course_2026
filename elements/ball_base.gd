extends RigidBody3D

@export_enum("red", "green", "orange", "yellow") var colour : String
@onready var sphere_mesh: MeshInstance3D = $sphere_mesh
@onready var cube_mesh: MeshInstance3D = $cube_mesh

var is_me : bool = false
signal active_changed
@export var outline_material = load("res://assets/outline_material.tres")

func _ready() -> void:
	sphere_mesh.material_override = Global.ball_materials_preloads.get(colour)
	cube_mesh.material_override = Global.ball_materials_preloads.get(colour)
	
	Global.detail_distance_changed.connect(set_range)

func set_range():
	sphere_mesh.visibility_range_end = Global.detail_distance
	cube_mesh.visibility_range_begin = Global.detail_distance

func set_active(active: bool): #outline if hover
	if is_me != active:
		is_me = active
		if is_me:
			sphere_mesh.material_overlay = outline_material
		else:
			sphere_mesh.material_overlay = null
		active_changed.emit(self)
