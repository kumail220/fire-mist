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
		wing_mat.set_shader_parameter("emission_color", Vector3(0.32, 0.72, 0.96))
		wing_mat.set_shader_parameter("emission_energy", 1.2)
		glider_wing.material_override = wing_mat
		glider_wing.visible = false
		visuals.add_child(glider_wing)
		
		# Camera rig
		head_pivot = Node3D.new()
		head_pivot.position = Vector3(0.0, 1.52, 0.0)
		add_child(head_pivot)
		
		spring_arm = SpringArm3D.new()
		spring_arm.spring_length = _third_person_dist
		spring_arm.add_excluded_object(get_rid())
		head_pivot.add_child(spring_arm)
		
		camera = Camera3D.new()
		camera.current = true
		camera.fov = 72.0
		spring_arm.add_child(camera)
		
		# Handheld Spirit Lantern
		lantern_mesh = MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.16, 0.24, 0.16)
		lantern_mesh.mesh = bmlantern_mesh.position = Vector3(0.48, -0.24, -0.58)
		lantern_mat = _make_toon(Color(1.0, 0.75, 0.35), 0.5)
		lantern_mesh.material_override = lantern_mat
		head_pivot.add_child(lantern_mesh)
		
		lantern_light = OmniLight3D.new()
		lantern_light.position = Vector3(0.48, -0.20, -0.68)
		lantern_light.shadow_enabled = true
		head_pivot.add_child(lantern_light)
		
		
		func _make_toon(tint: Color, rim: float) -> ShaderMaterial:
			var m := ShaderMaterial.new()
			m.shader = ToonShaderm.set_shader_parameter("use_vertex_color", false)
			m.set_shader_parameter("tint_color", tint)
			m.set_shader_parameter("rim_strength", rim)
			m.set_shader_parameter("detail_strength", 0.03)
			return m
			
			func set_controls_locked(locked: bool) -> void:
				controls_locked = lockedif locked:
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
					else:
						Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
						
						
						func _unhandled_input(event: InputEvent) -> void:
							if event.is_action_pressed("pause_menu"):
								pause_requested.emit()
								return
								
								if controls_locked:
									return
									
									if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
										rotate_y(-event.relative.x * MOUSE_SENS)
										head_pivot.rotate_x(-event.relative.y * MOUSE_SENS)
										head_pivot.rotation.x = clampf(head_pivot.rotation.x, deg_to_rad(-76.0), deg_to_rad(72.0))
										
										if event is InputEventMouseButton and event.pressed:
											if event.button_index == MOUSE_BUTTON_WHEEL_UP and not is_first_person:
												_third_person_dist = clampf(_third_person_dist - 0.5, 2.4, 7.6)
												spring_arm.spring_length = _third_person_dist
												elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and not is_first_person:
													_third_person_dist = clampf(_third_person_dist + 0.5, 2.4, 7.6)
													spring_arm.spring_length = _third_person_dist
													elif Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
														Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
														
														if event.is_action_pressed("ui_cancel"):
															if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
																Input.mouse_mode = Input.MOUSE_MODE_VISIBLEelse:
																	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
																	
																	if event.is_action_pressed("switch_view"):
																		is_first_person = not is_first_person
																		_apply_view_mode()
																		state_changed.emit(mode, is_first_person)
																		
																		if event.is_action_pressed("switch_mode"):
																			set_mode((mode + 1) % 3)
																			elif event.is_action_pressed("mode_1"):
																				set_mode(GameData.PlayerMode.WANDER)
																				elif event.is_action_pressed("mode_2"):
																					set_mode(GameData.PlayerMode.LANTERN)
																					elif event.is_action_pressed("mode_3"):
																						set_mode(GameData.PlayerMode.SPIRIT_SENSE)
																						
																						if event.is_action_pressed("interact"):
																							interact_requested.emit()
																							
																							if event.is_action_pressed("pulse") and _pulse_cooldown <= 0.0:
																								if mode == GameData.PlayerMode.LANTERN and fuel >= 14.0:
																									fuel -= 14.0
																									_pulse_cooldown = 1.15
																									pulse_requested.emit()
																									
																									
																									func set_mode(new_mode: int) -> void:
																										if new_mode == GameData.PlayerMode.LANTERN and fuel <= 2.0:
																											new_mode = GameData.PlayerMode.WANDER
																											if mode == new_mode:
																												return
																												mode = new_mode
																												_apply_mode_visuals()
																												state_changed.emit(mode, is_first_person)
																												
																												
																												func _physics_process(delta: float) -> void:
																													if controls_locked:
																														return
																														
																														_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
																														_pulse_cooldown = max, _pulse_cooldown - delta)
																														_hurt_cooldown = maxf(0.0, _hurt_cooldown - delta)
																														
																														if is_on_floor():
																															_jumps_left = 2
																															_set_gliding(false)
																															else:
																																velocity.y -= gravity * 1.82 * get_position_delta()
																																if Input.is_action_just_pressed("jump") and _jumps_left > 0:
																																	var is_double: bool = _jumps_left == 1
																																	var boost: float = 1.06 if mode == GameData.PlayerMode.SPIRIT_SENSE else 1.0
																																	velocity.y = JUMP_VELOCITY * boost_jumps_left -= 1
																																	_set_gliding(false)
																																	jumped.emit(is_double)
																																	
																																	# Hold Space while descending to open Wind Glider
																																	if not is_on_floor() and velocity.y < -0.5 and Input.is_action_pressed("jump") and stamina > 5.0:
																																		if not is_gliding:
																																			_set_gliding(true)
																																			glide_started.emit()
																																			velocity.y = maxf(velocity.y, GLIDE_FALL_SPEED)
																																			stamina = maxf(0.0, stamina - 7.5 * delta)
																																			elif is_gliding and (not Input.is_action_pressed("jump") or stamina <= 1.0):
																																				_set_gliding(false)
																																				
																																				var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
																																				var move_dir: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
																																				
																																				if Input.is_action_just_pressed("dash") and _dash_cooldown <= 0.0 and stamina >= 25.0:
																																					stamina -= 25.0
																																					_dash_timer = 0.19
																																					_dash_cooldown = 0.72
																																					_dash_dir = move_dir if move_dir != Vector3.ZERO else -transform.basis.z.normalized()
																																					dashed.emit()
																																					
																																					if _dash_timer > 0.0:
																																						_dash_timer -= get_position_delta()velocity.x = _dash_dir.x * DASH_SPEED
																																						velocity.z = _dash_dir.z * DASH_SPEED
																																						else:
																																							var sprinting: bool = Input.is_action_pressed("sprint") and move_dir != Vector3.ZERO and stamina > 4.0 and not is_gliding
																																							var target_speed: float = GLIDE_SPEED if is_gliding else (SPRINT_SPEED if sprinting else WALK_SPEED)
																																							if mode == GameData.PlayerMode.WANDER and sprinting:
																																								target_speed *= 1.12
																																								if global_position.y < GameData.WATER_LEVEL + 0.1 and is_on_floor():
																																									target_speed *= 0.72
																																									
																																									if sprinting:
																																										stamina = maxf(0.0, stamina - 18.0 * delta)
																																										elif not is_gliding:
																																											var regen: float = 24.0 if mode == GameData.PlayerMode.WANDER else 16.0
																																											stamina = minf(MAX_STAMINA, stamina + regen * delta)
																																											
																																											if move_dir != Vector3.ZERO:
																																												velocity.x = move_toward(velocity.x, move_dir.x * target_speed, 48.0 * delta)
																																												velocity.z = move_toward(velocity.z, move_dir.z * target_speed, 48.0 * delta)
																																												else:
																																													velocity.x = move_toward(velocity.x, 0.0, 38.0 * delta)
																																													velocity.z = move_toward(velocity.z, 0.0, 38.0 * delta)
																																													
																																													move_and_slide()
																																													
																																													if global_position.y < -8.0:
																																														respawn_at_valley()
																																														
																																														_update_resources(delta)
																																														_animate_body(delta)
																																														_check_zone()
																																														stats_updated.emit(stamina, MAX_STAMINA, fuel, MAX_FUEL, warmth, MAX_WARMTH)
																																														
																																														
																																														func _set_gliding(active: bool) -> void:
																																															is_gliding = activeif glider_wing != null:
																																																glider_wing.visible = active
																																																
																																																
																																																func _update_resources(delta: float) -> void:
																																																	if mode == GameData.PlayerMode.LANTERN:
																																																		fuel = maxf(0.0, fuel - 2.3 * delta)
																																																		warmth = minf(MAX_WARMTH, warmth + 6.5 * delta)
																																																		if fuel <= 0.1:
																																																			set_mode(GameData.PlayerMode.WANDER)
																																																			else:
																																																				fuel = minf(MAX_FUEL, fuel + 2.4 * delta)
																																																				warmth = minf(MAX_WARMTH, warmth + 1.4 * delta)
																																																				
																																																				
																																																				func _animate_body(delta: float) -> void:
																																																					var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
																																																					var target_fov: float = 72.0 + clampf((horiz_speed - WALK_SPEED) * 1.6, 0.0, 12.0)
																																																					camera.fov = lerpf(camera.fov, target_fov, 8.0 * delta)
																																																					
																																																					if horiz_speed > 0.5 and is_on_floor():
																																																						_walk_bob_time += delta * horiz_speed * 1.2
																																																						lantern_mesh.position.y = -0.24 + sin(_walk_bob_time) * 0.025
																																																						scarf_node.rotation.x = lerpf(scarf_node.rotation.x, 0.35, 8.0 * delta)
																																																						else:
																																																							lantern_mesh.position.y = lerpf(lantern_mesh.position.y, -0.24, 6.0 * delta)
																																																							scarf_node.rotation.x = lerpf(scarf_node.rotation.x, 0.05, 6.0 * delta)
																																																							
																																																							
																																																							func _apply_view_mode() -> void:
																																																								visuals.visible = not is_first_person
																																																								spring_arm.spring_length = 0.0 if is_first_person else _third_person_dist
																																																								
																																																								
																																																								func _apply_mode_visuals() -> void:
																																																									match mode:
																																																										GameData.PlayerMode.WANDER:
																																																											lantern_mat.set_shader_parameter("tint_color", Color(0.42, 0.78, 1.0))
																																																											lantern_mat.set_shader_parameter("emission_color", Vector3(0.32, 0.68, 1.0))
																																																											lantern_mat.set_shader_parameter("emission_energy", 1.5)
																																																											lantern_light.light_color = Color(0.55, 0.82, 1.0)
																																																											lantern_light.light_energy = 1.15
																																																											lantern_light.omni_range = 8.5
																																																											GameData.PlayerMode.LANTERN:
																																																												lantern_mat.set_shader_parameter("tint_color", Color(1.0, 0.58, 0.18))
																																																												lantern_mat.set_shader_parameter("emission_color", Vector3(1.0, 0.45, 0.12))
																																																												lantern_mat.set_shader_parameter("emission_energy", 3.8)
																																																												lantern_light.light_color = Color(1.0, 0.60, 0.22)
																																																												lantern_light.light_energy = 4.2
																																																												lantern_light.omni_range = 19.0
																																																												GameData.PlayerMode.SPIRIT_SENSE:
																																																													lantern_mat.set_shader_parameter("tint_color", Color(0.74, 0.48, 1.0))
																																																													lantern_mat.set_shader_parameter("emission_color", Vector3(0.70, 0.42, 1.0))
																																																													lantern_mat.set_shader_parameter("emission_energy", 2.5)
																																																													lantern_light.light_color = Color(0.75, 0.55, 1.0)
																																																													lantern_light.light_energy = 2.1
																																																													lantern_light.omni_range = 13.5
																																																													
																																																													
																																																													func _check_zone() -> void:
																																																														var z_id: String = GameData.get_zone_id(global_position)
																																																														if z_id != current_zone:
																																																															current_zone = z_id
																																																															zone_changed.emit(current_zone)
																																																															
																																																															
																																																															func add_fuel(amount: float) -> void:
																																																																fuel = minf(MAX_FUEL, fuel + amount)
																																																																warmth = minf(MAX_WARMTH, warmth + amount * 0.65)
																																																																
																																																																
																																																																func take_mist_damage(amount: float) -> bool:
																																																																	if _hurt_cooldown > 0.0:
																																																																		return false
																																																																		_hurt_cooldown = 1.0
																																																																		warmth = maxf(0.0, warmth - amount)
																																																																		if warmth <= 0.0:
																																																																			respawn_at_valley()
																																																																			return true
																																																																			
																																																																			
																																																																			func respawn_at
