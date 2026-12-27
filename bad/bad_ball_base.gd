extends RigidBody3D

@export_enum("red", "green", "orange", "yellow") var colour : String
@onready var sphere_mesh: MeshInstance3D = $sphere_mesh

var is_me : bool = false
signal active_changed
@export var outline_material = load("res://assets/outline_material.tres")

func _ready() -> void:
	match colour:
		"green":
			sphere_mesh.material_override = load("res://assets/green_ball.tres")
		"orange":
			sphere_mesh.material_override = load("res://assets/orange_ball.tres")
		"red":
			sphere_mesh.material_override = load("res://assets/red_ball.tres")
		"yellow":
			sphere_mesh.material_override = load("res://assets/yellow_ball.tres")

func set_active(active: bool): #outline if hover
	if is_me != active:
		is_me = active
		if is_me:
			sphere_mesh.material_overlay = outline_material
		else:
			sphere_mesh.material_overlay = null
		active_changed.emit(self)
