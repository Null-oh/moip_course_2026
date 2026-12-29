@tool
extends Area3D

const COLOURS := {
	"red": Color("b22222"),
	"green": Color("347433"),
	"yellow": Color("ffc107"),
	"orange": Color("ff6f3c"),
}

@export_enum("red", "green", "yellow", "orange") var colour : String:
	set(value):
		colour = value
		make_light()
@onready var mesh: MeshInstance3D = $CollisionShape3D/mesh
@onready var light: OmniLight3D = $OmniLight3D

@export var sleep_manager : Node

func _ready() -> void:
	make_light()
	if Engine.is_editor_hint():
		return
	mesh.material_override = Global.ball_materials_preloads.get(colour)
	
	if !sleep_manager:
		print("[hoop] no sleep manager")

func make_light():
	var light_node := get_node_or_null("OmniLight3D") as OmniLight3D
	if light_node == null:
		return
	light_node.light_color = COLOURS.get(colour)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("balls"):
		if body.colour == colour:
			#sleep_manager.active_balls.erase(body)
			body.queue_free()
			Global.remove_ball_from_scene(colour)
		else:
			var dir: Vector3 = (body.global_position - global_position).normalized()
			body.linear_velocity = dir * 7.0
