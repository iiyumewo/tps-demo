extends CharacterBody3D

@onready var player_model: Node3D = $Ch03_nonPBR
@onready var camera_rot: Node3D = $CameraBase/CameraRot
@onready var animation_player: AnimationPlayer = $Ch03_nonPBR/AnimationPlayer

const SPEED = 5.0
const ROTATION_SPEED = 10.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY = 0.002


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var camera_basis := camera_rot.global_transform.basis
	var direction := camera_basis * Vector3(input_dir.x, 0, input_dir.y)
	direction.y = 0
	direction = direction.normalized()
	if direction:
		var target_yaw := atan2(direction.x, direction.z)
		player_model.rotation.y = lerp_angle(
			player_model.rotation.y,
			target_yaw,
			ROTATION_SPEED * delta
		)
		
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	if velocity.x || velocity.z:
		animation_player.play("Walking/mixamo_com")
	else:
		animation_player.play("Standing Idle/mixamo_com")	
		

	move_and_slide()

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	animation_player.play("Standing Idle/mixamo_com")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_rot.rotate_y(-event.screen_relative.x * MOUSE_SENSITIVITY)
		
		camera_rot.rotation.x = clampf(
			camera_rot.rotation.x - event.screen_relative.y * MOUSE_SENSITIVITY,
			deg_to_rad(-60.0),
			deg_to_rad(45.0)
		)
