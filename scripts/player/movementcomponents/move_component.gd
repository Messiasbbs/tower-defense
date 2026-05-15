class_name MovementComponent extends Node
# ref nodes
@export var body: CharacterBody3D
@export var head: Node3D
@export var eyes: Node3D
@export var camera_player: Camera3D
@export var standup_check: RayCast3D
# mouse  vars
@export_range(0, 1) var mouse_sensitivity: float = 0.3
@export var limit_mouse_min: float = -50
@export var limit_mouse_max: float = 50


func move_camera(event: InputEvent) -> void:
	body.rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))
	head.rotate_x(deg_to_rad(-event.relative.y * mouse_sensitivity))
	head.rotation.x = clamp(head.rotation.x, deg_to_rad(limit_mouse_min), deg_to_rad(limit_mouse_max))
