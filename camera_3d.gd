extends Camera3D

@export var mouse_sensitivity := 0.005
@export var zoom_speed := 2.0
@export var min_distance := 2.0
@export var max_distance := 100.0

var distance := 20.0
var yaw := 0.0
var pitch := 0.0
var dragging := false


func _ready():
	position = Vector3(0, 0, distance)
	look_at(Vector3.ZERO)


func _input(event):

	# Mouse buttons / scrolling
	if event is InputEventMouseButton:

		# Start/stop dragging
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed

		# Zoom in
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			distance -= zoom_speed
			distance = clamp(distance, min_distance, max_distance)
			update_camera()

		# Zoom out
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			distance += zoom_speed
			distance = clamp(distance, min_distance, max_distance)
			update_camera()


	# Rotate only while dragging
	if event is InputEventMouseMotion and dragging:
		yaw -= event.relative.x * mouse_sensitivity
		pitch += event.relative.y * mouse_sensitivity

		# Prevent flipping upside down
		pitch = clamp(
			pitch,
			-PI / 2.0 + 0.01,
			PI / 2.0 - 0.01
		)

		update_camera()


func update_camera():
	var x = distance * cos(pitch) * sin(yaw)
	var y = distance * sin(pitch)
	var z = distance * cos(pitch) * cos(yaw)

	position = Vector3(x, y, z)

	# Always look at the center
	look_at(Vector3.ZERO)
