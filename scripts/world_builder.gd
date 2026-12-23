class_name WorldBuilder
extends Node3D

const ToonShader = preload("res://shaders/anime_toon.gdshader")
const WindShader = preload("res://shaders/foliage_wind.gdshader")

var _toon_mats: Dictionary = {}
var _wind_mats: Dictionary = {}
var _spark_nodes: Array[Dictionary] = []


func build_all(spark_callback: Callable, collected_ids: Array = []) -> Dictionary:
	_spark_nodes.clear()
	_init_materials()
	_build_instanced_grass()
	_build_sakura_grove()
	_build_ember_formations()
	_build_particles()
	_spawn_sparks(spark_callback, collected_ids)
	return {
		"sparks": _spark_nodes,
	}


func _init_materials() -> void:
	_toon_mats["wood"] = _make_toon_mat(Color(0.28, 0.18, 0.14), 0.14)
	_toon_mats["obsidian"] = _make_toon_mat(Color(0.18, 0.14, 0.19), 0.44, Color(0.95, 0.36, 0.12), 0.42)
	_toon_mats["spark"] = _make_toon_mat(Color(1.0, 0.72, 0.26), 0.80, Color(1.0, 0.50, 0.14), 3.6)

	_wind_mats["sakura"] = _make_wind_mat(Color(0.95, 0.52, 0.66), Color(1.0, 0.82, 0.88), 1.5, 0.13)
	_wind_mats["meadow_leaf"] = _make_wind_mat(Color(0.22, 0.56, 0.38), Color(0.48, 0.80, 0.52), 1.8, 0.11)
	_wind_mats["grass_blade"] = _make_wind_mat(Color(0.22, 0.48, 0.33), Color(0.46, 0.74, 0.48), 2.1, 0.16)


func _make_toon_mat(
	tint: Color,
	rim_str: float = 0.3,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0
) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = ToonShader
	mat.set_shader_parameter("use_vertex_color", false)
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
		var grass_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU))
		var s: float = rng.randf_range(0.75, 1.45)
		grass_basis = grass_basis.scaled(Vector3(s, s, s))
		transforms.append(Transform3D(grass_basis, Vector3(wx, y + 0.25 * s, wz)))

	mm.instance_count = transforms.size()
	for idx in range(transforms.size()):
		mm.set_instance_transform(idx, transforms[idx])

	mm_inst.multimesh = mm
	mm_inst.material_override = _wind_mats["grass_blade"]
	add_child(mm_inst)


func _build_sakura_grove() -> void:
	var tree_positions: Array = [
		Vector2(-16.0, 20.0), Vector2(-24.0, 8.0), Vector2(-34.0, 14.0),
		Vector2(-28.0, -6.0), Vector2(-42.0, -14.0), Vector2(-22.0, -24.0),
		Vector2(-38.0, -30.0), Vector2(-48.0, -24.0), Vector2(-18.0, -36.0),
		Vector2(-48.0, -38.0), Vector2(-32.0, -40.0), Vector2(-44.0, 4.0),
		Vector2(14.0, 18.0), Vector2(6.0, 28.0), Vector2(-6.0, 32.0),
		Vector2(-40.0, 22.0), Vector2(-12.0, 14.0), Vector2(-18.0, 42.0),
		Vector2(-44.0, 40.0), Vector2(18.0, 32.0),
	]

	for i in range(tree_positions.size()):
		var pos2: Vector2 = tree_positions[i]
		var y: float = GameData.get_height(pos2.x, pos2.y)
		if y < GameData.WATER_LEVEL + 0.35:
			continue
		var is_sakura: bool = pos2.x < 0.0 and pos2.y < 26.0
		var scale_factor: float = 0.85 + fmod(float(i) * 0.37, 0.60)
		_spawn_tree(Vector3(pos2.x, y, pos2.y), scale_factor, is_sakura)


func _spawn_tree(base_pos: Vector3, s: float, is_sakura: bool) -> void:
	var tree := Node3D.new()
	tree.position = base_pos
	add_child(tree)

	var trunk_h: float = 3.6 * s
	var trunk_body := StaticBody3D.new()
	trunk_body.position = Vector3(0.0, trunk_h * 0.5, 0.0)
	tree.add_child(trunk_body)

	var trunk_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22 * s
	cyl.bottom_radius = 0.44 * s
	cyl.height = trunk_h
	trunk_mesh.mesh = cyl
	trunk_mesh.material_override = _toon_mats["wood"]
	trunk_body.add_child(trunk_mesh)

	var trunk_col := CollisionShape3D.new()
	var cyl_col := CylinderShape3D.new()
	cyl_col.radius = 0.36 * s
	cyl_col.height = trunk_h
	trunk_col.shape = cyl_col
	trunk_body.add_child(trunk_col)

	var leaf_mat: ShaderMaterial = _wind_mats["sakura"] if is_sakura else _wind_mats["meadow_leaf"]
	var canopy_offsets: Array = [
		Vector3(0.0, trunk_h + 0.75 * s, 0.0),
		Vector3(-0.95 * s, trunk_h + 0.20 * s, 0.55 * s),
		Vector3(0.95 * s, trunk_h + 0.35 * s, -0.45 * s),
		Vector3(0.15 * s, trunk_h + 0.15 * s, 0.90 * s),
	]
	var canopy_radii: Array = [1.9 * s, 1.4 * s, 1.3 * s, 1.2 * s]

	for i in range(canopy_offsets.size()):
		var crown := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = canopy_radii[i]
		sm.height = canopy_radii[i] * 1.42
		sm.radial_segments = 14
		sm.rings = 8
		crown.mesh = sm
		crown.position = canopy_offsets[i]
		crown.material_override = leaf_mat
		tree.add_child(crown)


