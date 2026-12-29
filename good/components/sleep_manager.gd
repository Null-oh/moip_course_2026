extends Node

var active_balls : Array[RigidBody3D] = []
var sleeping_near : Array[Dictionary] = []
var sleeping_far : Array[Dictionary] = []

var mm_near : MultiMesh
var mm_far : MultiMesh
var mmi_near  : MultiMeshInstance3D
var mmi_far : MultiMeshInstance3D

@export var sleep_speed : float = 0.15
@export var player : CharacterBody3D
@export var balls_node : Node3D
const MAX_INSTANCES : int = 10000
var dirty : bool = false

@onready var ball_scene = preload("res://good/elements/ball_base.tscn")

func _ready() -> void:
	
	if !player:
		print("[mm] no player")
		return
	if !balls_node:
		print("[mm] no balls_node")
		return
	
	var temp = ball_scene.instantiate()
	var sphere_mesh = temp.get_node("sphere_mesh").mesh
	var cube_mesh = temp.get_node("cube_mesh").mesh
	temp.queue_free()
	
	mm_near = make_multimesh(sphere_mesh)
	mm_far = make_multimesh(cube_mesh)

	mmi_near = make_mmi(mm_near)
	mmi_far = make_mmi(mm_far)
	
	dirty = true
	
	Global.detail_distance_changed.connect(change_distance)

func _physics_process(_delta: float) -> void:
	var player_position = player.global_position
	var i = active_balls.size() - 1
	while i >= 0:
		var ball = active_balls[i]
		if ball.linear_velocity.length() < sleep_speed and !ball.just_spawned:
			var distance = ball.global_position.distance_to(player_position)
			var data = {
				"xform": ball.global_transform,
				"colour": ball.colour
			}
			
			if distance < Global.detail_distance:
				sleeping_near.append(data)
			else:
				sleeping_far.append(data)
			
			active_balls.remove_at(i)
			ball.queue_free()
			dirty = true
		i -= 1
	
	if dirty:
		sync(mm_near, sleeping_near)
		sync(mm_far, sleeping_far)
		dirty = false

func sync(mm: MultiMesh, data: Array):
	var count = data.size()
	if count > MAX_INSTANCES:
		count = MAX_INSTANCES
	for i in range(count):
		var d = data[i]
		mm.set_instance_transform(i, d["xform"])
		var c = Global.colours.get(d["colour"], Color.WHITE)
		mm.set_instance_color(i, c)
	mm.visible_instance_count = count

func wake_ball(index: int, from_near: bool) -> RigidBody3D:
	var arr = sleeping_near if from_near else sleeping_far
	var d = arr[index]
	var ball = ball_scene.instantiate()
	ball.global_transform = d["xform"]
	
	ball.assign_colour(d["colour"])
	ball.add_to_group("balls")
	
	balls_node.add_child(ball)
	active_balls.append(ball)
	
	var last = arr.size() - 1
	if index != last:
		arr[index] = arr[last]
	arr.pop_back()
	#sync(mm_near, sleeping_near)
	#sync(mm_far, sleeping_far)
	dirty = true
	return ball

func change_distance():
	var player_position = player.global_position
	var new_distance = Global.detail_distance
	
	var i = sleeping_near.size() - 1
	while i >= 0:
		var d = sleeping_near[i]
		var position = d["xform"].origin
		if position.distance_to(player_position) >= new_distance:
			sleeping_far.append(d)
			sleeping_near.remove_at(i)
		i -= 1
	
	i = sleeping_far.size() - 1
	while i >= 0:
		var d = sleeping_far[i]
		var position = d["xform"].origin
		if position.distance_to(player_position) < new_distance:
			sleeping_near.append(d)
			sleeping_far.remove_at(i)
		i -= 1
	
	dirty = true
	#sync(mm_near, sleeping_near)
	#sync(mm_far, sleeping_far)

func make_multimesh(mesh: Mesh) -> MultiMesh:
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.use_colors = true
	mm.instance_count = MAX_INSTANCES
	mm.visible_instance_count = 0
	return mm

func make_mmi(mm: MultiMesh) -> MultiMeshInstance3D:
	var mmi = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)
	return mmi
