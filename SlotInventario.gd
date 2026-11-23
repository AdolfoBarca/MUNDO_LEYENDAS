extends Panel

signal objeto_seleccionado(objeto: Dictionary)

@onready var icono_objeto: TextureRect = $IconoObjeto
@onready var nombre_objeto: Label = $NombreObjeto
@onready var cantidad_objeto: Label = $CantidadObjeto

var datos_objeto: Dictionary = {}

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    icono_objeto.mouse_filter = Control.MOUSE_FILTER_IGNORE
    nombre_objeto.mouse_filter = Control.MOUSE_FILTER_IGNORE
    cantidad_objeto.mouse_filter = Control.MOUSE_FILTER_IGNORE

func configurar(objeto: Dictionary) -> void:
    datos_objeto = objeto.duplicate(true)
    nombre_objeto.text = str(objeto.get("nombre", "Objeto"))
    cantidad_objeto.text = "x%d" % int(objeto.get("cantidad", 0))
    var ruta_icono: String = str(objeto.get("icono", ""))
    icono_objeto.texture = null
    icono_objeto.visible = false
    if ruta_icono != "" and ResourceLoader.exists(ruta_icono):
        icono_objeto.texture = load(ruta_icono)
        icono_objeto.visible = true

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
            objeto_seleccionado.emit(datos_objeto.duplicate(true))
            accept_event()
    elif event is InputEventScreenTouch:
        if event.pressed:
            objeto_seleccionado.emit(datos_objeto.duplicate(true))
            accept_event()
