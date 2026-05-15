
class_name ShootComponent extends Node
@export var spawn_bullet: Marker3D
const bullet = preload("res://scenes/player/bullet.tscn")
 
func shoot():
	var new_bullet = bullet.instantiate()
	get_tree().current_scene.add_child(new_bullet)
	new_bullet.global_transform = spawn_bullet.global_transform
	
