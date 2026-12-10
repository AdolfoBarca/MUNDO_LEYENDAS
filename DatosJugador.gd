extends Node
signal inventario_actualizado
signal objeto_obtenido(id_objeto: String, cantidad: int)
signal evento_aventura(mensaje: String, tipo: String)
signal carta_desbloqueada(id_carta: String)
signal equipamiento_actualizado
signal tecomate_actualizado
signal companero_actualizado(id_companero: String)
signal captura_cadejo_negro_actualizada
signal progreso_cadejo_actualizado(nivel: int, xp: int, guardado: bool)
const COSTO_CENIZA_CIPITIO: int = 100
const ID_CARTA_CENIZA: String = "carta_ceniza_cipitio"
const ID_TECOMATE_ESPIRITUS: String = "tecomate_espiritus"
const ID_TECOMATE_LEGENDARIO: String = "tecomate_espiritus_legendario"
var nombre: String = ""
var pais: String = ""
var region: String = ""
var afinidad: String = ""
var color_piel: Color = Color("#C98F65")
var color_camisa: Color = Color("#244A73")
var color_pantalon: Color = Color("#2F3540")
var catalogo_objetos: Dictionary = {
    "fragmento_esencia": {"nombre": "Fragmento de esencia", "tipo": "Material", "rareza": "Común", "descripcion": "Fragmento de energía obtenido de criaturas.", "icono": "res://iconos/fragmento_esencia.png"},
    "ceniza_encantada": {"nombre": "Ceniza encantada", "tipo": "Material", "rareza": "Raro", "descripcion": "Ceniza impregnada de magia del Cipitío.", "icono": "res://iconos/ceniza_encantada.png"},
    "sombrero_deteriorado": {"nombre": "Sombrero deteriorado", "tipo": "Material", "rareza": "Raro", "descripcion": "Un sombrero antiguo utilizado por los mini Cipitíos.", "icono": "res://iconos/sombrero_deteriorado.png"},
    "sombrero_cipitio": {"nombre": "Sombrero legendario del Cipitío", "tipo": "Equipamiento", "rareza": "Legendario", "descripcion": "Un sombrero que contiene poderes sobrenaturales.", "icono": ""},
    "corazon_cipitio": {"nombre": "Corazón del Cipitío", "tipo": "Material", "rareza": "Legendario", "descripcion": "Corazón mágico obtenido al derrotar al Cipitío Legendario.", "icono": "res://iconos/corazon_cipitio.png"},
    "ceniza_ancestral": {"nombre": "Ceniza ancestral", "tipo": "Material", "rareza": "Legendario", "descripcion": "Ceniza sobrenatural concentrada del Cipitío Legendario.", "icono": "res://iconos/ceniza_ancestral.png"},
    "tecomate_espiritus": {"nombre": "Tecomate de los Espíritus", "tipo": "Equipamiento", "rareza": "Común", "descripcion": "Obtenido del Cadejo Blanco. Permite invocar al compañero vinculado.", "icono": "res://iconos/tecomate_espiritus.png"},
    "tecomate_espiritus_legendario": {"nombre": "Tecomate de los Espíritus Legendario", "tipo": "Equipamiento", "rareza": "Legendario", "descripcion": "Reliquia obtenida del Cipitío Legendario. Sus poderes adicionales se descubrirán durante la aventura.", "icono": "res://iconos/tecomate_espiritus_legendario.png"},
    "guantes_reforzados": {"nombre": "Guantes Reforzados", "tipo": "Equipamiento", "rareza": "Raro", "descripcion": "Guantes de prueba para comprobar que cada par conserva su carta. Defensa inicial: +5. Una ranura.", "icono": "res://iconos/guantes_aventurero.svg"},
    "guantes_aventurero": {"nombre": "Guantes del Aventurero", "tipo": "Equipamiento", "rareza": "Común", "descripcion": "Guantes iniciales. Defensa inicial: +2. Incluyen una ranura para cartas mágicas.", "icono": "res://iconos/guantes_aventurero.svg"},
    "carta_ceniza_cipitio": {"nombre": "Carta: Ceniza del Cipitío", "tipo": "Carta", "rareza": "Legendario", "descripcion": "Consume 100 cenizas ancestrales para desbloquear su habilidad. La carta se conserva y después podrás equiparla en tus guantes.", "icono": "res://iconos/carta_ceniza_cipitio_icono.png"}
}
var fragmentos_esencia: int = 0
var cartas_desbloqueadas: Dictionary = {}
# Etapa inicial: guantes básicos con un espacio para cartas.
# Más adelante, los grados y las estrellas podrán ampliar este valor.
# Cada tipo de guantes tiene sus ranuras independientes.
# Los ejemplares idénticos todavía se agrupan por tipo en el inventario.
var guantes_seleccionados: String = ""
var guantes_puestos: String = ""
var ranuras_por_guantes: Dictionary = {"guantes_aventurero": 1, "guantes_reforzados": 1}
var cartas_por_guantes: Dictionary = {"guantes_aventurero": [""], "guantes_reforzados": [""]}
# Atributos independientes por tipo. Preparados para refinado futuro.
# Al permitir dos copias del mismo tipo, migraremos estas claves a IDs de ejemplar.
var atributos_guantes: Dictionary = {
    "guantes_aventurero": {"defensa_base": 2, "refinado": 0, "defensa_refinado": 0},
    "guantes_reforzados": {"defensa_base": 5, "refinado": 0, "defensa_refinado": 0}
}
# Refinado provisional +0 a +5: coste y defensa adicional por nivel.
const MAX_REFINADO_GUANTES: int = 5
const COSTOS_REFINADO_GUANTES: Array[int] = [10, 20, 40, 80, 160]
const BONOS_REFINADO_AVENTURERO: Array[int] = [0, 1, 2, 3, 4, 6]
const BONOS_REFINADO_REFORZADOS: Array[int] = [0, 1, 2, 3, 4, 7]
func obtener_nivel_refinado_guantes(id_guantes: String) -> int:
    if not es_guante(id_guantes):
        return 0
    return int(atributos_guantes.get(id_guantes, {}).get("refinado", 0))
