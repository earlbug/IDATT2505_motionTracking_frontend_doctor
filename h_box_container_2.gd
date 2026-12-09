extends HBoxContainer

@export var receiverPath := "/root/Node3D/PoseReciever"
@onready var label = $Label
@onready var button = $Button
var patientURL

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	var receiver = get_node(receiverPath)
	
	receiver.sessionCreated.connect(_on_session_created)
	receiver.webSocketConnected.connect(_on_connected)
	receiver.webSocketDisconnected.connect(_on_disConnected)
	receiver.webSocketConnecting.connect(_on_connecting)
	button.pressed.connect(_on_button_pressed)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_button_pressed():
	# Set the contents of the clipboard
	DisplayServer.clipboard_set(self.patientURL)
	


func _on_session_created(patientURL:String):
	self.patientURL = patientURL
	label.text = patientURL
	
func _on_connected():
	visible = true
	
func _on_disConnected():
	visible = false
	
func _on_connecting():
	visible = false
