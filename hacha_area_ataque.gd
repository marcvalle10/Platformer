extends Area2D

@export var speed: float = 450.0
var direction: Vector2 = Vector2.RIGHT

func configurar(dir_vec: Vector2, spd: float) -> void:
	direction = dir_vec.normalized()
	speed = spd

func _ready() -> void:
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)

	# Para que no quede detrás del TileMap
	z_index = 100

	# (Opcional) autodestruir después de 3s para no llenar la escena
	await get_tree().create_timer(3.0).timeout
	if is_instance_valid(self):
		queue_free()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("jugador"):
		if body.has_method("morir"):
			body.morir()
		else:
			body.queue_free()
		queue_free()
