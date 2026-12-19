class_name WorldBuilder
extends Node3D
const ToonShader = preload("res://shaders/anime_toon.gdshader")
const WaterShader = preload("res://shaders/mist_water.gdshader")
const WindShader = preload("res://shaders/foliage_wind.gdshader")

var _toon_mats: Dictionary = {}
var _wind_mats: Dictionary = {}
var _spark_nodes: Array[Dictionary] = []


func build_all(spark_callback: Callable, collected_ids: Array = []) -> Dictionary:
	_spark_nodes.clear()
	_init_materials()
	_build_terrain_mesh()
	_build_mist_lake()
	_build_instanced_grass()
	_build_torii_gates()
	_build_stepping_stones()
	_build_sakura_grove()
	_build_stone_ruins()
	_build_ember_formations()
	_build_sky_platforms()
	_build_lantern_posts()
	_build_particles()
	_spawn_sparks(spark_callback, collected_ids)
	return {
		"sparks": _spark_nodes,build_all(}
		
		
		func _init_materials() -> void:
			var terrain_mat := ShaderMaterial.new()
			terrain_mat.shader = ToonShaderterrain_mat.set_shader_parameter("use_vertex_color", true)
			terrain_mat.set_shader_parameter("detail_scale", 0.38)
			terrain_mat.set_shader_parameter("detail_strength", 0.11)
			terrain_mat.set_shader_parameter("rim_strength", 0.24)
			_toon_mats["terrain"] = terrain_mat
			
			_toon_mats["wood"] = _make_toon_mat(Color(0.28, 0.18, 0.14), 0.14)
			_toon_mats["crimson_wood"] = _make_toon_mat(Color(0.76, 0.18, 0.16), 0.35)
			_toon_mats["stone"] = _make_toon_mat(Color(0.42, 0.44, 0.51), 0.28)
			_toon_mats["obsidian"] = _make_toon_mat(Color(0.18, 0.14, 0.19), 0.44, Color(0.95, 0.36, 0.12), 0.42)
			_toon_mats["lantern_glow"] = _make_toon_mat(Color(1.0, 0.82, 0.45), 0.60, Color(1.0, 0.58, 0.20), 2.5)
			_toon_mats["spark"] = _make_toon_mat(Color(1.0, 0.72, 0.26), 0.80, Color(1.0, 0.50, 0.14), 3.6)
			
			_wind_mats["sakura"] = _make_wind_mat(Color(0.95, 0.52, 0.66), Color(1.0, 0.82, 0.88), 1.5, 0.13)
			_wind_mats["meadow_leaf"] = _make_wind_mat(Color(0.22, 0.56, 0.38), Color(0.48, 0.80, 0.52), 1.8, 0.11)
			_wind_mats["grass_blade"] = _make_wind_mat(Color(0.22, 0.48, 0.33), Color(0.46, 0.74, 0.48), 2.1, 0.16)
			
			
			func _make_toon_mat(
				tint: Color,build_all(rim_str: float = 0.3,
				emission: Color = Color.BLACK,
				emission_energy: float = 0.0
				) -> ShaderMaterial:
					var mat := ShaderMaterial.new()
					mat.shader = ToonShadermat.set_shader_parameter("use_vertex_color", false)
					mat.set_shader_parameter("tint_color", tint)
					mat.set_shader_parameter("rim_strength", rim_str)
					mat.set_shader_parameter("detail_strength", 0.06)
					mat.set_shader_parameter("emission_color", Vector3(emission.r, emission.g, emission.b))
					mat.set_shader_parameter("emission_energy", emission_energy)
					return mat
					
					func _make_wind_mat(leaf: Color, tip: Color, speed: float, strength: float) -> ShaderMaterial:
						var mat := ShaderMaterial.new()
						mat.shader = WindShader
						mat.set_shader_parameter("leaf_color", leaf)
						mat.set_shader_parameter("tip_color", tip)
						mat.set_shader_parameter("wind_speed", speed)
						mat.set_shader_parameter("wind_strength", strength)
						return mat
						
						func _build_terrain_mesh() -> void:
							var res: int = GameData.TERRAIN_RES
							var half: float = GameData.WORLD_HALF_SIZE
							var step: float = (half * 2.0) / float(res)
							
							var st := SurfaceTool.new()
							st.begin(Mesh.PRIMITIVE_TRIANGLES)
							
							for ix in range(res):
								for iz in range(res):
									var x0: float = -half + float(ix) * stepvar z0: float = -half + float(iz) * step
									var x1: float = x0 + step_decimals(var z1: float = z0 + step_decimals(
										var p00 := Vector3(x0, GameData.get_height(x0, z0), z0)
										var p10 := Vector3(x1, GameData.get_height(x1, z0), z0)
										var p01 := Vector3(x0, GameData.get_height(x0, z1), z1)
										var p11 := Vector3(x1, GameData.get_height(x1, z1), z1)
										
										var n00: Vector3 = GameData.get_surface_normal(p00.x, p00.z)
										var n10: Vector3 = GameData.get_surface_normal(p10.x, p10.z)
										var n01: Vector3 = GameData.get_surface_normal(p01.x, p01.z)
										var n11: Vector3 = GameData.get_surface_normal(p11.x, p11.z)
										
										var c00: Color = GameData.get_biome_color(p00.x, p00.z, p00.y, n00.y)
										var c10: Color = GameData.get_biome_color(p10.x, p10.z, p10.y, n10.y)
										var c01: Color = GameData.get_biome_color(p01.x, p01.z, p01.y, n01.y)
										var c11: Color = GameData.get_biome_color(p11.x, p11.z, p11.y, n11.y)
										
										_push_vert(st, p00, n00, c00)
										_push_vert(st, p11, n11, c11)
										_push_vert(st, p10, n10, c10)
										
										_push_vert(st, p00, n00, c00)
										_push_vert(st, p01, n01, c01)
										_push_vert(st, p11, n11, c11)
										
										var mesh := st.commit()
										var terrain_inst := MeshInstance3D.new()
										terrain_inst.name = "ValleyTerrain"
										terrain_inst.mesh = meshterrain_inst.material_override = _toon_mats["terrain"]
										add_child(terrain_inst)
										terrain_inst.create_trimesh_collision()
										
										
										func _push_vert(st: SurfaceTool, pos: Vector3, norm: Vector3, col: Color) -> void:
											st.set_normal(norm)
											st.set_color(col)
											st.add_vertex(pos)
											
											
											func _build_mist_lake() -> void:
												var water_inst := MeshInstance3D.new()
												water_inst.name = "MistLake"
												var plane := PlaneMesh.new()
												plane.size = Vector2(160.0, 160.0)
												plane.subdivide_width = 72
												plane.subdivide_depth = 72
												water_inst.mesh = planewater_inst.position = Vector3(0.0, GameData.WATER_LEVEL, 0.0)
												
												var water_mat := ShaderMaterial.new()
												water_mat.shader = WaterShader
												water_inst.material_override = water_mat
												add_child(water_inst)
												
												
												func _build_instanced_grass() -> void:
													var mm_inst := MultiMeshInstance3D.new()
													mm_inst.name = "MeadowGrass"
													var mm := MultiMesh.new()
													mm.transform_format = MultiMesh.TRANSFORM_3D
													
													var blade := BoxMesh.new()
													blade.size = Vector3(0.14, 0.65, 0.06)
													mm.mesh = blade
													var transforms: Array[Transform3D] = []
													var rng := RandomNumberGenerator.new()
													rng.seed = 42026
													
													for _i in range(1100):
														var wx: float = rng.randf_range(-56.0, 22.0)
														var wz: float = rng.randf_range(-50.0, 52.0)
														var y: float = GameData.get_height(wx, wz)
														if y < GameData.WATER_LEVEL + 0.45:
															continue
															var normal: Vector3 = GameData.get_surface_normal(wx, wz)
															if normal.y < 0.85:
																continue
																var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU))
																var s: float = rng.randf_range(0.75, 1.45)
																basis = basis.scaled(Vector3(s, s, s))
																transforms.append(Transform3D(basis, Vector3(wx, y + 0.25 * s, wz)))
																
																mm.instance_count = transforms.size()
																for idx in range(transforms.size()):
																	mm.set_stance_transform(idx, transforms[idx])
																	
																	mm_inst.multimesh = mmmm_inst.material_override = _wind_mats["grass_blade"]
																	add_child(mm_inst)
																	
																	
																	func _build_torii_gates() -> void:
																		var gates: Array = [
																			{"pos": Vector2(-13.0, -4.0), "rot": 0.45},build_all({"pos": Vector2(-6.0, -17.0), "rot": 0.05},
																			{"pos": Vector2(21.0, 2.0), "rot": 1.55},
																			{"pos": Vector2(-15.0, 23.0), "rot": -0.60},
																			]
																			for g in gates:
																				var p2: Vector2 = g["pos"]
																				var y: float = GameData.get_height(p2.x, p2.y)
																				if y < GameData.WATER_LEVEL + 0.2:
																					continue
																					_spawn_torii_gate(Vector3(p2.x, y, p2.y), g["rot"])
																					
																					
																					func _spawn_torii_gate(pos: Vector3, rot_y: float) -> void:
																						var gate := Node3D.new()
																						gate.position = positiongate.rotation.y = rot_yadd_child(gate)
																						
																						_spawn_solod
