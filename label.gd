extends Label

var url = "http://localhost:8080/api/sessions"
var json
var headers = ["Content-Type: application/json"]
var data_to_send = ""
var sessionId = ""


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	text = "Click me to get link."
	json = JSON.stringify(data_to_send)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass	
	
func _on_request_completed(result, response_code, headers, body):
	var json = JSON.parse_string(body.get_string_from_utf8())
	sessionId = json["sessionId"]
	print(json["sessionId"])


func _create_session() -> String:
	$HTTPRequest.request_completed.connect(_on_request_completed)
	$HTTPRequest.request(url, headers, HTTPClient.METHOD_POST, json)

	return json[sessionId]

	
	
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_create_session()
			
			
			#DisplayServer.clipboard_set("https://earlbug.github.io/motion_capture_patient/")
			