func obtener_costo_refinado_guantes(id_guantes: String) -> int:
    if not es_guante(id_guantes):
        return 0
    var nivel: int = obtener_nivel_refinado_guantes(id_guantes)
    if nivel >= MAX_REFINADO_GUANTES:
        return 0
    return COSTOS_REFINADO_GUANTES[nivel]
func puede_refinar_guantes(id_guantes: String) -> bool:
    if not es_guante(id_guantes) or not tiene_objeto(id_guantes):
        return false
    if obtener_nivel_refinado_guantes(id_guantes) >= MAX_REFINADO_GUANTES:
        return false
    return tiene_objeto("fragmento_esencia", obtener_costo_refinado_guantes(id_guantes))
func refinar_guantes(id_guantes: String) -> bool:
    if not puede_refinar_guantes(id_guantes):
        return false
    var costo: int = obtener_costo_refinado_guantes(id_guantes)
    if not consumir_objeto("fragmento_esencia", costo):
        return false
    var nivel_nuevo: int = obtener_nivel_refinado_guantes(id_guantes) + 1
    atributos_guantes[id_guantes]["refinado"] = nivel_nuevo
    if id_guantes == "guantes_reforzados":
        atributos_guantes[id_guantes]["defensa_refinado"] = BONOS_REFINADO_REFORZADOS[nivel_nuevo]
    else:
        atributos_guantes[id_guantes]["defensa_refinado"] = BONOS_REFINADO_AVENTURERO[nivel_nuevo]
    equipamiento_actualizado.emit()
    inventario_actualizado.emit()
    print("GUANTES REFINADOS: ", id_guantes, " +", nivel_nuevo, " | Costo: ", costo, " fragmentos | Defensa: +", obtener_defensa_guantes(id_guantes))
    guardar_inventario_equipamiento()
    return true
func obtener_defensa_guantes(id_guantes: String) -> int:
    if not es_guante(id_guantes) or not tiene_objeto(id_guantes):
        return 0
    var atributos: Dictionary = atributos_guantes.get(id_guantes, {})
    return maxi(0, int(atributos.get("defensa_base", 0)) + int(atributos.get("defensa_refinado", 0)))
func obtener_defensa_guantes_puestos() -> int:
    if guantes_puestos == "":
        return 0
    return obtener_defensa_guantes(guantes_puestos)
# =========================================================
# TECOMATE DE LOS ESPÍRITUS / BASE DE COMPAÑEROS
# =========================================================
var tecomate_equipado: bool = false # Compatibilidad con scripts y partidas anteriores.
var id_tecomate_equipado: String = ""
var companeros_desbloqueados: Dictionary = {}
var companero_activo: String = ""
# Captura independiente del desbloqueo para invocación.
var cadejo_negro_capturado: bool = false
var corrupcion_cadejo_negro: int = 100
# Progreso del Cadejo Blanco guardado de forma independiente en disco.
const NIVEL_MAXIMO_CADEJO: int = 100
var nivel_cadejo_blanco: int = 1
var xp_cadejo_blanco: int = 0
const ARCHIVO_PROGRESO_CADEJO: String = "user://progreso_cadejo_blanco.save"
# Descanso espiritual: 5% de vida maxima cada 10 segundos.
const INTERVALO_DESCANSO_CADEJO: int = 10
const PORCENTAJE_DESCANSO_CADEJO: float = 0.05
var vida_guardada_cadejo: int = -1
var inicio_descanso_cadejo: int = 0
var resto_descanso_cadejo: int = 0
var fin_agotamiento_cadejo: int = 0

