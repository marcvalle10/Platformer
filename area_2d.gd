extends Area2D
@export var puntos = 10
# Called when the node enters the scene tree for the first time.
func _ready():
	$AnimatedSprite2D.play()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
func _on_body_entered(body):
	if body.is_in_group("jugador"):
		#Obtiene la escena actual
		var escena = get_tree().current_scene
		if escena.has_method("agregar_puntos"):
			escena.agregar_puntos(puntos)
		queue_free()
