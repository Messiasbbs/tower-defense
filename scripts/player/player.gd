extends CharacterBody3D

#region nodes ref
@onready var head: Node3D = %Head
@onready var eyes: Node3D = %Eyes
@onready var player_camera: Camera3D = %Camera3D
@onready var standup_check: RayCast3D = %StandupCheck
@onready var crouching_collision_shape: CollisionShape3D = %CrouchingCollisionShape
@onready var stading_collision_shape: CollisionShape3D = %StadingCollisionShape
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var shoot_component: Node = %ShootComponent
#endregion

#region movement vars
@export var walking_speed: float = 5.0
@export var sprinting_speed: float = 8.0
@export var crouching_speed: float = 2.0
var current_speed: float = 0.0
var moving: bool = false
var input_dir: Vector2 = Vector2.ZERO
var direction: Vector3 = Vector3.ZERO
@export var crounching_depth: float = -0.65
@export var jump_velocity: float = 10.0
@export var gravity_power: float = 3.0
@export var lerp_speed: float = 10.0
#@export var gravity: float = 30.0
#endregion

#region player settings
@export_range(0 , 1) var mouse_sensitivity: float = 0.3
@export var limit_mouse_min: float = -50
@export var limit_mouse_max: float = 50
@export var base_fov: float = 90.0
#endregion

var is_shooting : bool = false
#region state machine Enum
enum PlayerState{
	Idle_Stand,
	Idle_Crouch,
	Crouching,
	Walking,
	Sprinting,
	Shoot,
	Air
}
#endregion

var player_state: PlayerState = PlayerState.Idle_Stand

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	current_speed = walking_speed
	
func _physics_process(delta: float) -> void:
	updatePlayerState()
	updateCamera(delta)
	animationstate()
	
	#region jump logic
	if not is_on_floor():
		if velocity.y >= 0:
			velocity += get_gravity() * delta
		else:
			velocity += get_gravity() * delta * gravity_power
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	#endregion		
	
	#region move logic
	input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	direction = lerp(direction, (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * 10.0)
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
	#endregion
	move_and_slide()
	
#region Input functions
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	if Input.is_action_just_pressed("shoot"):
		#is_shooting = true
		shoot_component.shoot()
		
		
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))
		head.rotate_x(deg_to_rad(-event.relative.y * mouse_sensitivity))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(limit_mouse_min), deg_to_rad(limit_mouse_max))
#endregion

#region state machine update
func updatePlayerState() -> void:
	moving = (input_dir != Vector2.ZERO)
	if not is_on_floor():
		player_state = PlayerState.Air
	else:
		if Input.is_action_pressed("crouch"):
			if not moving:
				player_state = PlayerState.Idle_Crouch
			else:
				player_state = PlayerState.Crouching
		elif !standup_check.is_colliding():
			if not moving:
				player_state = PlayerState.Idle_Stand
			elif Input.is_action_pressed("sprint"):
				player_state= PlayerState.Sprinting
			else:
				player_state = PlayerState.Walking
				
	updatePlayerSpeed(player_state)
	updatePlayerCollision(player_state)
	
func updatePlayerSpeed(_player_state: PlayerState) -> void:
	if _player_state == PlayerState.Crouching or _player_state == PlayerState.Idle_Crouch:
		current_speed = crouching_speed
		
	elif _player_state == PlayerState.Walking:
		current_speed = walking_speed
		
	elif _player_state == PlayerState.Sprinting:
		current_speed = sprinting_speed
	
	
func updatePlayerCollision(_player_state: PlayerState) -> void:
	if _player_state == PlayerState.Crouching or _player_state == PlayerState.Idle_Crouch:
		stading_collision_shape.disabled  = true
		crouching_collision_shape.disabled = false 
	else:
		stading_collision_shape.disabled  = false
		crouching_collision_shape.disabled = true

func updateCamera(delta: float) -> void:
	if player_state == PlayerState.Air:
		pass
		
	if player_state == PlayerState.Crouching or player_state == PlayerState.Idle_Crouch:
		head.position.y = lerp(head.position.y, 1.7 + crounching_depth, delta * lerp_speed)
		player_camera.fov = lerp(player_camera.fov, base_fov * 0.95, delta * lerp_speed)
		
		
	elif player_state == PlayerState.Idle_Stand:
		head.position.y = lerp(head.position.y, 1.7, delta * lerp_speed)
		player_camera.fov = lerp(player_camera.fov, base_fov, delta * lerp_speed)
		
		
	elif player_state == walking_speed:
		head.position.y = lerp(head.position.y, 1.7, delta * lerp_speed)
		player_camera.fov = lerp(player_camera.fov, base_fov, delta * lerp_speed)
	elif  player_state == PlayerState.Sprinting:
		head.position.y = lerp(head.position.y, 1.7, delta * lerp_speed)
		player_camera.fov = lerp(player_camera.fov, base_fov * 1.05, delta * lerp_speed)	
		
#endregion

func animationstate():
	if player_state == PlayerState.Idle_Stand and not is_shooting:
		animation_player.play("idle")
	elif  player_state == PlayerState.Walking and not is_shooting:
		animation_player.play("walk")
	elif player_state == PlayerState.Sprinting and not is_shooting:
		animation_player.play("run")
	#elif is_shooting:
		#if animation_player.current_animation != "shoot":
			#animation_player.play("shoot")
		#return
		#
	
	
	
	
	
	
