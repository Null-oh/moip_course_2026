extends Area3D

@export_enum("red", "green", "yellow", "orange") var colour : String
@onready var mesh: MeshInstance3D = $CollisionShape3D/mesh
@onready var light: OmniLight3D = $OmniLight3D

func _ready() -> void:
	match colour:
		"green":
			mesh.material_override = load("res://assets/green_ball.tres")
			light.light_color = Color("347433")
		"orange":
			mesh.material_override = load("res://assets/orange_ball.tres")
			light.light_color = Color("ff6f3c")
		"red":
			mesh.material_override = load("res://assets/red_ball.tres")
			light.light_color = Color("b22222")
		"yellow":
			mesh.material_override = load("res://assets/yellow_ball.tres")
			light.light_color = Color("ffc107")

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("balls"):
		if body.colour == colour:
			body.queue_free()
			
			get_parent().get_parent().all_balls[colour] -= 1
		else:
			var dir: Vector3 = (body.global_position - global_position).normalized()
			body.linear_velocity = dir * 7.0
