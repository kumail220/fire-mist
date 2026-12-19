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
										var p00 := Vector3(x0, Game
