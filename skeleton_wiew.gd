# SkeletonView.gd
extends Node3D

@export var receiver_path:= "../PoseReciever"
@export_range(0.05, 1.0) var smoothing := 0.6   # 1.0 = no smoothing
@export var min_visibility := 0.5
@export var joint_radius := 0.025
@export var bone_radius := 0.01

const CONNECTIONS := [
	[0,1],[1,2],[2,3],[3,7],[0,4],[4,5],[5,6],[6,8],[9,10],            # face
	[11,12],[11,13],[13,15],[12,14],[14,16],                            # shoulders, arms
	[15,17],[15,19],[15,21],[17,19],[16,18],[16,20],[16,22],[18,20],    # hands
	[11,23],[12,24],[23,24],                                            # torso
	[23,25],[25,27],[27,29],[29,31],[27,31],                            # left leg
	[24,26],[26,28],[28,30],[30,32],[28,32],                            # right leg
]

var _joints: Array[MeshInstance3D] = []
var _bones: Array[MeshInstance3D] = []
var _pts := PackedVector3Array()


func _ready() -> void:
	print("skeleton view ready")
	var joint_mat := StandardMaterial3D.new()
	joint_mat.albedo_color = Color(1.0, 0.35, 0.25)
	var bone_mat := StandardMaterial3D.new()
	bone_mat.albedo_color = Color(0.9, 0.9, 0.95)

	var sphere := SphereMesh.new()
	sphere.radius = joint_radius
	sphere.height = joint_radius * 2.0
	for i in 33:
		var m := MeshInstance3D.new()
		m.mesh = sphere
		m.material_override = joint_mat
		add_child(m)
		_joints.append(m)

	var cyl := CylinderMesh.new()
	cyl.top_radius = bone_radius
	cyl.bottom_radius = bone_radius
	cyl.height = 1.0                      # scaled per frame to bone length
	for c in CONNECTIONS:
		var m := MeshInstance3D.new()
		m.mesh = cyl
		m.material_override = bone_mat
		add_child(m)
		_bones.append(m)

	get_node(receiver_path).pose_received.connect(_on_pose)


func _on_pose(points: PackedVector3Array, vis: PackedFloat32Array) -> void:
	print("_on_pose invoked")
	if _pts.size() != points.size():
		_pts = points.duplicate()
	else:
		for i in points.size():
			_pts[i] = _pts[i].lerp(points[i], smoothing)

	for i in _joints.size():
		_joints[i].position = _pts[i]
		_joints[i].visible = vis[i] >= min_visibility

	for i in CONNECTIONS.size():
		var a: int = CONNECTIONS[i][0]
		var b: int = CONNECTIONS[i][1]
		var bone := _bones[i]
		bone.visible = vis[a] >= min_visibility and vis[b] >= min_visibility
		if bone.visible:
			_place_bone(bone, _pts[a], _pts[b])


func _place_bone(bone: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var dir := b - a
	var length := dir.length()
	if length < 0.0001:
		return
	var y := dir / length
	var ref := Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.99 else Vector3.RIGHT
	var x := y.cross(ref).normalized()
	var z := x.cross(y)
	bone.transform = Transform3D(Basis(x, y * length, z), (a + b) * 0.5)
