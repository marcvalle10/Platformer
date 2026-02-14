extends Area2D

@export var speed: float = 420.0
@export var rotate_speed: float = 10.0
var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	monitoring = true
	monitorable = true
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)

func _process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation += rotate_speed * delta
	if global_position.x < -200 or global_position.x > 2000 or global_position.y < -200 or global_position.y > 1200:
		queue_free()

func _on_hit(node: Node) -> void:
	if node.is_in_group("jugador"):
		if node.has_method("morir"):
			node.morir()
		queue_free()