func avisar_evento(mensaje: String, tipo: String = "info") -> void:
    evento_aventura.emit(mensaje, tipo)

func vida_minima_invocacion_cadejo() -> int:
    return ceili(float(vida_maxima_cadejo_blanco()) * 0.5)

func puede_invocar_cadejo_por_vida() -> bool:
    actualizar_descanso_cadejo()
    if vida_guardada_cadejo < 0:
        return true
    return vida_guardada_cadejo >= vida_minima_invocacion_cadejo()

func vida_maxima_cadejo_blanco() -> int:
    return 300 + (nivel_cadejo_blanco - 1) * 25

func guardar_vida_cadejo(vida: int, agotado: bool = false, segundos_agotamiento: int = 30) -> void:
    vida_guardada_cadejo = clampi(vida, 0, vida_maxima_cadejo_blanco())
    var ahora: int = int(Time.get_unix_time_from_system())
    if agotado:
        vida_guardada_cadejo = 0
        fin_agotamiento_cadejo = ahora + segundos_agotamiento
        inicio_descanso_cadejo = fin_agotamiento_cadejo
        resto_descanso_cadejo = 0
    else:
        fin_agotamiento_cadejo = 0
        inicio_descanso_cadejo = ahora
    guardar_progreso_cadejo_blanco()

func segundos_agotamiento_restantes() -> int:
    return maxi(0, fin_agotamiento_cadejo - int(Time.get_unix_time_from_system()))

func actualizar_descanso_cadejo() -> void:
    if vida_guardada_cadejo < 0 or inicio_descanso_cadejo <= 0:
        return
    var ahora: int = int(Time.get_unix_time_from_system())
    if ahora < inicio_descanso_cadejo:
        return
    var total: int = ahora - inicio_descanso_cadejo + resto_descanso_cadejo
    var pulsos: int = total / INTERVALO_DESCANSO_CADEJO
    if pulsos <= 0:
        return
    var cura: int = maxi(1, roundi(float(vida_maxima_cadejo_blanco()) * PORCENTAJE_DESCANSO_CADEJO))
    vida_guardada_cadejo = mini(vida_maxima_cadejo_blanco(), vida_guardada_cadejo + pulsos * cura)
    resto_descanso_cadejo = total % INTERVALO_DESCANSO_CADEJO
    inicio_descanso_cadejo = ahora
    if vida_guardada_cadejo >= vida_maxima_cadejo_blanco():
        resto_descanso_cadejo = 0
    guardar_progreso_cadejo_blanco()

func obtener_vida_para_invocar_cadejo() -> int:
    actualizar_descanso_cadejo()
    if vida_guardada_cadejo < 0:
        vida_guardada_cadejo = vida_maxima_cadejo_blanco()
    # No permitir una invocación con vida insuficiente.
    if segundos_agotamiento_restantes() > 0 or vida_guardada_cadejo < vida_minima_invocacion_cadejo():
        return 0
    inicio_descanso_cadejo = 0
    resto_descanso_cadejo = 0
    fin_agotamiento_cadejo = 0
    guardar_progreso_cadejo_blanco()
    return clampi(vida_guardada_cadejo, 1, vida_maxima_cadejo_blanco())

func guardar_progreso_cadejo_blanco() -> void:
    var archivo: FileAccess = FileAccess.open(ARCHIVO_PROGRESO_CADEJO, FileAccess.WRITE)
    if archivo == null:
        push_error("Error guardando progreso del Cadejo Blanco: " + str(FileAccess.get_open_error()))
        return
    var datos: Dictionary = {
        "nivel": nivel_cadejo_blanco,
        "xp": xp_cadejo_blanco,
        "vida": vida_guardada_cadejo,
        "inicio_descanso": inicio_descanso_cadejo,
        "resto_descanso": resto_descanso_cadejo,
        "fin_agotamiento": fin_agotamiento_cadejo
    }
    archivo.store_var(datos)
    archivo.close()
    print("CADEJO BLANCO GUARDADO | Nivel: ", nivel_cadejo_blanco, " | XP: ", xp_cadejo_blanco)
    progreso_cadejo_actualizado.emit(nivel_cadejo_blanco, xp_cadejo_blanco, true)