func _build_ember_formations() -> void:
	var spires: Array = [
		Vector2(30.0, -4.0), Vector2(36.0, 14.0), Vector2(52.0, -4.0),
		Vector2(48.0, 22.0), Vector2(38.0, -16.0), Vector2(56.0, 8.0),
	]
	for i in range(spires.size()):
		var p2: Vector2 = spires[i]
		var y: float = GameData.get_height(p2.x, p2.y)
		var h: float = 4.6 + float(i % 3) * 1.8
		var spire := _spawn_solid_box(Vector3(p2.x, y + h * 0.45, p2.y), Vector3(1.7, h, 1.7), _toon_mats["obsidian"])
		spire.rotation = Vector3(0.08, float(i) * 0.5, -0.06)


func _spawn_solid_box(
	pos: Vector3,
	size: Vector3,
	mat: Material,
	parent: Node3D = self
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)

	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	m.mesh = bm
	m.material_override = mat
	body.add_child(m)

	var c := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	c.shape = bs
	body.add_child(c)
	return body


func _build_particles() -> void:
	var fireflies := GPUParticles3D.new()
	fireflies.name = "ValleyFireflies"
	fireflies.amount = 180
	fireflies.lifetime = 6.5
	fireflies.position = Vector3(0.0, 5.5, 0.0)

	var ff_proc := ParticleProcessMaterial.new()
	ff_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ff_proc.emission_box_extents = Vector3(68.0, 4.5, 68.0)
	ff_proc.gravity = Vector3(0.0, 0.14, 0.0)
	ff_proc.initial_velocity_min = 0.2
	ff_proc.initial_velocity_max = 0.75
	ff_proc.scale_min = 0.7
	ff_proc.scale_max = 1.4
	fireflies.process_material = ff_proc

	var ff_mesh := SphereMesh.new()
	ff_mesh.radius = 0.06
	ff_mesh.height = 0.12
	var ff_mat := StandardMaterial3D.new()
	ff_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ff_mat.albedo_color = Color(1.0, 0.85, 0.42)
	ff_mesh.material = ff_mat
	fireflies.draw_pass_1 = ff_mesh
	add_child(fireflies)

	var petals := GPUParticles3D.new()
	petals.name = "SakuraPetals"
	petals.amount = 140
	petals.lifetime = 7.2
	petals.position = Vector3(-34.0, 9.5, -18.0)

	var p_proc := ParticleProcessMaterial.new()
	p_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p_proc.emission_box_extents = Vector3(24.0, 2.2, 24.0)
	p_proc.gravity = Vector3(0.45, -0.75, 0.25)
	p_proc.initial_velocity_min = 0.5
	p_proc.initial_velocity_max = 1.2
	petals.process_material = p_proc

	var p_mesh := BoxMesh.new()
	p_mesh.size = Vector3(0.14, 0.03, 0.10)
	var p_mat := StandardMaterial3D.new()
	p_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p_mat.albedo_color = Color(1.0, 0.68, 0.78)
	p_mesh.material = p_mat
	petals.draw_pass_1 = p_mesh
	add_child(petals)

	var embers := GPUParticles3D.new()
	embers.name = "RidgeEmbers"
	embers.amount = 100
	embers.lifetime = 5.0
	embers.position = Vector3(44.0, 6.0, 4.0)

	var e_proc := ParticleProcessMaterial.new()
	e_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	e_proc.emission_box_extents = Vector3(20.0, 2.5, 28.0)
	e_proc.gravity = Vector3(0.15, 0.85, 0.0)
	e_proc.initial_velocity_min = 0.3
	e_proc.initial_velocity_max = 0.9
	embers.process_material = e_proc

	var e_mesh := SphereMesh.new()
	e_mesh.radius = 0.05
	e_mesh.height = 0.10
	var e_mat := StandardMaterial3D.new()
	e_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	e_mat.albedo_color = Color(1.0, 0.45, 0.14)
	e_mesh.material = e_mat
	embers.draw_pass_1 = e_mesh
	add_child(embers)


func _spawn_sparks(spark_callback: Callable, collected_ids: Array) -> void:
	for i in range(GameData.SPARK_SPOTS.size()):
		if i in collected_ids:
			continue
		var p2: Vector2 = GameData.SPARK_SPOTS[i]
		var y: float = maxf(GameData.get_height(p2.x, p2.y), GameData.WATER_LEVEL) + 1.38
		if i == 22:
			y = 11.8

		var area := Area3D.new()
		area.position = Vector3(p2.x, y, p2.y)
		add_child(area)

		var col := CollisionShape3D.new()
		var s := SphereShape3D.new()
		s.radius = 0.95
		col.shape = s
		area.add_child(col)

		var core := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.46, 0.46, 0.46)
		core.mesh = bm
		core.rotation_degrees = Vector3(45.0, 45.0, 0.0)
		core.material_override = _toon_mats["spark"]
		area.add_child(core)

		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.60, 0.22)
		light.light_energy = 1.4
		light.omni_range = 6.0
		area.add_child(light)

		area.body_entered.connect(spark_callback.bind(area, i))
		_spark_nodes.append({"area": area, "core": core, "base_y": y, "phase": float(i) * 0.6, "id": i})
