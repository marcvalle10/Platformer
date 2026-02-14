extends Area2D

@export var speed: float = 450.0
var direction: Vector2 = Vector2.RIGHT

func set_direction(dir_vec: Vector2) -> void:
	direction = dir_vec.normalized()

func _ready() -> void:
	monitoring = true
	monitorable = true

	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

	# Importante: empieza oculta (el enemigo la muestra al atacar)
	hide()

func _physics_process(delta: float) -> void:
	# Solo se mueve si está visible
	if not visible:
		return

	global_position += direction * speed * delta

func lanzar_desde(pos: Vector2, dir_vec: Vector2) -> void:
	# Reset
	global_position = pos
	set_direction(dir_vec)

	# Asegura detección
	monitoring = true
	monitorable = true

	# Muestra
	show()

	# Se oculta sola después de 3s (SIN destruirse)
	_auto_ocultar()

func _auto_ocultar() -> void:
	# Evita múltiples timers simultáneos
	# (si vuelve a lanzar antes de 3s, cancelamos el anterior con este truco)
	var token := Time.get_ticks_msec()
	set_meta("hide_token", token)

	await get_tree().create_timer(3.0).timeout
	if not is_instance_valid(self):
		return
	if get_meta("hide_token") == token:
		hide()

func _matar_si_es_jugador(n: Node) -> void:
	var target := n
	if target != null and (not target.is_in_group("jugador")):
		var p := target.get_parent()
		if p != null and p.is_in_group("jugador"):
			target = p

	if target != null and target.is_in_group("jugador"):
		if target.has_method("morir"):
			target.morir()
		else:
			target.queue_free()
		hide() # ✅ reutilizable

func _on_body_entered(body: Node) -> void:
	_matar_si_es_jugador(body)

func _on_area_entered(area: Area2D) -> void:
	_matar_si_es_jugador(area)
