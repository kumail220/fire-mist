extends CharacterBody3D

signal state_changed(lantern_on: bool, first_person: bool)
signal zone_changed(zone_name: String)
signal interact_requested

const WALK_SPEED := 6.5
const SPRINT_SPEED := 10.5
const JUMP_VELOCITY := 8.2
const MOUSE_SENS := 0.0025

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_first_person: bool = false
var is_lantern_mode: bool = false
var current_zone: String = ""

var visuals: Node3D
var head_pivot: Node3D
var spring_arm: SpringArm3D
var camera: Camera3D
var lantern_light: OmniLight3D
var lantern_mat: StandardMaterial3D


func _ready() -> void:
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50)
	_build_player_nodes()
	_apply_mode_visuals()
	_apply_view_mode()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	
func _build_player_nodes() -> void:
		# Physics collider
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.38
		cap.height = 1.7
		col.shape = cap
		col.position = Vector3(0, 0.85, 0)
		add_child(col)
		
		# Stylized anime cloak character (hidden in 1st-person)
		visuals = Node3D.new()
		add_child(visuals)
		
		var cloak := MeshInstance3D.new()
		var cloak_mesh := CylinderMesh.new()
		cloak_mesh.top_radius = 0.24
		cloak_mesh.bottom_radius = 0.42
		cloak_mesh.height = 1.1
		cloak.mesh = cloak_mesh
		cloak.position = Vector3(0, 0.65, 0)
		var cloak_mat := StandardMaterial3D.new()
		cloak_mat.albedo_color = Color(0.16, 0.18, 0.28)
		cloak.material_override = cloak_mat