func cargar_progreso_cadejo_blanco() -> void:
    if not FileAccess.file_exists(ARCHIVO_PROGRESO_CADEJO):
        print("CADEJO BLANCO: sin guardado anterior")
        return
    var archivo: FileAccess = FileAccess.open(ARCHIVO_PROGRESO_CADEJO, FileAccess.READ)
    if archivo == null:
        push_error("Error cargando progreso del Cadejo Blanco: " + str(FileAccess.get_open_error()))
        return
    var datos: Variant = archivo.get_var()
    archivo.close()
    if not datos is Dictionary:
        push_warning("Archivo de progreso del Cadejo Blanco no válido")
        return
    var nivel_cargado: int = clampi(int(datos.get("nivel", 1)), 1, NIVEL_MAXIMO_CADEJO)
    var xp_cargada: int = maxi(0, int(datos.get("xp", 0)))
    nivel_cadejo_blanco = nivel_cargado
    vida_guardada_cadejo = clampi(int(datos.get("vida", -1)), -1, vida_maxima_cadejo_blanco())
    inicio_descanso_cadejo = maxi(0, int(datos.get("inicio_descanso", 0)))
    resto_descanso_cadejo = clampi(int(datos.get("resto_descanso", 0)), 0, 9)
    fin_agotamiento_cadejo = maxi(0, int(datos.get("fin_agotamiento", 0)))
    if nivel_cadejo_blanco >= NIVEL_MAXIMO_CADEJO:
        xp_cadejo_blanco = 0
    else:
        xp_cadejo_blanco = mini(xp_cargada, xp_necesaria_cadejo_blanco() - 1)
    print("CADEJO BLANCO CARGADO | Nivel: ", nivel_cadejo_blanco, " | XP: ", xp_cadejo_blanco)
    progreso_cadejo_actualizado.emit(nivel_cadejo_blanco, xp_cadejo_blanco, false)
func xp_necesaria_cadejo_blanco() -> int:
    return 100 + (nivel_cadejo_blanco - 1) * 50
func recibir_xp_cadejo_blanco(cantidad: int) -> void:
    if cantidad <= 0 or nivel_cadejo_blanco >= NIVEL_MAXIMO_CADEJO:
        return
    xp_cadejo_blanco += cantidad
    print("CADEJO BLANCO +", cantidad, " XP")
    while nivel_cadejo_blanco < NIVEL_MAXIMO_CADEJO and xp_cadejo_blanco >= xp_necesaria_cadejo_blanco():
        xp_cadejo_blanco -= xp_necesaria_cadejo_blanco()
        nivel_cadejo_blanco += 1
        print("¡CADEJO BLANCO SUBE AL NIVEL ", nivel_cadejo_blanco, "!")
    if nivel_cadejo_blanco >= NIVEL_MAXIMO_CADEJO:
        xp_cadejo_blanco = 0
    print("CADEJO BLANCO NIVEL ", nivel_cadejo_blanco, " | XP: ", xp_cadejo_blanco, "/", xp_necesaria_cadejo_blanco())
    guardar_progreso_cadejo_blanco()
func es_tecomate(id_objeto: String) -> bool:
    return id_objeto == ID_TECOMATE_ESPIRITUS or id_objeto == ID_TECOMATE_LEGENDARIO

func tiene_tecomate_espiritus() -> bool:
    # Conserva el nombre de esta función para los scripts existentes.
    return tiene_objeto(ID_TECOMATE_ESPIRITUS) or tiene_objeto(ID_TECOMATE_LEGENDARIO)

func obtener_tecomate_equipado() -> String:
    if tecomate_equipado and es_tecomate(id_tecomate_equipado) and tiene_objeto(id_tecomate_equipado):
        return id_tecomate_equipado
    return ""

func tecomate_esta_equipado() -> bool:
    return obtener_tecomate_equipado() != ""

func equipar_tecomate(id_objeto: String = ID_TECOMATE_ESPIRITUS) -> bool:
    if not es_tecomate(id_objeto) or not tiene_objeto(id_objeto):
        print("NO PUEDES EQUIPAR EL TECOMATE: no está en el inventario: ", id_objeto)
        return false
    if obtener_tecomate_equipado() == id_objeto:
        return true
    id_tecomate_equipado = id_objeto
    tecomate_equipado = true
    equipamiento_actualizado.emit()
    inventario_actualizado.emit()
    tecomate_actualizado.emit()
    print("TECOMATE EQUIPADO: ", str(catalogo_objetos[id_objeto]["nombre"]))
    guardar_inventario_equipamiento()
    return true

func desequipar_tecomate() -> bool:
    if not tecomate_equipado:
        return false
    tecomate_equipado = false
    id_tecomate_equipado = ""
    companero_activo = ""
    equipamiento_actualizado.emit()
    inventario_actualizado.emit()
    tecomate_actualizado.emit()
    companero_actualizado.emit("")
    print("TECOMATE DESEQUIPADO")
    guardar_inventario_equipamiento()
    return true

