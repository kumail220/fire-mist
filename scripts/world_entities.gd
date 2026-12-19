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
					beam_mat.albedo_color 
