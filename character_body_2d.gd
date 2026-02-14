extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -600.0

func _ready():
	add_to_group("jugador") # ✅ CLAVE: para que el hacha te pueda matar
	$AnimationPlayer.play("idle")

func _physics_process(delta):
	# Muerte por caída
	if position.y > 700:
		morir()
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		$Jugador.flip_h = direction < 0
		$AnimationPlayer.play("caminando")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		$AnimationPlayer.play("idle")

	move_and_slide()

	for i in range(get_slide_collision_count()):
		var colision = get_slide_collision(i)
		var objeto = colision.get_collider()
		if objeto != null and objeto.is_in_group("enemigos"):
			morir()
			return

func morir():
	get_tree().reload_current_scene()
