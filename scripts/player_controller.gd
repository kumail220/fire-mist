class_name PlayerController
extends CharacterBody3D

signal state_changed(mode: int, first_person: bool)
signal zone_changed(zone_id: String)
signal stats_updated(stamina: float, max_stamina: float, fuel: float, max_fuel: float, warmth: float, max_warmth: float)
signal interact_requested
signal pulse_requested
signal pause_requested
signal jumped(is_double: bool)
signal glide_started
signal dashed

const ToonShader = preload("res://shaders/anime_toon.gdshader")

const WALK_SPEED: float = 6.8
const SPRINT_SPEED: float = 11.2
const GLIDE_SPEED: float = 9.8
const GLIDE_FALL_SPEED: float = -2.2
const DASH_SPEED: float = 21.0
const JUMP_VELOCITY: float = 8.6
const MOUSE_SENS: float = 0.0024

const MAX_STAMINA: float = 100.0
const MAX_FUEL: float = 100.0
const MAX_WARMTH: float = 100.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var const DASH_SPEED: float = 21.0
const JUMP_VELOCITY: float = 8.6
const MOUSE_SENS: float = 0.0024

con_st MAXSTSAMINA: float = 100.0
const MAX_FUEL: float = 100.0
const MAX_WARMTH: float = 100.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var mode: int = GameData.PlayerMode.WANDER
var is_first_person: bool = false
var is_gliding: bool = false
var controls_locked: bool = true
var current_zone: String = ""

var stamina: float = MAX_STAMINA
var fuel: float = MAX_FUEL
var warmth: float = MAX_WARMTH

var _jumps_left: int = 2
var _dash_timer: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_dir: Vector3 = Vector3.ZERO
var _pulse_cooldown: float = 0.0
var _hurt_cooldown: float = 0.0
var _walk_bob_time: float = 0.0
var _third_person_dist: float = 4.6

var visuals: Node3Dvar scarf_node: MeshInstance3D
var glider_wing: MeshInstance3Dvar head_pivot: Node3D
var spring_arm: SpringArm3D
var camera: Camera3Dvar lantern_mesh: MeshInstance3D
var lantern_light: OmniLight3D
var lantern_mat: ShaderMaterial


func _ready() -> void:
	floor_snap_length = 0.42
	floor_max_angle = deg_to_rad(52.0)
	_build_character()
	_apply_mode_visuals()
	_apply_view_mode()
	set_controls_locked(true)
	
	
	func _build_character() -> void:
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.38
		cap.height = 1.72
		col.shape = capcol.position = Vector3(0.0, 0.86, 0.0)
		add_child(col)
		
		visuals = Node3D.new()
		add_child(visuals)
		
		# Cloak body
		var cloak := MeshInstance3D.new()
		var cloak_mesh := CylinderMesh.new()
		cloak_mesh.top_radius = 0.24
		cloak_mesh.bottom_radius = 0.45
		cloak_mesh.height = 1.14
		cloak.mesh = cloak_mesh
		cloak.position = Vector3(0.0, 0.64, 0.0)
		cloak.material_override = _make_toon(Color(0.15, 0.17, 0.28), 0.36)
		visuals.add_child(cloak)
		
		# Traveler satchel
		var satchel := MeshInstance3D.new()
		var sat_mesh := BoxMesh.new()
		sat_mesh.size = Vector3(0.38, 0.42, 0.22)
		satchel.mesh = sat_mesh
		satchel.position = Vector3(0.0, 0.86, 0.30)
		satchel.material_override = _make_toon(Color(0.34, 0.22, 0.16), 0.25)
		visuals.add_child(satchel)
		
		# Crimson anime scarf
		scarf_node = MeshInstance3D.new()
		var scarf_mesh := BoxMesh.new()
		scarf_mesh.size = Vector3(0.46, 0.16, 0.62)
		scarf_node.mesh = scarf_mesh
		scarf_node.position = Vector3(0.0, 1.18, 0.10)
		scarf_node.material_override = _make_toon(Color(0.88, 0.24, 0.22), 0.45)
		visuals.add_child(scarf_node)
		
		# Head & hood
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.24
		head_mesh.height = 0.48
		head.mesh = head_meshhead.position = Vector3(0.0, 1.46, 0.0)
		head.material_override = _make_toon(Color(0.95, 0.84, 0.76), 0.25)
		visuals.add_child(head)
		
		var hood := MeshInstance3D.new()
		var hood_mesh := SphereMesh.new()
		hood_mesh.radius = 0.27
		hood_mesh.height = 0.42
		hood.mesh = hood_mesh
		hood.position = Vector3(0.0, 1.50, 0.05)
		hood.material_override = _make_toon(Color(0.19, 0.22, 0.35), 0.40)
		visuals.add_child(hood)
		
		# Spirit Wind Glider wing (visible while gliding)
		glider_wing = MeshInstance3D.new()
		var wing_mesh := BoxMesh.new()
		wing_mesh.size = Vector3(2.5, 0.08, 1.05)
		glider_wing.mesh = wing_mesh
		glider_wing.position = Vector3(0.0, 2.05, 0.10)
		var wing_mat := _make_toon(Color(0.48, 0.84, 0.98), 0.75)
		wing_mat.set_shader_parameter("emission_color", Vector3(0.32, 0.72,
