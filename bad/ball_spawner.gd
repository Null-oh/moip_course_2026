extends Area3D

@export_category("All balls")
@export var green : int = 100
@export var red : int = 100
@export var orange : int = 100
@export var yellow : int = 100

@onready var area: CollisionShape3D = $area
@onready var ball_preload = preload("res://bad/bad_ball_base.tscn")
@onready var balls: Node3D = $"../balls"

func _ready() -> void:
	await get_tree().process_frame
	spawn_balls()

func spawn_balls():
	for i in green:
		var green_ball_instance = ball_preload.instantiate()
		green_ball_instance.colour = "green"
		green_ball_instance.add_to_group("balls")
		balls.add_child(green_ball_instance)
		green_ball_instance.global_position = get_random_point()
		
		get_parent().all_balls["green"] += 1
	
	for i in red:
		var red_ball_instance = ball_preload.instantiate()
		red_ball_instance.colour = "red"
		red_ball_instance.add_to_group("balls")
		balls.add_child(red_ball_instance)
		red_ball_instance.global_position = get_random_point()
		
		get_parent().all_balls["red"] += 1
	
	for i in orange:
		var orange_ball_instance = ball_preload.instantiate()
		orange_ball_instance.colour = "orange"
		orange_ball_instance.add_to_group("balls")
		balls.add_child(orange_ball_instance)
		orange_ball_instance.global_position = get_random_point()
		
		get_parent().all_balls["orange"] += 1
	
	for i in yellow:
		var yellow_ball_instance = ball_preload.instantiate()
		yellow_ball_instance.colour = "yellow"
		yellow_ball_instance.add_to_group("balls")
		balls.add_child(yellow_ball_instance)
		yellow_ball_instance.global_position = get_random_point()
		
		get_parent().all_balls["yellow"] += 1


func get_random_point() -> Vector3:
	var angle = randf() * TAU
	var r = sqrt(randf()) * area.shape.radius
	var x = r * cos(angle)
	var z = r * sin(angle)
	var y = randf_range(-area.shape.height / 2.0, area.shape.height / 2.0)
	
	return area.global_transform * Vector3(x, y, z)
