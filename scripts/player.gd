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
	visuals.add_child(cloak)
			
	var scarf := MeshInstance3D.new()
	var scarf_mesh := CylinderMesh.new()
	scarf_mesh.top_radius = 0.28
	scarf_mesh.bottom_radius = 0.30
	scarf_mesh.height = 0.16
	scarf.mesh = scarf_mesh
	scarf.position = Vector3(0, 1.18, 0)
	var scarf_mat := StandardMaterial3D.new()
	scarf_mat.albedo_color = Color(0.88, 0.28, 0.22)
	scarf.material_override = scarf_mat
	visuals.add_child(scarf)
		
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position = Vector3(0, 1.45, 0)
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.95, 0.84, 0.76)
	head.material_override = head_mat
	visuals.add_child(head)
			
			# Camera pivot (rotates up/down)
	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0, 1.48, 0)
	add_child(head_pivot)
		
	spring_arm = SpringArm3D.new()
	spring_arm.spring_length = 4.2
	spring_arm.add_excluded_object(get_rid())
	head_pivot.add_child(spring_arm)
		
	camera = Camera3D.new()
	camera.current = true
	spring_arm.add_child(camera)
		
			# Handheld lantern (stays visible in both 1st and 3rd person)
	var lantern := MeshInstance3D.new()
	var lantern_mesh := BoxMesh.new()
	lantern_mesh.size = Vector3(0.16, 0.22, 0.16)
	lantern.mesh = lantern_mesh
	lantern.position = Vector3(0.45, -0.25, -0.55)
	lantern_mat = StandardMaterial3D.new()
	lantern_mat.emission_enabled = true
	lantern.material_override = lantern_mat
	head_pivot.add_child(lantern)
		
	lantern_light = OmniLight3D.new()
	lantern_light.position = Vector3(0.45, -0.2, -0.65)
	lantern_light.shadow_enabled = true
	head_pivot.add_child(lantern_light)
		
			
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENS)
		head_pivot.rotate_x(-event.relative.y * MOUSE_SENS)
		head_pivot.rotation.x = clamp(head_pivot.rotation.x, deg_to_rad(-75), deg_to_rad(70))
					
		if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
						
			if event.is_action_pressed("ui_cancel"):
				if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				else:
					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
									
					if event.is_action_pressed("switch_view"):
						is_first_person = not is_first_person
						_apply_view_mode()
						state_changed.emit(is_lantern_mode, is_first_person)
										
						if event.is_action_pressed("switch_mode"):
							is_lantern_mode = not is_lantern_mode
							_apply_mode_visuals()
							state_changed.emit(is_lantern_mode, is_first_person)
											
							if event.is_action_pressed("interact"):
								interact_requested.emit()
												
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * 1.8 * delta
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
															
			var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
			var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
															
			var speed := WALK_SPEED
			if Input.is_action_pressed("sprint"):
				speed = SPRINT_SPEED if not is_lantern_mode else SPRINT_SPEED * 0.85
																
				if direction != Vector3.ZERO:
					velocity.x = move_toward(velocity.x, direction.x * speed, 45.0 * delta)
					velocity.z = move_toward(velocity.z, direction.z * speed, 45.0 * delta)
				else:
					velocity.x = move_toward(velocity.x, 0.0, 35.0 * delta)
					velocity.z = move_toward(velocity.z, 0.0, 35.0 * delta)
																		
					move_and_slide()
																		
																		# Respawn if player falls off map edges
					if global_position.y < -10.0:
						global_position = Vector3(0, 5, 0)
						velocity = Vector3.ZERO
																			
						_check_zone()
																			
																			
func _apply_view_mode() -> void:
	visuals.visible = not is_first_person
	spring_arm.spring_length = 0.0 if is_first_person else 4.2
																				
																				
func _apply_mode_visuals() -> void:
	if is_lantern_mode:
		lantern_mat.albedo_color = Color(1.0, 0.55, 0.15)
		lantern_mat.emission = Color(1.0, 0.45, 0.1)
		lantern_mat.emission_energy_multiplier = 3.2
		lantern_light.light_color = Color(1.0, 0.6, 0.25)
		lantern_light.light_energy = 3.5
		lantern_light.omni_range = 16.0
	else:
		lantern_mat.albedo_color = Color(0.4, 0.75, 1.0)
		lantern_mat.emission = Color(0.35, 0.7, 1.0)
		lantern_mat.emission_energy_multiplier = 1.4
		lantern_light.light_color = Color(0.55, 0.8, 1.0)
		lantern_light.light_energy = 1.0
		lantern_light.omni_range = 7.0
																							
																							
func _check_zone() -> void:
	var new_zone := "Misty Meadow"
	if global_position.x > 10.0:
		new_zone = "Ember Ridge"
	elif global_position.z < -8.0:
		new_zone = "Ancient Ruins"
																										
		if new_zone != current_zone:
			current_zone = new_zone
			zone_changed.emit(current_zone)
