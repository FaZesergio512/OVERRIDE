
extends Node3D

# CONFIGURACION
const PORT = 7777
const MAX_PLAYERS = 8
const RACE_SCENE = "res://pista2.tscn"

# INTERFAZ
var crear_boton: Button
var unirse_boton: Button
var ip_input: LineEdit
var estado: Label

var entrando_carrera := false


func _ready():
	# MOSTRAR ID DEL JUGADOR
	print("MI ID DE JUGADOR: ", multiplayer.get_unique_id())

	# BUSCAR ELEMENTOS DEL LOBBY
	crear_boton = find_child("CrearPartida", true, false) as Button
	unirse_boton = find_child("UnirsePartida", true, false) as Button
	ip_input = find_child("DireccionIP", true, false) as LineEdit
	estado = find_child("EstadoConexion", true, false) as Label

	if crear_boton == null or unirse_boton == null:
		push_error("Faltan los botones del lobby")
		return

	if ip_input == null or estado == null:
		push_error("Falta DireccionIP o EstadoConexion")
		return

	# CONECTAR BOTONES
	crear_boton.pressed.connect(crear_partida)
	unirse_boton.pressed.connect(unirse_partida)

	# EVENTOS MULTIJUGADOR
	multiplayer.peer_connected.connect(jugador_conectado)
	multiplayer.peer_disconnected.connect(jugador_desconectado)
	multiplayer.connected_to_server.connect(conexion_exitosa)
	multiplayer.connection_failed.connect(conexion_fallida)
	multiplayer.server_disconnected.connect(servidor_desconectado)

	estado.text = "Esperando jugadores..."


# CREAR PARTIDA
func crear_partida():
	var peer = ENetMultiplayerPeer.new()
	var resultado = peer.create_server(PORT, MAX_PLAYERS)

	if resultado != OK:
		estado.text = "Error al crear servidor"
		print("ERROR SERVIDOR: ", error_string(resultado))
		return

	multiplayer.multiplayer_peer = peer

	print("SERVIDOR CREADO EN PUERTO: ", PORT)
	print("ID DEL SERVIDOR: ", multiplayer.get_unique_id())

	estado.text = "Servidor creado. Entrando a carrera..."

	entrar_carrera()


# UNIRSE A PARTIDA
func unirse_partida():
	var ip = ip_input.text.strip_edges()

	if ip.is_empty():
		estado.text = "Escribe la IP del servidor"
		return

	var peer = ENetMultiplayerPeer.new()
	var resultado = peer.create_client(ip, PORT)

	if resultado != OK:
		estado.text = "Error al iniciar conexion"
		print("ERROR CLIENTE: ", error_string(resultado))
		return

	multiplayer.multiplayer_peer = peer

	print("INTENTANDO CONECTAR A: ", ip)
	estado.text = "Conectando a " + ip


# CONEXION EXITOSA
func conexion_exitosa():
	print("CONEXION EXITOSA")
	print("MI ID DE JUGADOR: ", multiplayer.get_unique_id())

	estado.text = "Conectado. Entrando a carrera..."

	entrar_carrera()


# ENTRAR A LA CARRERA
func entrar_carrera():
	if entrando_carrera:
		return

	entrando_carrera = true

	print("CARGANDO PISTA: ", RACE_SCENE)

	var resultado = get_tree().change_scene_to_file(RACE_SCENE)

	if resultado != OK:
		entrando_carrera = false
		print("ERROR CARGANDO PISTA: ", error_string(resultado))


# JUGADOR CONECTADO
func jugador_conectado(id):
	print("JUGADOR CONECTADO: ", id)


# JUGADOR DESCONECTADO
func jugador_desconectado(id):
	print("JUGADOR DESCONECTADO: ", id)


# CONEXION FALLIDA
func conexion_fallida():
	estado.text = "No se pudo conectar al servidor"
	print("CONEXION FALLIDA")


# SERVIDOR DESCONECTADO
func servidor_desconectado():
	estado.text = "Servidor desconectado"
	print("SERVIDOR DESCONECTADO")
