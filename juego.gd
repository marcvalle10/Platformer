extends Node2D

var total_puntos := 0
@onready var labelpuntos: Label = get_node_or_null("CanvasLayer/LabelPuntos")

func _ready() -> void:
	if labelpuntos == null:
		push_error("❌ No se encontró CanvasLayer/LabelPuntos. Revisa el nombre/ruta en el árbol.")
	else:
		_actualizar_label()

func agregar_puntos(puntos: int) -> void:
	total_puntos += puntos
	_actualizar_label()

func _actualizar_label() -> void:
	if labelpuntos == null:
		return
	labelpuntos.text = "Puntos: " + str(total_puntos)
