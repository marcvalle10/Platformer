extends CharacterBody2D

@export var speed: float = 80.0

# Rango de patrulla (en pixeles)
@export var patrol_distance: float = 220.0

# Ataque cada 1–2 segundos
@export var min_tiempo_ataque: float = 1.0
@export var max_tiempo_ataque: float = 2.0

# Escena del hacha (arrastra hacha.tscn aquí en el Inspector)
@export var hacha_escena: PackedScene
@export var velocidad_hacha: float = 450.0

# Si tu sprite "por defecto" mira a la IZQUIERDA (común), deja en false.
# Si tu sprite por defecto mira a la DERECHA, ponlo en true.
@export var sprite_mira_derecha_por_defecto: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var spawn_point: Node2D = $AreaAtaque

var dir: int = -1  # -1 = izquierda, 1 = derecha
var cooldown: float = 0.0

var start_x: float
var min_x: float
var max_x: float


func _ready() -> void:
	add_to_group("enemigos")

	start_x = global_position.x
	min_x = start_x - patrol_distance
	max_x = start_x + patrol_distance

	_reset_cooldown()

	if sprite:
		sprite.play()

	if hacha_escena == null:
		push_error("❌ EnemigoHacha: hacha_escena está NULL. Asigna res://hacha.tscn en el Inspector.")
	else:
		print("✅ hacha_escena asignada:", hacha_escena.resource_path)


func _physics_process(delta: float) -> void:
	# Gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Movimiento horizontal
	velocity.x = dir * speed
	move_and_slide()

	# Patrulla por rango
	if global_position.x <= min_x:
		_set_dir(1)
	elif global_position.x >= max_x:
		_set_dir(-1)

	# Ataque
	cooldown -= delta
	if cooldown <= 0.0:
		lanzar_hacha()
		_reset_cooldown()


func _reset_cooldown() -> void:
	var a = min(min_tiempo_ataque, max_tiempo_ataque)
	var b = max(min_tiempo_ataque, max_tiempo_ataque)
	cooldown = randf_range(a, b)


func _set_dir(nueva_dir: int) -> void:
	dir = nueva_dir
	var va_derecha = (dir > 0)

	if sprite:
		if sprite_mira_derecha_por_defecto:
			sprite.flip_h = not va_derecha
		else:
			sprite.flip_h = va_derecha


func lanzar_hacha() -> void:
	print("🪓 lanzar_hacha() llamado. dir=", dir, " pos=", global_position)

	if hacha_escena == null:
		push_error("❌ EnemigoHacha: NO asignaste 'hacha_escena' en el Inspector.")
		return

	# Posición de spawn (debe existir AreaAtaque)
	var spawn_pos := global_position
	if is_instance_valid(spawn_point):
		spawn_pos = spawn_point.global_position

	var vdir := Vector2.RIGHT if dir > 0 else Vector2.LEFT

	var hacha = hacha_escena.instantiate()

	# ✅ Agregar al mundo actual (NO al root)
	var mundo := get_tree().current_scene
	if mundo == null:
		mundo = get_tree().root
	mundo.add_child(hacha)

	# ✅ Clave: que se despegue (no herede transforms)
	if hacha is Node2D:
		hacha.top_level = true
		hacha.global_position = spawn_pos + vdir * 18.0 + Vector2(0, -10)

	# ✅ Para que se vea delante del TileMap
	if hacha is CanvasItem:
		hacha.z_index = 100

	# ✅ Configurar dirección/velocidad
	if hacha.has_method("configurar"):
		hacha.configurar(vdir, velocidad_hacha)
	elif hacha.has_method("set_direction"):
		hacha.set_direction(dir)
		if "speed" in hacha:
			hacha.speed = velocidad_hacha
	else:
		if "direction" in hacha:
			hacha.direction = vdir
		if "speed" in hacha:
			hacha.speed = velocidad_hacha

	print("✅ Hacha creada en:", (hacha as Node2D).global_position if hacha is Node2D else "?", " dir:", vdir, " speed:", velocidad_hacha)
