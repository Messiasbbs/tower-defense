extends Area3D
@export var bullet_speed : float = 30.0
@export var range: float = 40.0

var travelled_distance: float = 0.0


func _physics_process(delta: float) -> void:
	position += - transform.basis.z * bullet_speed * delta
	travelled_distance += bullet_speed * delta
	if travelled_distance > range:
		queue_free()
		
