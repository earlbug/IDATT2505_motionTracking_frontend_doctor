extends HBoxContainer

@export var recieverPath := "/root/Node3D/PoseReciever"
@onready var status_dot: ColorRect = $ColorRect
@onready var status_label: Label = $Label


enum ServerStatus {
	CONNECTED,
	DISCONNECTED,
	CONNECTING
}



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var websocket = get_node(recieverPath)
	
	websocket.webSocketConnected.connect(_on_connected)
	websocket.webSocketDisconnected.connect(_on_disConnected)
	websocket.webSocketConnecting.connect(_on_connecting)


func _on_connected():
	set_server_status(ServerStatus.CONNECTED)

func _on_disConnected():
	set_server_status(ServerStatus.DISCONNECTED)

func _on_connecting():
	set_server_status(ServerStatus.CONNECTING)
	

func set_server_status(status: ServerStatus):
	match status:
		ServerStatus.CONNECTED:
			status_dot.color = Color.GREEN
			status_label.text = "Connected"

		ServerStatus.DISCONNECTED:
			status_dot.color = Color.RED
			status_label.text = "Disconnected"

		ServerStatus.CONNECTING:
			status_dot.color = Color.YELLOW
			status_label.text = "Connecting..."

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
