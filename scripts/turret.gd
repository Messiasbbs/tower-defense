extends StaticBody3D

@onready var bullet_spawn: Marker3D = %BulletSpawn
@onready var enemy_raycast: RayCast3D = %EnemyRaycast
@onready var turret_head: Node3D = $Torretaglb # ajuste para o nome do seu Node3D

const bullet = preload("res://scenes/player/bullet.tscn")

@export var fire_rate: float = 0.2
@export var rotation_speed: float = 5.0     # velocidade de giro (rad/s)
@export var max_rotation_angle: float = 90.0 # limite de giro em graus (±90°)

var time_since_last_shot: float = 0.0
var current_target: Node3D = null
var base_rotation_y: float = 0.0  # rotação inicial da torreta (salva no _ready)

func _ready() -> void:
	base_rotation_y = turret_head.rotation.y

func _process(delta: float) -> void:
	time_since_last_shot += delta

	# Detecta inimigo pelo RayCast
	if enemy_raycast.is_colliding():
		var collider = enemy_raycast.get_collider()
		if collider is Node3D:
			current_target = collider
	else:
		current_target = null

	if current_target:
		_track_target(delta)

		if _is_within_rotation_limit() and time_since_last_shot >= fire_rate:
			time_since_last_shot = 0.0
			_shoot()
	else:
		_return_to_base(delta)

func _track_target(delta: float) -> void:
	# Direção horizontal até o alvo
	var direction = current_target.global_position - turret_head.global_position
	direction.y = 0.0

	if direction.length() < 0.01:
		return

	var target_angle = atan2(direction.x, direction.z)

	# Gira suavemente em direção ao alvo
	turret_head.rotation.y = lerp_angle(
		turret_head.rotation.y,
		target_angle,
		rotation_speed * delta
	)

	# Clamp dentro do limite
	var max_rad = deg_to_rad(max_rotation_angle)
	var angle_diff = turret_head.rotation.y - base_rotation_y
	angle_diff = clamp(angle_diff, -max_rad, max_rad)
	turret_head.rotation.y = base_rotation_y + angle_diff

func _return_to_base(delta: float) -> void:
	# Volta lentamente para a posição original quando perde o alvo
	turret_head.rotation.y = lerp_angle(
		turret_head.rotation.y,
		base_rotation_y,
		(rotation_speed * 0.5) * delta
	)

func _is_within_rotation_limit() -> bool:
	var max_rad = deg_to_rad(max_rotation_angle)
	var angle_diff = abs(turret_head.rotation.y - base_rotation_y)
	# Só atira se estiver apontando de fato para o alvo (margem de 5°)
	return angle_diff <= max_rad - deg_to_rad(5.0)

func _shoot() -> void:
	var new_bullet = bullet.instantiate()
	get_tree().current_scene.add_child(new_bullet)
	new_bullet.global_transform = bullet_spawn.global_transform
