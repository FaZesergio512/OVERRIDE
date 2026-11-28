
extends Control

# CONFIGURACION
const PORT = 7777
const MAX_PLAYERS = 3
const SERVER_IP = "127.0.0.1"
const RACE_SCENE = "res://pista2.tscn"

var peer: ENetMultiplayerPeer
var entrando_carrera := false
@export var carproj : PackedScene


func _ready():
	print("LOBBY INICIADO")

	# EVENTOS MULTIJUGADOR
	if not multiplayer.connected_to_server.is_connected(conexion_exitosa):
		multiplayer.connected_to_server.connect(conexion_exitosa)

	if not multiplayer.connection_failed.is_connected(conexion_fallida):
		multiplayer.connection_failed.connect(conexion_fallida)

	if not multiplayer.server_disconnected.is_connected(servidor_desconectado):
		multiplayer.server_disconnected.connect(servidor_desconectado)

	if not multiplayer.peer_connected.is_connected(jugador_conectado):
		multiplayer.peer_connected.connect(jugador_conectado)

	if not multiplayer.peer_disconnected.is_connected(jugador_desconectado):
		multiplayer.peer_disconnected.connect(jugador_desconectado)


# CREAR SALA
func _on_hostsala_pressed() -> void:
	print("CREANDO SALA...")

	peer = ENetMultiplayerPeer.new()

	var resultado = peer.create_server(PORT, MAX_PLAYERS)

	if resultado != OK:
		print("ERROR AL CREAR SALA: ", error_string(resultado))
		return

	multiplayer.multiplayer_peer = peer

	print("SALA CREADA")
	print("ID DEL SERVIDOR: ", multiplayer.get_unique_id())

	entrar_carrera()


# UNIRSE A SALA
func _on_unirse_pressed() -> void:
	print("CONECTANDO AL SERVIDOR...")

	peer = ENetMultiplayerPeer.new()

	var resultado = peer.create_client(SERVER_IP, PORT)

	if resultado != OK:
		print("ERROR AL CONECTAR: ", error_string(resultado))
		return

	multiplayer.multiplayer_peer = peer

	print("CONECTANDO A: ", SERVER_IP)


# CONEXION EXITOSA
func conexion_exitosa():
	print("CONEXION EXITOSA")
	print("MI ID REAL: ", multiplayer.get_unique_id())

	entrar_carrera()


# CARGAR CARRERA
func entrar_carrera():
	if entrando_carrera:
		return

	entrando_carrera = true

	print("CARGANDO PISTA: ", RACE_SCENE)

	var resultado = get_tree().change_scene_to_file(RACE_SCENE)

	if resultado != OK:
		entrando_carrera = false
		print("ERROR AL CARGAR PISTA: ", error_string(resultado))


# JUGADOR CONECTADO
func jugador_conectado(id):
	print("JUGADOR CONECTADO: ", id)


# JUGADOR DESCONECTADO
func jugador_desconectado(id):
	print("JUGADOR DESCONECTADO: ", id)


# ERROR DE CONEXION
func conexion_fallida():
	print("NO SE PUDO CONECTAR AL SERVIDOR")


# SERVIDOR DESCONECTADO
func servidor_desconectado():
	print("EL SERVIDOR SE DESCONECTO")
