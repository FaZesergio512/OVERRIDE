
extends VehicleBody3D

# MOTOR
const ENGINE_POWER = 10000.0
const REVERSE_POWER = 5000.0
const BRAKE_FORCE = 100.0

# DIRECCION
const MAX_STEER = 0.45
const HIGH_SPEED_STEER = 0.16
const STEER_SPEED = 2.0
const SPEED_LIMIT_FOR_STEERING = 35.0

# SONIDOS
@onready var motor_audio: AudioStreamPlayer3D = get_node_or_null("AudioStreamPlayer3D")
@onready var ralenti_audio: AudioStreamPlayer3D = get_node_or_null("AudioStreamPlayer3D2")
@onready var camera_pivot = get_node_or_null("CameraPivot")

var vehiculo_activo := false


func _ready():
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0.0, -0.8, 0.0)

	# Esperar la asignación del servidor.
	freeze = true
	set_physics_process(false)

	if motor_audio:
		motor_audio.stop()

	if ralenti_audio:
		ralenti_audio.stop()

	if camera_pivot and camera_pivot.has_method("set_camera_active"):
		camera_pivot.set_camera_active(false)


@rpc("any_peer", "call_local", "reliable")
func aplicar_asignacion(propietario: int, ocupado: bool):
	# Solo aceptar asignaciones enviadas por el servidor.
	var emisor = multiplayer.get_remote_sender_id()

	if not multiplayer.is_server() and emisor != 1:
		return

	# El servidor establece la autoridad en todos los peers.
	set_multiplayer_authority(propietario, true)

	vehiculo_activo = ocupado

	var es_mi_vehiculo = (
		ocupado
		and multiplayer.get_unique_id() == propietario
	)

	# Solo el propietario simula la física.
	freeze = not es_mi_vehiculo
	set_physics_process(es_mi_vehiculo)

	# Activar exclusivamente la cámara local.
	if camera_pivot and camera_pivot.has_method("set_camera_active"):
		camera_pivot.set_camera_active(es_mi_vehiculo)

	# Sonidos del vehículo local.
	if motor_audio:
		if es_mi_vehiculo:
			if not motor_audio.playing:
				motor_audio.play()
			motor_audio.volume_db = -30.0
		else:
			motor_audio.stop()

	if ralenti_audio:
		if es_mi_vehiculo:
			if not ralenti_audio.playing:
				ralenti_audio.play()
			ralenti_audio.volume_db = -3.0
		else:
			ralenti_audio.stop()

	print(
		"VEHICULO: ", name,
		" | PROPIETARIO: ", propietario,
		" | MI ID: ", multiplayer.get_unique_id(),
		" | LO CONTROLO: ", es_mi_vehiculo
	)


func _physics_process(delta):
	if not vehiculo_activo or not is_multiplayer_authority():
		return

	var direction = Input.get_axis("steer_right", "steer_left")
	var speed = linear_velocity.length()

	var factor = clamp(speed / SPEED_LIMIT_FOR_STEERING, 0.0, 1.0)
	var steering_limit = lerp(MAX_STEER, HIGH_SPEED_STEER, factor)
	var target_steering = direction * steering_limit

	steering = move_toward(
		steering,
		target_steering,
		delta * STEER_SPEED
	)

	var acelerador = Input.get_action_strength("accelerate")
	var reversa = Input.get_action_strength("reverse")

	engine_force = acelerador * ENGINE_POWER - reversa * REVERSE_POWER
	brake = Input.get_action_strength("brake") * BRAKE_FORCE

	var intensidad = max(acelerador, reversa)

	if motor_audio:
		motor_audio.volume_db = move_toward(
			motor_audio.volume_db,
			lerp(-30.0, -3.0, intensidad),
			delta * 15.0
		)

		motor_audio.pitch_scale = lerp(0.85, 1.4, intensidad)

	if ralenti_audio:
		ralenti_audio.volume_db = move_toward(
			ralenti_audio.volume_db,
			lerp(-3.0, -30.0, intensidad),
			delta * 15.0
		)
