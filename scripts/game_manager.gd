extends Node3D

class RadarMap extends Control:
	var player_pos: Vector3 = Vector3.ZERO
	var player_yaw: float = 0.0
	var shrines: Array = []
	var wisps: Array = []
	var sparks: Array = []
	var show_sparks: bool = false
	
	func _draw() -> void:
		var s: Vector2 = sizevar center: Vector2 = s * 0.5
		var half_world: float = GameData.WORLD_HALF_SIZE
		var scale_f: float = (s.x * 0.44) / half_world
		
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.06, 0.07, 0.12, 0.78), true)
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.92, 0.60, 0.30, 0.75), false, 2.0)
		
		if show_sparks:
			for sp in sparks:
				var area: Area3D = sp["area"]
				if not is_instance_valid(area):
					continue
					var pt := center + Vector2(area.position.x, area.position.z) * scale_f
					draw_circle(pt, 2.2, Color(1.0, 0.84, 0.35, 0.9))
					
					for w in wisps:
						if not is_instance_valid(w):
							continue
							var pt := center + Vector2(w.position.x, w.position.z) * scale_f
							draw_circle(pt, 3.0, Color(0.68, 0.42, 1.0, 0.9))
							
							for sh in shrines:
								var pt := center + Vector2(sh.position.x, sh.position.z) * scale_f
								var col := Color(1.0, 0.56, 0.18) if sh.is_lit else Color(0.38, 0.70, 1.0)
								draw_circle(pt, 4.2, col)
								
								var p_pt := center + Vector2(player_pos.x, player_pos.z) * scale_f
								var fwd := Vector2(-sin(player_yaw), -cos(player_yaw)) * 8.0
								draw_circle(p_pt, 4.0, Color.WHITE)
								draw_line(p_pt, p_pt + fwd, Color(1.0, 0.85, 0.45), 2.0)
								
								
								var _env: Environmentvar _sky_mat: ProceduralSkyMaterial
								var _sun: DirectionalLight3D
								var _audio: GameData.AudioSynth
								var _builder: WorldBuilder
								var _player: PlayerController
								
								var _sparks: Array = []
								var _collected_spark_ids: Array = []
								var _shrines: Array[WorldEntities.EmberShrine] = []
								var _tablets: Array[WorldEntities.MemoryTablet] = []
								var _wisps: Array[WorldEntities.MistWisp] = []
								
								var _nearby_shrine: WorldEntities.EmberShrine = null
								var _nearby_tablet: WorldEntities.MemoryTablet = null
								var _shrines_lit: int = 0
								var _tablets_read: int = 0
								var _play_seconds: float = 0.0
								var _high_graphics: bool = true
								var _is_paused: bool = false
								var _in_intro: bool = true
								var _target_fog_color: Color = Color(0.47, 0.46, 0.59)
								
								# HUD & Menu controls
								var _ui_layer: CanvasLayer
								var _hud_root: Controlvar _intro_panel: ColorRect
								var _pause_panel: ColorRect
								var _journal_text: RichTextLabel
								var _quality_btn: Buttonvar _intro_quality_btn: Button
								var _continue_btn: Button
								var _zone_label: Labelvar _stats_label: Label
								var _mode_label: Labelvar _timer_label: Label
								var _compass_label: Labelvar _prompt_label: Label
								var _banner_label: Labelvar _lore_panel: PanelContainer
								var _lore_title: Labelvar _lore_body: Label
								var _lore_timer: float = 0.0
								
								var _warmth_bar: ProgressBarvar _fuel_bar: ProgressBar
								var _stamina_bar: ProgressBarvar _radar: RadarMap
								
								
								func _ready() -> void:
									GameData.register_inputs()
									
									_audio = GameData.AudioSynth.new()
									add_child(_audio)
									
									_setup_atmosphere()
									
									_builder = WorldBuilder.new()
									add_child(_builder)
									var built: Dictionary = _builder.build_all(_on_spark_entered, _collected_spark_ids)
									_sparks = built["sparks"]
									
									_spawn_entities()
									
									_player = PlayerController.new()
									var spawn_y: float = GameData.get_height(0.0, 12.0) + 1.5
									_player.position = Vector3(0.0, spawn_y, 12.0)
									add_child(_player)
									
									_player.state_changed.connect(_on_player_state_changed)
									_player.zone_changed.connect(_on_zone_changed)
									_player.stats_updated.connect(_update_bars)
									_player.interact_requested.connect(_on_interact_requested)
									_player.pulse_requested.connect(_on_pulse_requested)
									_player.pause_requested.connect(_toggle_pause)
									_player.jumped.connect(func(is_dbl: bool) -> void: _audio.play("double_jump" if is_dbl else "jump"))
									_player.glide_started.connect(func() -> void: _audio.play("glide"))
									_player.dashed.connect(func() -> void: _audio.play("dash"))
									
									_build_ui()
									_refresh_hud_stats()
									_update_state_label(_player.mode, _player.is_first_person)
									
									
									func _process(delta: float) -> void:
										var t: float = Time.get_ticks_msec() * 0.003
										for s in _sparks:
											var area: Area3D = s["area"]
											if not is_instance_valid(area):
												continue
												var core: MeshInstance3D = s["core"]
												core.rotate_y(2.1 * delta)
												area.position.y = s["base_y"] + sin(t + s["phase"]) * 0.22
												
												_env.fog_light_color = _env.fog_light_color.lerp(_target_fog_color, 2.0 * delta)
												
												if _lore_timer > 0.0:
													_lore_timer -= deltaif _lore_timer <= 0.0:
														_lore_panel.visible = false
														
														if _in_intro:
															# Gentle scenic camera orbit behind title screen
															_player.rotate_y(0.08 * delta)
															return
															
															if not _is_paused:
																_play_seconds += get_process_delta_time()var mins: int = int(_play_seconds) / 60
																var secs: int = int(_play_seconds) % 60
																_timer_label.text = "Time: %02d:%02d" % [mins, secs]
																
																if _nearby_shrine != null and _nearby_shrine.is_lit:
																	_player.add_fuel(12.0 * delta)
																	