func capturar_cadejo_negro() -> bool:
    if not _inventario_cargado or cadejo_negro_capturado:
        return false
    if obtener_tecomate_equipado() != ID_TECOMATE_LEGENDARIO:
        return false
    cadejo_negro_capturado = true
    corrupcion_cadejo_negro = 100
    if not guardar_inventario_equipamiento():
        cadejo_negro_capturado = false
        return false
    captura_cadejo_negro_actualizada.emit()
    avisar_evento("¡Espíritu del Cadejo Negro capturado! Corrupción: 100%", "exito")
    print("CADEJO NEGRO CAPTURADO | CORRUPCIÓN: 100%")
    return true

func companero_esta_desbloqueado(id_companero: String) -> bool:
    return bool(companeros_desbloqueados.get(id_companero, false))
func desbloquear_companero(id_companero: String) -> bool:
    if id_companero.strip_edges() == "":
        return false
    if companero_esta_desbloqueado(id_companero):
        return true
    companeros_desbloqueados[id_companero] = true
    inventario_actualizado.emit()
    companero_actualizado.emit(id_companero)
    print("COMPAÑERO DESBLOQUEADO: ", id_companero)
    guardar_inventario_equipamiento()
    return true
func seleccionar_companero(id_companero: String) -> bool:
    if not tecomate_esta_equipado():
        print("NO PUEDES INVOCAR COMPAÑERO: equipa el Tecomate de los Espíritus.")
        return false
    if not companero_esta_desbloqueado(id_companero):
        print("COMPAÑERO NO DESBLOQUEADO: ", id_companero)
        return false
    companero_activo = id_companero
    companero_actualizado.emit(id_companero)
    print("COMPAÑERO ACTIVO: ", id_companero)
    return true
func retirar_companero_activo() -> bool:
    if companero_activo == "":
        return false
    companero_activo = ""
    companero_actualizado.emit("")
    print("COMPAÑERO RETIRADO")
    return true
func obtener_companero_activo() -> String:
    if not tecomate_esta_equipado():
        return ""
    return companero_activo
var inventario: Dictionary = {
    "fragmento_esencia": {"nombre": "Fragmento de esencia", "tipo": "Material", "cantidad": 0, "rareza": "Común", "descripcion": "Fragmento de energía obtenido de criaturas.", "icono": "res://iconos/fragmento_esencia.png"}
}
# =========================================================
# EQUIPO INICIAL Y PRUEBA TEMPORAL
# =========================================================
# Guardado separado del progreso del héroe y del Cadejo Blanco.
# =========================================================
# COFRES DEL SENDERO DE LOS GUARDIANES - GUARDADO PERSISTENTE
# =========================================================
const ARCHIVO_COFRES: String = "user://cofres_abiertos.save"
var cofres_abiertos: Dictionary = {}

func cofre_esta_abierto(id_cofre: String) -> bool:
    return bool(cofres_abiertos.get(id_cofre, false))

func registrar_cofre_abierto(id_cofre: String) -> void:
    if id_cofre.strip_edges().is_empty() or cofre_esta_abierto(id_cofre):
        return
    cofres_abiertos[id_cofre] = true
    guardar_cofres()

func guardar_cofres() -> void:
    var archivo: FileAccess = FileAccess.open(ARCHIVO_COFRES, FileAccess.WRITE)
    if archivo == null:
        push_error("No se pudieron guardar los cofres: " + str(FileAccess.get_open_error()))
        return
    archivo.store_var(cofres_abiertos)
    archivo.close()

func cargar_cofres() -> void:
    cofres_abiertos = {}
    if not FileAccess.file_exists(ARCHIVO_COFRES):
        return
    var archivo: FileAccess = FileAccess.open(ARCHIVO_COFRES, FileAccess.READ)
    if archivo == null:
        push_error("No se pudieron cargar los cofres: " + str(FileAccess.get_open_error()))
        return
    var datos: Variant = archivo.get_var()
    archivo.close()
    if datos is Dictionary:
        cofres_abiertos = datos.duplicate(true)
    else:
        push_warning("Archivo de cofres invalido; se usara un registro vacio.")

