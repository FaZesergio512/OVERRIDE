
extends Node

const CAR_PATHS = [
	"../carproj",
	"../carproj2",
	"../carproj3",
	"../carproj4"
]


func _ready():
	multiplayer.peer_connected.connect(_on_peer_changed)
	multiplayer.peer_disconnected.connect(_on_peer_changed)

	if multiplayer.is_server():
		call_deferred("asignar_vehiculos")
	else:
		# Solicitar al servidor la asignación de vehículos.
		call_deferred("solicitar_asignacion")


func solicitar_asignacion():
	if multiplayer.is_server():
		asignar_vehiculos()
	else:
		rpc_id(1, "solicitar_asignacion_servidor")


@rpc("any_peer", "call_remote", "reliable")
func solicitar_asignacion_servidor():
	if not multiplayer.is_server():
		return

	asignar_vehiculos()


func _on_peer_changed(_id: int):
	if multiplayer.is_server():
		call_deferred("asignar_vehiculos")


func asignar_vehiculos():
	if not multiplayer.is_server():
		return

	# El servidor ocupa el primer vehículo.
	var jugadores: Array[int] = [1]

	var clientes = multiplayer.get_peers()
	clientes.sort()

	for id in clientes:
		jugadores.append(int(id))

	print("ASIGNANDO VEHICULOS A: ", jugadores)

	for i in range(CAR_PATHS.size()):
		var carro = get_node_or_null(CAR_PATHS[i])

		if carro == null:
			push_error("No se encontró el vehículo: " + CAR_PATHS[i])
			continue

		var ocupado = i < jugadores.size()
		var propietario = 1

		if ocupado:
			propietario = jugadores[i]

		carro.rpc("aplicar_asignacion", propietario, ocupado)

		print(
			"CARRO: ", carro.name,
			" | PROPIETARIO: ", propietario,
			" | OCUPADO: ", ocupado
		)
