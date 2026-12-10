extends Node3D

## Diagnóstico opcional. No entrega objetos ni desbloquea compañeros.
@export var mostrar_diagnostico: bool = false

func _ready() -> void:
	if mostrar_diagnostico:
		call_deferred("_mostrar_estado")

func _mostrar_estado() -> void:
	print("BOSQUE CADEJO NEGRO | Tecomate equipado: ", DatosJugador.obtener_tecomate_equipado())
	print("BOSQUE CADEJO NEGRO | Capturado: ", DatosJugador.cadejo_negro_capturado)
	print("BOSQUE CADEJO NEGRO | Corrupción: ", DatosJugador.corrupcion_cadejo_negro, "%")
