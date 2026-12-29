extends Node

var objects : Array[RigidBody3D] = []
var free: Array[RigidBody3D] = []

@export var scene : PackedScene
@export var pool_size : int = 10
@export var safe: Marker3D

@export var sleep_manager : Node

func _ready() -> void:
	if !scene:
		print("[op] no scene")
		return
	
	if !sleep_manager:
		print("[op] no sleep manager")

func acquire(colour : String) -> RigidBody3D: #получить из пула
	if free.is_empty():
		return null
	
	var ball : RigidBody3D = free.pop_back()
	objects.erase(ball)
	ball.assign_colour(colour)
	activate(ball)
	
	#sleep_manager.active_balls.append(ball)
	
	return ball

func release(ball : RigidBody3D) -> bool: #добавить в пул
	if objects.has(ball):
		return false
	if objects.size() >= pool_size:
		return false
	
	#sleep_manager.active_balls.erase(ball)
	
	ball.reset_colour()
	objects.append(ball)
	deactivate(ball)
	free.append(ball)
	return true

func activate(object : RigidBody3D):
	object.visible = true
	object.set_process(true)
	object.set_physics_process(true)
	object.freeze = false

func deactivate(object : RigidBody3D):
	object.visible = false
	object.set_process(false)
	object.set_physics_process(false)
	object.freeze = true
	object.linear_velocity = Vector3.ZERO
	object.angular_velocity = Vector3.ZERO
	object.global_position = safe.global_position