const ARCHIVO_INVENTARIO: String = "user://inventario_equipamiento.save"
var _inventario_cargado: bool = false
func guardar_inventario_equipamiento() -> bool:
    if not _inventario_cargado:
        return false
    var datos: Dictionary = {
        "version": 1,
        "inventario": inventario.duplicate(true),
        "cartas_desbloqueadas": cartas_desbloqueadas.duplicate(true),
        "guantes_seleccionados": guantes_seleccionados,
        "guantes_puestos": guantes_puestos,
        "atributos_guantes": atributos_guantes.duplicate(true),
        "cartas_por_guantes": cartas_por_guantes.duplicate(true),
        "tecomate_equipado": tecomate_equipado,
        "id_tecomate_equipado": obtener_tecomate_equipado(),
        "companeros_desbloqueados": companeros_desbloqueados.duplicate(true),
        "cadejo_negro_capturado": cadejo_negro_capturado,
        "corrupcion_cadejo_negro": corrupcion_cadejo_negro
    }
    var archivo: FileAccess = FileAccess.open(ARCHIVO_INVENTARIO, FileAccess.WRITE)
    if archivo == null:
        push_error("No se pudo guardar el inventario: " + str(FileAccess.get_open_error()))
        return false
    archivo.store_var(datos)
    var error_guardado: Error = archivo.get_error()
    archivo.close()
    if error_guardado != OK:
        push_error("Error al escribir inventario: " + str(error_guardado))
        return false
    print("INVENTARIO Y EQUIPAMIENTO GUARDADOS")
    return true
func cargar_inventario_equipamiento() -> void:
    if not FileAccess.file_exists(ARCHIVO_INVENTARIO):
        print("INVENTARIO: primera partida sin guardado anterior")
        return
    var archivo: FileAccess = FileAccess.open(ARCHIVO_INVENTARIO, FileAccess.READ)
    if archivo == null:
        push_error("No se pudo leer el inventario: " + str(FileAccess.get_open_error()))
        return
    var datos: Variant = archivo.get_var()
    archivo.close()
    if not datos is Dictionary:
        push_warning("Archivo de inventario no válido; no se sobrescribirá automáticamente")
        _inventario_cargado = false
        return
    if datos.get("inventario") is Dictionary:
        inventario = datos["inventario"].duplicate(true)
    if datos.get("cartas_desbloqueadas") is Dictionary:
        cartas_desbloqueadas = datos["cartas_desbloqueadas"].duplicate(true)
    if datos.get("atributos_guantes") is Dictionary:
        var guardados: Dictionary = datos["atributos_guantes"]
        for id_guantes in atributos_guantes.keys():
            if guardados.get(id_guantes) is Dictionary:
                var atributos: Dictionary = guardados[id_guantes]
                var nivel_refinado: int = clampi(int(atributos.get("refinado", 0)), 0, MAX_REFINADO_GUANTES)
                atributos_guantes[id_guantes]["refinado"] = nivel_refinado
                var bonos: Array[int] = BONOS_REFINADO_REFORZADOS if id_guantes == "guantes_reforzados" else BONOS_REFINADO_AVENTURERO
                atributos_guantes[id_guantes]["defensa_refinado"] = bonos[nivel_refinado]
    if datos.get("cartas_por_guantes") is Dictionary:
        var ranuras_guardadas: Dictionary = datos["cartas_por_guantes"]
        for id_guantes in cartas_por_guantes.keys():
            if ranuras_guardadas.get(id_guantes) is Array:
                var ranuras: Array = ranuras_guardadas[id_guantes]
                if ranuras.size() == ranuras_por_guantes[id_guantes]:
                    cartas_por_guantes[id_guantes] = ranuras.duplicate()
    guantes_seleccionados = str(datos.get("guantes_seleccionados", "guantes_aventurero"))
    guantes_puestos = str(datos.get("guantes_puestos", "guantes_aventurero"))
    # Cadena vacía significa que el héroe decidió ir sin guantes.
    # No equipar automáticamente guantes al cargar el guardado.
    if guantes_puestos != "" and (not es_guante(guantes_puestos) or not tiene_objeto(guantes_puestos)):
        guantes_puestos = ""
    if not tiene_objeto(guantes_seleccionados):
        guantes_seleccionados = guantes_puestos
    # Migración: las partidas antiguas solo tenían el booleano del tecomate normal.
    var id_guardado: String = str(datos.get("id_tecomate_equipado", ""))
    if not datos.has("id_tecomate_equipado") and bool(datos.get("tecomate_equipado", false)):
        id_guardado = ID_TECOMATE_ESPIRITUS
    if es_tecomate(id_guardado) and tiene_objeto(id_guardado):
        id_tecomate_equipado = id_guardado
        tecomate_equipado = true
    else:
        id_tecomate_equipado = ""
        tecomate_equipado = false
    if datos.get("companeros_desbloqueados") is Dictionary:
        companeros_desbloqueados = datos["companeros_desbloqueados"].duplicate(true)
    cadejo_negro_capturado = bool(datos.get("cadejo_negro_capturado", false))
    corrupcion_cadejo_negro = clampi(int(datos.get("corrupcion_cadejo_negro", 100)), 0, 100) if cadejo_negro_capturado else 100
    # Una invocación activa no se reanuda automáticamente al cargar.
    companero_activo = ""
    # Sincroniza metadatos antiguos con el catálogo nuevo sin tocar cantidades.
    for id_objeto in [ID_TECOMATE_ESPIRITUS, ID_TECOMATE_LEGENDARIO]:
        if inventario.has(id_objeto):
            for clave in ["nombre", "tipo", "rareza", "descripcion", "icono"]:
                inventario[id_objeto][clave] = catalogo_objetos[id_objeto][clave]
    fragmentos_esencia = obtener_cantidad_objeto("fragmento_esencia")
    print("INVENTARIO CARGADO | Guantes: ", guantes_puestos, " | Tecomate: ", tecomate_equipado)
