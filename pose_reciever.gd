# PoseReceiver.gd
extends Node
 	
signal pose_received(points: PackedVector3Array, visibility: PackedFloat32Array)
signal webSocketDisconnected
signal webSocketConnected
signal webSocketConnecting
signal sessionCreated(patientURL: String)

@export var doctorUrl := ""
@export var sessionUrl := "http://localhost:8080/api/sessions"
@export var reconnect_delay := 2.0

var _ws := WebSocketPeer.new()
var _was_open := false
var _retry_timer := 0.0

var sessionId = ""
var data_to_send = ""
var headers = ["Content-Type: application/json"]
var json

func _ready() -> void:
	json = JSON.stringify(data_to_send)
	_create_session()
	_connect()


func _connect() -> void:
	_ws = WebSocketPeer.new()
	print("trying to connect to Ws: " + doctorUrl)
	webSocketConnecting.emit()
	var err := _ws.connect_to_url(doctorUrl)
	if err != OK:
		webSocketDisconnected.emit()
		push_warning("WebSocket connect failed: %s" % error_string(err))
	else:
		webSocketConnected.emit()


func _process(delta: float) -> void:
	_ws.poll()
	match _ws.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			if not _was_open:
				_was_open = true
				print("Pose stream connected")
			# Drain the queue, keep only the newest frame
			var latest := ""
			while _ws.get_available_packet_count() > 0:
				latest = _ws.get_packet().get_string_from_utf8()
			if latest != "":
				print("packet recieved")
				_handle(latest)
		WebSocketPeer.STATE_CLOSED:
			if _was_open:
				_was_open = false
				print("Pose stream closed, retrying...")
			_retry_timer += delta
			if _retry_timer >= reconnect_delay:
				_retry_timer = 0.0
				_connect()


func _handle(text: String) -> void:
	var data = JSON.parse_string(text)
	if data == null:
		print("packet contained null")
		return
	var lms = data.get("landmarks", null) if data is Dictionary else data
	if not (lms is Array) or lms.size() < 33:
		print("Landmarks are not array or array in wrong size.")
		return
	print("landmark format OK")
	
	var pts := PackedVector3Array()
	var vis := PackedFloat32Array()
	pts.resize(lms.size())
	vis.resize(lms.size())
	for i in lms.size():
		var l = lms[i]
		# MediaPipe: x right, y DOWN, z toward camera is negative.
		# Godot:     x right, y UP,   z toward camera is positive.
		pts[i] = Vector3(l.x, -l.y, -l.z)
		vis[i] = l.get("visibility", 1.0)
	print("emiting frame to view: 1. pts: ", pts.get(0), " 1. vis: ", vis.get(0))
	pose_received.emit(pts, vis)

func _on_request_completed(result, response_code, headers, body):
	var json = JSON.parse_string(body.get_string_from_utf8())
	sessionId = json["sessionId"]
	doctorUrl = json["doctorWebSocketUrl"]
	sessionCreated.emit(json["patientWebSocketUrl"])
	print("sessionID: ", json["sessionId"])
	print("URL to send to patient: ", json["patientWebSocketUrl"])


func _create_session() -> void:
	$HTTPRequest.request_completed.connect(_on_request_completed)
	$HTTPRequest.request(sessionUrl, headers, HTTPClient.METHOD_POST, json)
