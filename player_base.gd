extends CharacterBody2D

const MAX_SPEED = 250
const ACCELERATION = 1400
const FRICTION = 1800
const Y_SPEED_MULTIPLIER = 0.8

var input_vector := Vector2.ZERO

const GRAVITY = 900
const JUMP_FORCE = 450

var z_position := 0.0
var z_velocity := 0.0


func _physics_process(delta):

	get_input()

	move_player(delta)

	handle_jump(delta)

	update_sprite_direction()

	update_animation()

	update_visuals()

	move_and_slide()


func get_input():
	input_vector.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	input_vector.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	input_vector.y *= Y_SPEED_MULTIPLIER
	input_vector = input_vector.normalized()
	


func move_player(delta):
	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(
			input_vector * MAX_SPEED,
			ACCELERATION * delta
		)

	else:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			FRICTION * delta
		)
		

func update_sprite_direction():
	if input_vector.x > 0:
		$visuals/sprite.flip_h = false
	elif input_vector.x < 0:
		$visuals/sprite.flip_h = true

func update_animation():
	if not is_on_ground():
		if z_velocity > 0:
			$visuals/sprite.play("jump")
		else:
			$visuals/sprite.play("fall")
		return
	if input_vector != Vector2.ZERO:
		$visuals/sprite.play("run")
	else:
		$visuals/sprite.play("idle")


func handle_jump(delta):
	if Input.is_action_just_pressed("jump") and is_on_ground():
		z_velocity = JUMP_FORCE
		z_velocity -= GRAVITY * delta
		z_position += z_velocity * delta

	if z_position <= 0:
		z_position = 0
		z_velocity = 0
		
		

func update_visuals():
	$visuals/sprite.position.y = -z_position
	

func is_on_ground():
	return z_position <= 0 and $raycasts/groundCast.is_colliding()
