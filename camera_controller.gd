
extends Node3D

@export var sensitivity: float = 0.003
@export var min_vertical_angle: float = -35.0
@export var max_vertical_angle: float = 25.0

var horizontal_angle: float = 0.0
var vertical_angle: float = -10.0
var camara_activa := false

@onready var camera: Camera3D = $Camera3D


func _ready():
	camera.current = false
	update_camera()


func set_camera_active(activa: bool):
	camara_activa = activa
	camera.current = activa

	if activa:
		camera.make_current()
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent):
	if not camara_activa:
		return

	if event is InputEventMouseMotion:
		horizontal_angle -= event.relative.x * sensitivity

		vertical_angle -= event.relative.y * sensitivity

		vertical_angle = clamp(
			vertical_angle,
			min_vertical_angle,
			max_vertical_angle
		)

		update_camera()

	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	if event is InputEventMouseButton and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func update_camera():
	rotation.y = horizontal_angle
	camera.rotation.x = deg_to_rad(vertical_angle)
