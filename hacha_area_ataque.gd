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
	z_index = 100

	print("🪓 Hacha instanciada. Pos=", global_position, " dir=", direction, " speed=", speed)
	if has_node("Sprite2D"):
		print("🖼️ Texture=", $Sprite2D.texture, " visible=", $Sprite2D.visible, " scale=", $Sprite2D.scale)

	# ✅ En lugar de límites fijos por X: vive 3 segundos y se borra
	await get_tree().create_timer(3.0).timeout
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
