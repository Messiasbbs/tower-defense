extends StaticBody3D

@export var rotate_speed: float = 50


func _process(delta: float) -> void:

	rotate_y(deg_to_rad(rotate_speed * delta))
	rotate_x(deg_to_rad(rotate_speed * delta))