func _ready() -> void:
    cargar_progreso_cadejo_blanco()
    cargar_inventario_equipamiento()
    cargar_cofres()
    # Los guantes iniciales se obtendran explorando la Casa del Explorador.
    _inventario_cargado = true
    guardar_inventario_equipamiento()
    inventario_actualizado.emit()
    equipamiento_actualizado.emit()
    tecomate_actualizado.emit()
func asignar_region_y_afinidad() -> void:
    var centroamerica: Array = ["El Salvador", "Guatemala", "Honduras", "Nicaragua", "Costa Rica", "Panamá", "Belice"]
    if pais in centroamerica:
        region = "Centroamérica"
        afinidad = "Naturaleza"
    else:
        region = ""
        afinidad = ""
    print("==============================")
    print("DATOS DEL JUGADOR")
    print("País: ", pais)
    print("Región: ", region)
    print("Afinidad: ", afinidad)
    print("==============================")
func agregar_objeto(id_objeto: String, nombre_objeto: String, tipo_objeto: String, cantidad: int = 1, rareza: String = "Común") -> void:
    if cantidad <= 0:
        return
    if inventario.has(id_objeto):
        inventario[id_objeto]["cantidad"] += cantidad
    else:
        var datos: Dictionary = catalogo_objetos.get(id_objeto, {})
        inventario[id_objeto] = {
            "nombre": datos.get("nombre", nombre_objeto),
            "tipo": datos.get("tipo", tipo_objeto),
            "cantidad": cantidad,
            "rareza": datos.get("rareza", rareza),
            "descripcion": datos.get("descripcion", ""),
            "icono": datos.get("icono", "")
        }
    if id_objeto == "fragmento_esencia":
        fragmentos_esencia = obtener_cantidad_objeto("fragmento_esencia")
    inventario_actualizado.emit()
    objeto_obtenido.emit(id_objeto, cantidad)
    guardar_inventario_equipamiento()
func agregar_objeto_catalogo(id_objeto: String, cantidad: int = 1) -> void:
    if not catalogo_objetos.has(id_objeto):
        push_warning("Objeto desconocido: " + id_objeto)
        return
    var datos: Dictionary = catalogo_objetos[id_objeto]
    agregar_objeto(id_objeto, str(datos.get("nombre", "Objeto")), str(datos.get("tipo", "Material")), cantidad, str(datos.get("rareza", "Común")))
func agregar_fragmentos_esencia(cantidad: int) -> void:
    agregar_objeto_catalogo("fragmento_esencia", cantidad)
func obtener_cantidad_objeto(id_objeto: String) -> int:
    if not inventario.has(id_objeto):
        return 0
    return int(inventario[id_objeto].get("cantidad", 0))
func obtener_objeto(id_objeto: String) -> Dictionary:
    if not inventario.has(id_objeto):
        return {}
    return inventario[id_objeto].duplicate(true)
func tiene_objeto(id_objeto: String, cantidad: int = 1) -> bool:
    if cantidad <= 0:
        return false
    return obtener_cantidad_objeto(id_objeto) >= cantidad
func consumir_objeto(id_objeto: String, cantidad: int = 1) -> bool:
    if cantidad <= 0 or not tiene_objeto(id_objeto, cantidad):
        return false
    inventario[id_objeto]["cantidad"] -= cantidad
    if id_objeto == "fragmento_esencia":
        fragmentos_esencia = obtener_cantidad_objeto("fragmento_esencia")
    if id_objeto == id_tecomate_equipado and obtener_cantidad_objeto(id_objeto) <= 0:
        tecomate_equipado = false
        id_tecomate_equipado = ""
        companero_activo = ""
        tecomate_actualizado.emit()
        companero_actualizado.emit("")
    inventario_actualizado.emit()
    guardar_inventario_equipamiento()
    return true
# El desbloqueo es irreversible durante la partida, pero no equipa la carta.
func carta_esta_desbloqueada(id_carta: String) -> bool:
    return bool(cartas_desbloqueadas.get(id_carta, false))
