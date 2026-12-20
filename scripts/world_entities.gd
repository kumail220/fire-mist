class_name WorldEntities
extends RefCounted

const ToonShader = preload("res://shaders/anime_toon.gdshader")


class EmberShrine extends Node3D:
	signal player_entered(shrine: EmberShrine)
	signal player_exited(shrine: EmberShrine)
	
	var shrine_id: int = 0
	var title: String = "Ember Shrine"
	var lore: String = ""
	var is_lit: bool = false
	
	var _crystal: MeshInstance3Dvar _crystal_mat: ShaderMaterial
	var _ring_a: MeshInstance3Dvar _ring_b: MeshInstance3D
	var _aura_beam: MeshInstance3Dvar _light: OmniLight3D
	var _embers: GPUParticles3Dvar _base_crystal_y: float = 2.45
	
	func setup(data: Dictionary) -> void:
		shrine_id = data["id"]
		title = data["title"]
		lore = data["lore"]
		var p2: Vector2 = data["pos"]
		var y: float = GameData.get_height(p2.x, p2.y)
		position = Vector3(p2.x, y, p2.y)
		_build_shrine()
		
		func _build_shrine() -> void:
			var stone_mat := ShaderMaterial.new()
			stone_mat.shader = ToonShaderstone_mat.set_shader_parameter("use_vertex_color", false)
			stone_mat.set_shader_parameter("tint_color", Color(0.38, 0.40, 0.48))
			stone_mat.set_shader_parameter("rim_strength", 0.35)
			
			_add_solid_part(Vector3(0.0, 0.45, 0.0), Vector3(3.4, 0.9, 3.4), stone_mat)
			_add_solid_part(Vector3(0.0, 1.15, 0.0), Vector3(1.9, 0.6, 1.9), stone_mat)
			
			for ox in [-1.35, 1.35]:
				for oz in [-1.35, 1.35]:
					_add_solid_part(Vector3(ox, 1.55, oz), Vector3(0.40, 1.9, 0.40), stone_mat)
					
					_crystal = MeshInstance3D.new()
					var cm := BoxMesh.new()
					cm.size = Vector3(0.70, 1.18, 0.70)
					_crystal.mesh = cm_crystal.position = Vector3(0.0, _base_crystal_y, 0.0)
					_crystal.rotation_degrees = Vector3(20.0, 45.0, 20.0)
					
					_crystal_mat = ShaderMaterial.new()
					_crystal_mat.shader = ToonShader_crystal_mat.set_shader_parameter("use_vertex_color", false)
					_crystal_mat.set_shader_parameter("tint_color", Color(0.28, 0.42, 0.56))
					_crystal_mat.set_shader_parameter("emission_color", Vector3(0.20, 0.45, 0.72))
					_crystal_mat.set_shader_parameter("emission_energy", 1.0)
					_crystal_mat.set_shader_parameter("pulse_speed", 2.4)
					_crystal_mat.set_shader_parameter("pulse_amount", 0.35)
					_crystal.material_override = _crystal_mat
					add_child(_crystal)
					
					var ring_mat := StandardMaterial3D.new()
					ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHAring_mat.albedo_color = Color(1.0, 0.64, 0.24, 0.85)
					
					_ring_a = MeshInstance3D.new()
					var ta := TorusMesh.new()
					ta.inner_radius = 1.15
					ta.outer_radius = 1.28
					_ring_a.mesh = ta_ring_a.position = Vector3(0.0, 2.45, 0.0)
					_ring_a.material_override = ring_mat
					_ring_a.visible = false
					add_child(_ring_a)
					
					_ring_b = MeshInstance3D.new()
					var tb := TorusMesh.new()
					tb.inner_radius = 1.45
					tb.outer_radius = 1.56
					_ring_b.me tb
					_ring_b.position = Vector3(0.0, 2.45, 0.0)
					_ring_b.material_override = ring_mat
					_ring_b.visible = false
					add_child(_ring_b)
					
					_aura_beam = MeshInstance3D.new()
					var beam := CylinderMesh.new()
					beam.top_radius = 0.25
					beam.bottom_radius = 1.55
					beam.height = 12.0
					beam.cap_top = false
					beam.cap_bottom = false
					_aura_beam.mesh = beam_aura_beam.position = Vector3(0.0, 6.2, 0.0)
					var beam_mat := StandardMaterial3D.new()
					beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHAbeam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
					beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
					beam_mat.albedo_color = Color(1.0, 0.56, 0.20, 0.22)
					_aura_beam.material_override = beam_mat
					_aura_beam.visible = false
					add_child(_aura_beam)
					
					_light = OmniLight3D.new()
					_light.position = Vector3(0.0, 2.7, 0.0)
					_light.light_color = Color(0.36, 0.60, 0.92)
					_light.light_energy = 1.2
					_light.omni_range = 10.5
					add_child(_light)
					
					_embers = GPUParticles3D.new()
					_embers.amount = 42
					_embers.lifetime = 2.8
					_embers.emitting = false
					_embers.position = Vector3(0.0, 2.2, 0.0)
					
					var proc := ParticleProcessMaterial.new()
					proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHEREproc.emission_sphere_radius = 0.9
					proc.gravity = Vector3(0.0, 1.5, 0.0)
					proc.initial_velocity_min = 0.35
					proc.initial_velocity_max = 1.0
					_embers.process_material = proc
					var em_mesh := SphereMesh.new()
					em_mesh.radius = 0.07
					em_mesh.height = 0.14
					var em_mat := StandardMaterial3D.new()
					em_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					em_mat.albedo_color = Color(1.0, 0.62, 0.22)
					em_mesh.material = em_mat_embers.draw_pass_1 = em_mesh
					add_child(_embers)
					
					var area := Area3D.new()
					area.position = Vector3(0.0, 1.6, 0.0)
					add_child(area)
					var col := CollisionShape3D.new()
					var s := SphereShape3D.new()
					s.radius = 3.8
					col.shape = sarea.add_child(col)
					
					area.body_entered.connect(_on_body_entered)
					area.body_exited.connect(_on_body_exited)
					
					func _add_solid_part(pos: Vector3, size: Vector3, mat: Material) -> void:
						var body := StaticBody3D.new()
						body.position = posadd_child(body)
						
						var m := MeshInstance3D.new()
						var bm := BoxMesh.new()
						bm.size = sizem.mesh = bmm.material_override = matbody.add_child(m)
						
						var c := CollisionShape3D.new()
						var bs := BoxShape3D.new()
						bs.size = sizec.shape = bsbody.add_child(c)
						
						func _process(delta: float) -> void:
							if _crystal == null:
								return
								var rot_speed: float = 2.0 if is_lit else 0.75
								_crystal.rotate_y(rot_speed * delta)
								var t: float = Time.get_ticks_msec() * 0.0025
								_crystal.position.y = _base_crystal_y + sin(t + float(shrine_id)) * 0.20
								
								if is_lit:
									_ring_a.rotate_y(1.8 * delta)
									_ring_a.rotate_x(0.8 * delta)
									_ring_b.rotate_y(-1.4 * delta)
									_ring_b.rotate_z(0.9 * delta)
									
									func ignite(instant: bool = false) -> bool:
										if is_lit:
											return false
											is_lit = true
											_crystal_mat.set_shader_parameter("tint_color", Color(1.0, 0.62, 0.22))
											_crystal_mat.set_shader_parameter("emission_color", Vector3(1.0, 0.48, 0.14))
											_crystal_mat.set_shader_parameter("emission_energy", 4.2)
											_light.light_color = Color(1.0, 0.56, 0.20)
											_light.light_energy = 5.5
											_light.omni_range = 22.0
											_ring_a.visible = true
											_ring_b.visible = true
											_aura_beam.visible = true
											_embers.emitting = true
											return not instant
											func _on_body_entered(body: Node3D) -> void:
												if body is PlayerController:
													player_entered.emit(self)
													
													func _on_body_exited(body: Node3D) -> void:
														if body is PlayerController:
															player_exited.emit(self)
															
															
															class MistWisp extends Node3D:
																signal touched_player(wisp: MistWisp)
																
																var _point_a: Vector2var _point_b: Vector2
																var _progress: float = 0.0
																var _dir: float = 1.0
																var _speed: float = 0.20
																var _stun_timer: float = 0.0
																var _target_player: Node3D = null
																
																var _core: MeshInstance3Dvar _ring: MeshInstance3D
																var _light: OmniLight3D
																
																func setup(a: Vector2, b: Vector2, phase: float = 0.0, player_ref: Node3D = null) -> void:
																	_point_a = a_point_b = b_progress = fmod(phase, 1.0)
																	_target_player = player_ref
																	_build_visuals()
																	_update_patrol_pos(0.0)
																	
																	func _build_visuals() -> void:
																		_core = MeshInstance3D.new()
																		var sm := SphereMesh.new()
																		sm.radius = 0.46
																		sm.height = 0.92
																		_core.mesh = sm
																		var mat := ShaderMaterial.new()
																		mat.shader = ToonShadermat.set_shader_parameter("use_vertex_color", false)
																		mat.set_shader_parameter("tint_color", Color(0.56, 0.34, 0.96))
																		mat.set_shader_parameter("emission_color", Vector3(0.54, 0.26, 0.98))
																		mat.set_shader_parameter("emission_energy", 3.2)
																		mat.set_shader_parameter("pulse_speed", 4.0)
																		mat.set_shader_parameter("pulse_amount", 0.4)
																		_core.material_override = matadd_child(_core)
																		
																		_ring = MeshInstance3D.new()
																		var tm := TorusMesh.new()
																		tm.inner_radius = 0.64
																		tm.outer_radius = 0.80
																		_ring.mesh = tm_ring.material_override = matadd_child(_ring)
																		
																		_light = OmniLight3D.new()
																		_light.light_color = VisualShaderNodeColorConstant
																		
														###
														s_name WorldEntities
														extends RefCounted
														
														const ToonShader = preload("res://shaders/anime_toon.gdshader")
														
														
														class EmberShrine extends Node3D:
															signal player_entered(shrine: EmberShrine)
															signal player_exited(shrine: EmberShrine)
															
															var shrine_id: int = 0
															var title: String = "Ember Shrine"
															var lore: String = ""
															var is_lit: bool = false
															
															var _crystal: MeshInstance3Dvar _crystal_mat: ShaderMaterial
															var _ring_a: MeshInstance3Dvar _ring_b: MeshInstance3D
															var _aura_beam: MeshInstance3Dvar _light: OmniLight3D
															var _embers: GPUParticles3Dvar _base_crystal_y: float = 2.45
															
															func setup(data: Dictionary) -> void:
																shrine_id = data["id"]
																title = data["title"]
																lore = data["lore"]
																var p2: Vector2 = data["pos"]
																var y: float = GameData.get_height(p2.x, p2.y)
																position = Vector3(p2.x, y, p2.y)
																_build_shrine()
																
																func _build_shrine() -> void:
																	var stone_mat := ShaderMaterial.new()
																	stone_mat.shader = ToonShaderstone_mat.set_shader_parameter("use_vertex_color", false)
																	stone_mat.set_shader_parameter("tint_color", Color(0.38, 0.40, 0.48))
																	stone_mat.set_shader_parameter("rim_strength", 0.35)
																	
																	_add_solid_part(Vector3(0.0, 0.45, 0.0), Vector3(3.4, 0.9, 3.4), stone_mat)
																	_add_solid_part(Vector3(0.0, 1.15, 0.0), Vector3(1.9, 0.6, 1.9), stone_mat)
																	
																	for ox in [-1.35, 1.35]:
																		for oz in [-1.35, 1.35]:
																			_add_solid_part(Vector3(ox, 1.55, oz), Vector3(0.40, 1.9, 0.40), stone_mat)
																			
																			_crystal = MeshInstance3D.new()
																			var cm := BoxMesh.new()
																			cm.size = Vector3(0.70, 1.18, 0.70)
																			_crystal.mesh = cm_crystal.position = Vector3(0.0, _base_crystal_y, 0.0)
																			_crystal.rotation_degrees = Vector3(20.0, 45.0, 20.0)
																			
																			_crystal_mat = ShaderMaterial.new()
																			_crystal_mat.shader = ToonShader_crystal_mat.set_shader_parameter("use_vertex_color", false)
																			_crystal_mat.set_shader_parameter("tint_color", Color(0.28, 0.42, 0.56))
																			_crystal_mat.set_shader_parameter("emission_color", Vector3(0.20, 0.45, 0.72))
																			_crystal_mat.set_shader_parameter("emission_energy", 1.0)
																			_crystal_mat.set_shader_parameter("pulse_speed", 2.4)
																			_crystal_mat.set_shader_parameter("pulse_amount", 0.35)
																			_crystal.material_override = _crystal_mat
																			add_child(_crystal)
																			
																			var ring_mat := StandardMaterial3D.new()
																			ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
																			ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHAring_mat.albedo_color = Color(1.0, 0.64, 0.24, 0.85)
																			
																			_ring_a = MeshInstance3D.new()
																			var ta := TorusMesh.new()
																			ta.inner_radius = 1.15
																			ta.outer_radius = 1.28
																			_ring_a.mesh = ta_ring_a.position = Vector3(0.0, 2.45, 0.0)
																			_ring_a.material_override = ring_mat
																			_ring_a.visible = false
																			add_child(_ring_a)
																			
																			_ring_b = MeshInstance3D.new()
																			var tb := TorusMesh.new()
																			tb.inner_radius = 1.45
																			tb.outer_radius = 1.56
																			_ring_b.mesh = tb_ring_b.position = Vector3(0.0, 2.45, 0.0)
																			_ring_b.material_override = ring_mat
																			_ring_b.visible = false
																			add_child(_ring_b)
																			
																			_aura_beam = MeshInstance3D.new()
																			var beam := CylinderMesh.new()
																			beam.top_radius = 0.25
																			beam.bottom_radius = 1.55
																			beam.height = 12.0
																			beam.cap_top = false
																			beam.cap_bottom = false
																			_aura_beam.mesh = beam_aura_beam.position = Vector3(0.0, 6.2, 0.0)
																			var beam_mat := StandardMaterial3D.new()
																			beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
																			beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHAbeam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
																			beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
																			beam_mat.albedo_color = Color(1.0, 0.56, 0.20, 0.22)
																			_aura_beam.material_override = beam_mat
																			_aura_beam.visible = false
																			add_child(_aura_beam)
																			
																			_light = OmniLight3D.new()
																			_light.position = Vector3(0.0, 2.7, 0.0)
																			_light.light_color = Color(0.36, 0.60, 0.92)
																			_light.light_energy = 1.2
																			_light.omni_range = 10.5
																			add_child(_light)
																			
																			_embers = GPUParticles3D.new()
																			_embers.amount = 42
																			_embers.lifetime = 2.8
																			_embers.emitting = false
																			_embers.position = Vector3(0.0, 2.2, 0.0)
																			
																			var proc := ParticleProcessMaterial.new()
																			proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHEREproc.emission_sphere_radius = 0.9
																			proc.gravity = Vector3(0.0, 1.5, 0.0)
																			proc.initial_velocity_min = 0.35
																			proc.initial_velocity_max = 1.0
																			_embers.process_material = process_mode
																			var em_mesh := SphereMesh.new()
																			em_mesh.radius = 0.07
																			em_mesh.height = 0.14
																			var em_mat := StandardMaterial3D.new()
																			em_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
																			em_mat.albedo_color = Color(1.0, 0.62, 0.22)
																			em_mesh.material = em_mat_embers.draw_pass_1 = em_mesh
																			add_child(_embers)
																			
																			var area := Area3D.new()
																			area.position = Vector3(0.0, 1.6, 0.0)
																			add_child(area)
																			var col := CollisionShape3D.new()
																			var s := SphereShape3D.new()
																			s.radius = 3.8
																			col.shape = setup(area.add_child(col)
																			
																			area.body_entered.connect(_on_body_entered)
																			area.body_exited.connect(_on_body_exited)
																			
																			func _add_solid_part(pos: Vector3, size: Vector3, mat: Material) -> void:
																				var body := StaticBody3D.new()
																				body.position = posadd_child(body)
																				
																				var m := MeshInstance3D.new()
																				var bm := BoxMesh.new()
																				bm.size = sizem.mesh = bmm.material_override = matbody.add_child(m)
																				
																				var c := CollisionShape3D.new()
																				var bs := BoxShape3D.new()
																				bs.size = sizec.shape = bsbody.add_child(c)
																				
																				func _process(delta: float) -> void:
																					if _crystal == null:
																						return
																						var rot_speed: float = 2.0 if is_lit else 0.75
																						_crystal.rotate_y(rot_speed * delta)
																						var t: float = Time.get_ticks_msec() * 0.0025
																						_crystal.position.y = _base_crystal_y + sin(t + float(shrine_id)) * 0.20
																						
																						if is_lit:
																							_ring_a.rotate_y(1.8 * delta)
																							_ring_a.rotate_x(0.8 * delta)
																							_ring_b.rotate_y(-1.4 * delta)
																							_ring_b.rotate_z(0.9 * delta)
																							
																							func ignite(instant: bool = false) -> bool:
																								if is_lit:
																									return false
																									is_lit = true
																									_crystal_mat.set_shader_parameter("tint_color", Color(1.0, 0.62, 0.22))
																									_crystal_mat.set_shader_parameter("emission_color", Vector3(1.0, 0.48, 0.14))
																									_crystal_mat.set_shader_parameter("emission_energy", 4.2)
																									_light.light_color = Color(1.0, 0.56, 0.20)
																									_light.light_energy = 5.5
																									_light.omni_range = 22.0
																									_ring_a.visible = true
																									_ring_b.visible = true
																									_aura_beam.visible = true
																									_embers.emitting = true
																									return not instant
																									func _on_body_entered(body: Node3D) -> void:
																										if body is PlayerController:
																											player_entered.emit(self)
																											
																											func _on_body_exited(body: Node3D) -> void:
																												if body is PlayerController:
																													player_exited.emit(self)
																													
																													
																													class MistWisp extends Node3D:
																														signal touched_player(wisp: MistWisp)
																														
																														var _point_a: Vector2var _point_b: Vector2
																														var _progress: float = 0.0
																														var _dir: float = 1.0
																														var _speed: float = 0.20
																														var _stun_timer: float = 0.0
																														var _target_player: Node3D = null
																														
																														var _core: MeshInstance3Dvar _ring: MeshInstance3D
																														var _light: OmniLight3D
																														
																														func setup(a: Vector2, b: Vector2, phase: float = 0.0, player_ref: Node3D = null) -> void:
																															_point_a = a_point_b = b_progress = fmod(phase, 1.0)
																															_target_player = player_ref
																															_build_visuals()
																															_update_patrol_pos(0.0)
																															
																															func _build_visuals() -> void:
																																_core = MeshInstance3D.new()
																																var sm := SphereMesh.new()
																																sm.radius = 0.46
																																sm.height = 0.92
																																_core.mesh = sm
																																var mat := ShaderMaterial.new()
																																mat.shader = ToonShadermat.set_shader_parameter("use_vertex_color", false)
																																mat.set_shader_parameter("tint_color", Color(0.56, 0.34, 0.96))
																																mat.set_shader_parameter("emission_color", Vector3(0.54, 0.26, 0.98))
																																mat.set_shader_parameter("emission_energy", 3.2)
																																mat.set_shader_parameter("pulse_speed", 4.0)
																																mat.set_shader_parameter("pulse_amount", 0.4)
																																_core.material_override = matadd_child(_core)
																																
																																_ring = MeshInstance3D.new()
																																var tm := TorusMesh.new()
																																tm.inner_radius = 0.64
																																tm.outer_radius = 0.80
																																_ring.mesh = tm_ring.material_override = matadd_child(_ring)
																																
																																_light = OmniLight3D.new()
																																_light.light_color = Color(0.62, 0.36, 1.0)
																																_light.light_energy = 2.4
																																_light.omni_range = 8.0
																																add_child(_light)
																																
																																var area := Area3D.new()
																																add_child(area)
																																var col := CollisionShape3D.new()
																																var sc := SphereShape3D.new()
																																sc.radius = 1.05
																																col.shape = scarea.add_child(col)
																																area.body_entered.connect(_on_body_entered)
																																
																																func _process(delta: float) -> void:
																																	if _stun_timer > 0.0:
																																		_stun_timer -= deltavisible = int(Time.get_ticks_msec() / 120) % 2 == 0
																																		if _stun_timer <= 0.0:
																																			visible = true
																																			return
																																			
																																			if _target_player != null and is_instance_valid(_target_player):
																																				var dist: float = global_position.distance_to(_target_player.global_position)
																																				if dist <= 11.5:
																																					var chase_speed: float = 3.6
																																					if _target_player.mode == GameData.PlayerMode.LANTERN:
																																						chase_speed = 1.8
																																						var to_p: Vector2 = Vector2(
																																							_target_player.global_position.x - global_position.x,
																																							_target_player.global_position.z - global_position.z).normalized()
																																							var next_xz: Vector2 = Vector2(global_position.x, global_position.z) + to_p * chase_speed * get_process_delta_time()var ground_y: float = maxf(GameData.get_height(next_xz.x, next_xz.y), GameData.WATER_LEVEL)
																																							var bob: float = sin(Time.get_ticks_msec() * 0.004 + next_xz.x) * 0.30
																																							position = Vector3(next_xz.x, ground_y + 1.45 + bob, next_xz.y)
																																							_ring.rotate_y(3.5 * delta)
																																							_ring.rotate_x(1.8 * delta)
																																							return
																																							
																																							_progress += _dir * _speed * get_process_delta_time()if _progress >= 1.0:
																																								_progress = 1.0
																																								_dir = -1.0
																																								elif _progress <= 0.0:
																																									_progress = 0.0
																																									_dir = 1.0
																																									
																																									_update_patrol_pos(delta)
																																									
																																									func _update_patrol_pos(delta: float) -> void:
																																										var p2: Vector2 = _point_a.lerp(_point_b, _progress)
																																										var ground_y: float = maxf(GameData.get_height(p2.x, p2.y), GameData.WATER_LEVEL)
																																										var bob: float = sin(Time.get_ticks_msec() * 0.004 + p2.x) * 0.32
																																										position = Vector3(p2.x, ground_y + 1.45 + bob, p2.y)
																																										if _ring != null:
																																											_ring.rotate_y(2.4 * delta)
																																											_ring.rotate_x(1.3 * delta)
																																											
																																											func stun(duration: float = 6.0) -> void:
																																												_stun_timer = duration
																																												func _on_body_entered(body: Node3D) -> void:
																																													if _stun_timer > 0.0:
																																														return
																																														if body is PlayerController:
																																															touched_player.emit(self)
																																															
																																															
																																															class MemoryTablet extends Node3D:
																																																signal player_entered(tablet: MemoryTablet)
																																																signal player_exited(tablet: MemoryTablet)
																																																
																																																var tablet_id: int = 0
																																																var title: String = ""
																																																var body_text: String = ""
																																																var disc
