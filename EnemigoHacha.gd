extends CharacterBody2D

# ---- Patrulla ----
@export var move_speed: float = 80.0
@export var patrol_distance: float = 220.0

# ---- Lanzamiento ----
@export var throw_interval: float = 2.0
@export var throw_speed: float = 320.0

var hacha_scene := preload("res://hacha.tscn")
var _timer: Timer

var _dir: int = 1
var _start_x: float
var _min_x: float
var _max_x: float


func _ready() -> void:
	add_to_group("enemigos")

	# Patrulla: guardar rango en X (global)
	_start_x = global_position.x
	_min_x = _start_x - patrol_distance
	_max_x = _start_x + patrol_distance

	# Timer de lanzamiento (repetitivo)
	_timer = Timer.new()
	_timer.wait_time = throw_interval
	_timer.one_shot = false
	_timer.autostart = true
	add_child(_timer)
	_timer.timeout.connect(_lanzar_hacha)


func _physics_process(delta: float) -> void:
	# Gravedad (por si aplica)
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Movimiento de patrulla
	velocity.x = _dir * move_speed
	move_and_slide()

	# Si pega con pared, voltea
	if is_on_wall():
		_dir *= -1

	# Límites de patrulla (bucle izquierda/derecha)
	if global_position.x <= _min_x:
		_dir = 1
	elif global_position.x >= _max_x:
		_dir = -1

	# Si toca al jugador (colisión), muere
	for i in range(get_slide_collision_count()):
		var col = get_slide_collision(i)
		var obj = col.get_collider()
		if obj != null and obj.is_in_group("jugador"):
			if obj.has_method("morir"):
				obj.morir()
			else:
				obj.queue_free()


func _lanzar_hacha() -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return

	var hacha = hacha_scene.instantiate()

	var spawn_pos: Vector2 = global_position
	if has_node("AreaAtaque"):
		spawn_pos = $AreaAtaque.global_position

	hacha.global_position = spawn_pos

	var dir: Vector2 = (jugador.global_position - spawn_pos)
	if dir.length() < 1.0:
		dir = Vector2.RIGHT
	dir = dir.normalized()

	# Un poquito de arco para que se vea más natural
	dir.y -= 0.12
	dir = dir.normalized()

	# Pasa dirección/velocidad al script del hacha
	if "direction" in hacha:
		hacha.direction = dir
	if "speed" in hacha:
		hacha.speed = throw_speed

	# Asegura que salga hacia el jugador visualmente
	if hacha.has_node("Sprite2D"):
		hacha.get_node("Sprite2D").flip_h = (dir.x < 0)

	get_tree().current_scene.add_child(hacha)