func puede_desbloquear_ceniza_cipitio() -> bool:
    return tiene_objeto(ID_CARTA_CENIZA) and not carta_esta_desbloqueada(ID_CARTA_CENIZA) and tiene_objeto("ceniza_ancestral", COSTO_CENIZA_CIPITIO)
func desbloquear_ceniza_cipitio() -> bool:
    if not puede_desbloquear_ceniza_cipitio():
        return false
    # Se consumen las cenizas, pero nunca la carta.
    if not consumir_objeto("ceniza_ancestral", COSTO_CENIZA_CIPITIO):
        return false
    cartas_desbloqueadas[ID_CARTA_CENIZA] = true
    inventario_actualizado.emit()
    carta_desbloqueada.emit(ID_CARTA_CENIZA)
    print("CARTA DESBLOQUEADA: Ceniza del Cipitío")
    print("Cenizas consumidas: ", COSTO_CENIZA_CIPITIO)
    guardar_inventario_equipamiento()
    return true
# =========================================================
# EQUIPAMIENTO DE CARTAS EN GUANTES
# =========================================================
func es_guante(id_guantes: String) -> bool:
    return ranuras_por_guantes.has(id_guantes)
func seleccionar_guantes(id_guantes: String) -> bool:
    if not es_guante(id_guantes) or not tiene_objeto(id_guantes):
        return false
    guantes_seleccionados = id_guantes
    equipamiento_actualizado.emit()
    guardar_inventario_equipamiento()
    return true
func poner_guantes(id_guantes: String) -> bool:
    if not seleccionar_guantes(id_guantes):
        return false
    guantes_puestos = id_guantes
    equipamiento_actualizado.emit()
    inventario_actualizado.emit()
    print("GUANTES PUESTOS: ", id_guantes)
    guardar_inventario_equipamiento()
    return true
func desequipar_guantes() -> bool:
    if guantes_puestos == "":
        return false
    var id_anterior: String = guantes_puestos
    guantes_puestos = ""
    equipamiento_actualizado.emit()
    inventario_actualizado.emit()
    guardar_inventario_equipamiento()
    print("GUANTES DESEQUIPADOS: ", id_anterior)
    return true
func obtener_ranuras(id_guantes: String) -> Array:
    return cartas_por_guantes.get(id_guantes, []).duplicate()
func carta_esta_equipada(id_carta: String) -> bool:
    for id_guantes in cartas_por_guantes:
        if id_carta in cartas_por_guantes[id_guantes]:
            return true
    return false
func guantes_de_carta(id_carta: String) -> String:
    for id_guantes in cartas_por_guantes:
        if id_carta in cartas_por_guantes[id_guantes]:
            return str(id_guantes)
    return ""
func puede_equipar_carta(id_carta: String, id_guantes: String = "", ranura: int = 0) -> bool:
    if id_guantes == "":
        id_guantes = guantes_seleccionados
    if not es_guante(id_guantes) or not tiene_objeto(id_guantes):
        return false
    if not catalogo_objetos.has(id_carta) or str(catalogo_objetos[id_carta].get("tipo", "")) != "Carta":
        return false
    if not tiene_objeto(id_carta) or not carta_esta_desbloqueada(id_carta):
        return false
    var espacios: Array = cartas_por_guantes[id_guantes]
    return ranura >= 0 and ranura < espacios.size() and str(espacios[ranura]) == "" and not carta_esta_equipada(id_carta)
func equipar_carta_guantes(id_carta: String, id_guantes: String = "", ranura: int = 0) -> bool:
    if id_guantes == "":
        id_guantes = guantes_seleccionados
    if not puede_equipar_carta(id_carta, id_guantes, ranura):
        return false
    cartas_por_guantes[id_guantes][ranura] = id_carta
    equipamiento_actualizado.emit()
    inventario_actualizado.emit()
    print("CARTA EQUIPADA: ", id_carta, " EN: ", id_guantes, " RANURA: ", ranura + 1)
    guardar_inventario_equipamiento()
    return true
func quitar_carta_guantes(id_carta: String) -> bool:
    var id_guantes: String = guantes_de_carta(id_carta)
    if id_guantes == "":
        return false
    var ranura: int = cartas_por_guantes[id_guantes].find(id_carta)
    cartas_por_guantes[id_guantes][ranura] = ""
    equipamiento_actualizado.emit()
    inventario_actualizado.emit()
    print("CARTA RETIRADA: ", id_carta, " DE: ", id_guantes)
    guardar_inventario_equipamiento()
    return true
func carta_activa(id_carta: String) -> bool:
    return id_carta in obtener_ranuras(guantes_puestos)
