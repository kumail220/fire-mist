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
																_timer_label.text = "Time: %02d:%02d" % [mins, secs]:
																if _nearby_shrine != null and _nearby_shrine.is_lit:
																	_player.add_fuel(12.0 * delta)
																	
																	var sense_text: String = ""
																	if _player.mode ==GameData.PlayerMode.SPIRIT_SENSE:
																		sense_text = _nearest_unlit_shrine_hint()
																		_update_compass(_player.rotation.y, sense_text)
																		
																		_radar.player_pos = _player.global_position
																		_radar.player_yaw = _player.rotation.y
																		_radar.show_sparks = (_player.mode == GameData.PlayerMode.SPIRIT_SENSE)
																		_radar.queue_redraw()
																		
																
func _setup_atmosphere() -> void:
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-36.0, 38.0, 0.0)
	_sun.light_color = Color(1.0, 0.80, 0.64)
	_sun.light_energy = 1.25
	_sun.shadow_enabled = true
	add_child(_sun)
																			
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky_mat = ProceduralSkyMaterial.new()
	_sky_mat.sky_top_color = Color(0.11, 0.14, 0.30)
	_sky_mat.sky_horizon_color = Color(0.84, 0.44, 0.36)
	_sky_mat.ground_horizon_color = Color(0.40, 0.26, 0.34)
	_sky_mat.ground_bottom_color = Color(0.10, 0.09, 0.16)
	sky.sky_material = _sky_mat
	_env.sky = Sky
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.ambient_light_energy = 0.68
	_env.glow_enabled = true
	_env.glow_intensity = 0.85
	_env.glow_bloom = 0.25
	_env.fog_enabled = true
	_env.fog_light_color = _target_fog_color
	_env.fog_density = GameData.BASE_FOG_DENSITY
																			
	_apply_graphics_quality()
																			
	var world_env := WorldEnvironment.new()
	world_env.environment = _env
	add_child(world_env)
																			
																			
	func _apply_graphics_quality() -> void:
		_env.ssao_enabled = _high_graphics
		_env.ssil_enabled = _high_graphics
		_env.volumetric_fog_enabled = _high_graphics
		_env.volumetric_fog_density = 0.013 if _high_graphics else 0.0
		_env.volumetric_fog_albedo = Color(0.75, 0.68, 0.82)
		_sun.shadow_enabled = _high_graphics
																				
		var q_text: String = "Graphics: High (Volumetric + SSAO)" if _high_graphics else "Graphics: Performance"
		if _quality_btn != null:
			_quality_btn.text = q_text
			if _intro_quality_btn != null:
				_intro_quality_btn.text = q_text
																						
																						
				func _spawn_entities() -> void:
					for data in GameData.SHRINES:
						var shrine := WorldEntities.EmberShrine.new()
						add_child(shrine)
						shrine.setup(data)
						shrine.player_entered.connect(_on_shrine_entered)
						shrine.player_exitedconnect(_on_shrine_exited)
						_shrines.append(shrine)
																								
						for data in GameData.TABLETS:
							var tablet := WorldEntities.MemoryTablet.new()
							add_child(tablet)
							tablet.setup(data)
							tablet.player_entered.connect(_on_tablet_entered)
							tablet.player_exited.connect(_on_tablet_exited)
							_tablets.append(tablet)
																											
							for i in range(GameData.WISP_ROUTES.size()):
								var route: Array = GameData.WISP_ROUTES[i]
								var wisp := WorldEntities.MistWisp.new()
								add_child(wisp)
								wisp.setup(route[0], route[1], float(i) * 0.21)
								wisp.touched_player.connect(_on_wisp_touched)
								_wisps.append(wisp)
																												
																												
								func _build_ui() -> void:
									_ui_layer = CanvasLayer.new()
									add_child(_ui_layer)
																													
									_hud_root = Control.new()
									_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
									_hud_root.mouse_filter = Control.M
						SE_FILTER_IGNORE
						_hud_root.visible = false
						_ui_layer.add_child(_hud_root)
																								
																								# Status card
						var panel := PanelContainer.new()
						panel.position = Vector2(18, 18)
						panel.custom_minimum_size = Vector2(340, 0)
						panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
						panel.add_theme_stylebox_override("panel", _card_style(Color(0.95, 0.58, 0.28, 0.85)))
						_hud_root.add_child(panel)
																								
						var box := VBoxContainer.new()
						box.add_theme_constant_override("separation", 4)
						panel.add_child(box)
																								
						_zone_label = Label.new()
						_zone_label.text = "FIRE & MIST  |  Misty Meadow"
						_zone_label.add_theme_font_size_override("font_size", 17)
						_zone_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.68))
						box.add_child(_zone_label)_stats_label = Label.new()
						_stats_label.add_theme_font_size_override("font_size", 13)
						box.add_child(_stats_label)
																								
						_mode_label = Label.new()
						_mode_label.add_theme_font_size_override("font_size", 13)
						_mode_label.add_theme_color_override("font_color", Color(0.75, 0.87, 1.0))
						box.add_child(_mode_label)
																								
						_timer_label = Label.new()
						_timer_label.text = "Time: 00:00"
						_timer_label.add_theme_font_size_override("font_size", 12)
						_timer_label.add_theme_color_override("font_color", Color(0.78, 0.80, 0.88))
						box.add_child(_timer_label)
																								
						_warmth_bar = _add_bar(box, "Warmth", Color(0.95, 0.34, 0.28))
						_fuel_bar = _add_bar(box, "Lantern", Color(1.0, 0.68, 0.22))
						_stamina_bar = _add_bar(box, "Stamina", Color(0.35, 0.82, 0.64))
																								
																								# Compass
						_compass_label = Label.new()
						_compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						_compass_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
						_compass_label.offset_left = -260
						_compass_label.offset_right = 260
						_compass_label.offset_top = 18
						_compass_label.offset_bottom = 44
						_compass_label.add_theme_font_size_override("font_size", 15)
						_compass_label.add_theme_color_override("font_color", Color(0.90, 0.93, 1.0, 0.92))
						_hud_root.add_child(_compass_label)
																								
																								# Radar minimap
						_radar = RadarMap.new()
						_radar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
						_radar.offset_left = -168
						_radar.offset_top = 18
						_radar.offset_right = -18
						_radar.offset_bottom = 168
						_radar.shrines = _shrines
						_radar.wisps = _wisps
						_radar.sparks = _sparks
						_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
						_hud_root.add_child(_radar)
																								
																								# Crosshair
						var crosshair := ColorRect.new()
						crosshair.size = Vector2(4, 4)
						crosshair.color = Color(1.0, 1.0, 1.0, 0.78)
						crosshair.set_anchors_preset(Control.PRESET_CENTER)
						crosshair.offset_left = -2
						crosshair.offset_top = -2
						crosshair.offset_right = 2
						crosshair.offset_bottom = 2
						crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
						_hud_root.add_child(crosshair)
																								
																								# Prompt & Lore popup
						_prompt_label = Label.new()
						_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						_prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
						_prompt_label.offset_left = -280
						_prompt_label.offset_right = 280
						_prompt_label.offset_top = -105
						_prompt_label.offset_bottom = -75
						_prompt_label.add_theme_font_size_override("font_size", 17)
						_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.56))
						_hud_root.add_child(_prompt_label)
																								
						_lore_panel = PanelContainer.new()
						_lore_panel.visible = false
						_lore_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
						_lore_panel.offset_left = -290
						_lore_panel.offset_right = 290
						_lore_panel.offset_top = -218
						_lore_panel.offset_bottom = -120
						_lore_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
						_lore_panel.add_theme_stylebox_override("panel", _card_style(Color(1.0, 0.74, 0.36, 0.9)))
						_hud_root.add_child(_lore_panel)
																								
						var lore_box := VBoxContainer.new()
						lore_box.add_theme_constant_override("separation", 4)
						_lore_panel.add_child(lore_box)
																								
						_lore_title = Label.new()
						_lore_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						_lore_title.add_theme_font_size_override("font_size", 16)
						_lore_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
						lore_box.add_child(_lore_title)
																								
						_lore_body = Label.new()
						_lore_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						_lore_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
						_lore_body.add_theme_font_size_override("font_size", 13)
						lore_box.add_child(_lore_body)
																								
						_banner_label = Label.new()
						_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						_banner_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
						_banner_label.offset_left = -300
						_banner_label.offset_right = 300
						_banner_label.offset_top = 60
						_banner_label.offset_bottom = 96
						_banner_label.add_theme_font_size_override("font_size", 22)
						_banner_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
						_hud_root.add_child(_banner_label)
																								
						var controls := Label.new()
						controls.text = "WASD: Move | Shift: Sprint | Space x2/Hold: Double Jump & Glide | F: Dash | V: 1st/3rd | Q/1-3: Mode | E: Interact | R: Pulse | Tab: Journal"
						controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
						controls.offset_left = 18
						controls.offset_top = -28
						controls.offset_right = 1240
						controls.offset_bottom = -8
						controls.add_theme_font_size_override("font_size", 12)
						controls.add_theme_color_override("font_color", Color(0.86, 0.88, 0.94, 0.78))
						_hud_root.add_child(controls)
																								
						_build_intro_screen()
						_build_pause_menu()
																								
																								
						func _build_intro_screen() -> void:
							_intro_panel = ColorRect.new()
							_intro_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
							_intro_panel.color = Color(0.04, 0.05, 0.10, 0.68)
							_ui_layer.add_child(_intro_panel)
																									
							var center := CenterContainer.new()
							center.set_anchors_preset(Control.PRESET_FULL_RECT)
							_inte
						ro_panel.add_child(center)
																								
						var card := PanelContainer.new()
						card.custom_minimum_size = Vector2(620, 0)
						card.add_theme_stylebox_override("panel", _card_style(Color(1.0, 0.62, 0.26, 0.92)))
						center.add_child(card)
																								
						var box := VBoxContainer.new()
						box.add_theme_constant_override("separation", 12)
						card.add_child(box)
																								
						var title := Label.new()
						title.text = GameData.GAME_INTRO_TOTe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						title.add_theme_font_size_override("font_size", 36)
						title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.48))
						box.add_child(title)
																								
						var sub := Label.new()
						sub.text = GameData.GAME_INTRO_SUBTITLE
						sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						sub.add_theme_font_size_override("font_size", 16)
						sub.add_theme_color_override("font_color", Color(0.78, 0.86, 1.0))
						box.add_child(sub)
																								
						var body := Label.new()
						body.text = GameData.GAME_INTRO_BODY
						body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
						body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						body.add_theme_font_size_override("font_size", 14)
						box.add_child(body)
																								
						var btn_row := HBoxContainer.new()
						btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
						btn_row.add_theme_constant_override("separation", 14)
						box.add_child(btn_row)
																								
						var start_btn := Button.new()
						start_btn.text = "New Journey"
						start_btn.custom_minimum_size = Vector2(160, 40)
						start_btn.pressed.connect(_start_new_game)
						btn_row.add_child(start_btn)
																								
						_continue_btn = Button.new()
						_continue_btn.text = "Continue Saved"
						_continue_btn.custom_minimum_size = Vector2(160, 40)
						_continue_btn.disabled = not GameData.SaveManager.has_save()
						_continue_btn.pressed.connect(_continue_saved_game)
						btn_row.add_child(_continue_btn)
																								
						_intro_quality_btn = Button.new()
						_intro_quality_btn.text = "Graphics: High (Volumetric + SSAO)"
						_intro_quality_btn.custom_minimum_size = Vector2(240, 36)
						_intro_quality_btn.pressed.connect(_toggle_graphics_quality)
						box.add_child(_intro_quality_btn)
																								
																								
						func _build_pause_menu() -> void:
							_pause_panel = ColorRect.new()
							_pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
							_pause_panel.color = Color(0.04, 0.05, 0.10, 0.78)
							_pause_panel.visible = false
							_ui_layer.add_child(_pause_panel)
																									
							var center := CenterContainer.new()
							center.set_anchors_preset(Control.PRESET_FULL_RECT)
							_pause_panel.add_child(center)
																									
							var card := PanelContainer.new()
							card.custom_minimum_size = Vector2(640, 460)
							card.add_theme_stylebox_override("panel", _card_style(Color(0.55, 0.78, 1.0, 0.88)))
							center.add_child(card)
																									
							var box := VBoxContainer.new()
							box.add_theme_constant_override("separation", 10)
							card.add_child(box)
																									
							var header := Label.new()
							header.text = "PAUSED  |  VALLEY JOURNAL"
							header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
							header.add_theme_font_size_override("font_size", 22)
							header.add_theme_color_override("font_color", Color(1.0, 0.86, 0.56))
							box.add_child(header)
																									
							var scroll := ScrollContainer.new()
							scroll.custom_minimum_size = Vector2(600, 310)
							box.add_child(scroll)
																									
							_journal_text = RichTextLabel.new()
							_journal_text.bbcode_enabled = true
							_journal_text.fit_content = true
							_journal_text.custom_minimum_size = Vector2(580, 300)
							scroll.add_child(_journal_text)
																									
							var row := HBoxContainer.new()
							row.alignment = BoxContainer.ALIGNMENT_CENTER
							row.add_theme_constant_override("separation", 10)
							box.add_child(row)
																									
							var resume_btn := Button.new()
							resume_btn.text = "Resume [Tab]"
							resume_btn.custom_minimum_size = Vector2(125, 36)
							resume_btn.pressed.connect(_toggle_pause)
							row.add_child(resume_btn)
																									
							var save_btn := Button.new()
							save_btn.text = "Save Game"
							save_btn.custom_minimum_size = Vector2(115, 36)
							save_btn.pressed.connect(_save_current_game)
							row.add_child(save_btn)
																									
							_quality_btn = Button.new()
							_quality_btn.text = "Graphics: High (Volumetric + SSAO)"
							_intro_quality_btn.custom_minimum_size = Vector2(240, 36)
							_intro_quality_btn.pressed.connect(_toggle_graphics_quality)
							box.add_child(_intro_quality_btn)
																									
																									
							func _build_pause_menu() -> void:
								_pause_panel = ColorRect.new()
								_pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
								_pause_panel.color = Color(0.04, 0.05, 0.10, 0.78)
								_pause_panel.visible = false
								_ui_layer.add_child(_pause_panel)
																										
								var center := CenterContainer.new()
								center.set_anchors_preset(Control.PRESET_FULL_RECT)
								_pause_panel.add_child(center)
																										
								var card := PanelContainer.new()
								card.custom_minimum_size = Vector2(640, 460)
								card.add_theme_stylebox_override("panel", _card_style(Color(0.55, 0.78, 1.0, 0.88)))
								center.add_child(card)
																										
								var box := VBoxContainer.new()
								box.add_theme_constant_override("separation", 10)
								card.add_child(box)
																										
								var header := Label.new()
								header.text = "PAUSED  |  VALLEY JOURNAL"
								header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
								header.add_theme_font_size_override("font_size", 22)
								header.add_theme_color_override("font_color", Color(1.0, 0.86, 0.56))
								box.add_child(header)
																										
								var scroll := ScrollContainer.new()
								scroll.custom_minimum_size = Vector2(600, 310)
								box.add_child(scroll)
																										
								_journal_text = RichTextLabel.new()
								_journal_text.bbcode_enabled = true
								_journal_text.fit_content = true
								_journal_text.custom_minimum_size = Vector2(580, 300)
								scroll.add_child(_journal_text)
																										
								var row := HBoxContainer.new()
								row.alignment = BoxContainer.ALIGNMENT_CENTER
								row.add_theme_constant_override("separation", 10)
								box.add_child(row)
																										
								var resume_btn := Button.new()
								resume_btn.text = "Resume [Tab]"
								resume_btn.custom_minimum_size = Vector2(125, 36)
								resume_btn.pressed.connect(_toggle_pause)
								row.add_child(resume_btn)
																										
								var save_btn := Button.new()
								save_btn.text = "Save Game"
								save_btn.custom_minimum_size = Vector2(115, 36)
								save_btn.pressed.connect(_save_current_game)
								row.add_child(save_btn)
																										
								_quality_btn = Button.new()
								_quality_btn.text = "Graphics: High (Volumetric + SSAO)"
								_quality_btn.custom_minimum_size = Vector2(220, 36)
								_quality_btn.pressed.connect(_toggle_graphics_quality)
								row.add_child(_quality_btn)
																										
								var reset_btn := Button.new()
								reset_btn.text = "New Journey"
								reset_btn.custom_minimum_size = Vector2(115, 36)
								reset_btn.pressed.connect(_restart_world)
								row.add_child(reset_btn)
																										
																										
								func _card_style(border: Color) -> StyleBoxFlat:
									var style := StyleBoxFlat.new()
									style.bg_color = Color(0.07, 0.08, 0.13, 0.80)
									style.border_color = border
									style.set_border_width_all(2)
									style.set_corner_radius_all(8)
									style.set_content_margin_all(12)
									return style
																											
																											
									func _add_bar(parent: VBoxContainer, label_text: String, fill_color: Color) -> ProgressBar:
										var row := HBoxContainer.new()
										row.add_theme_constant_override("separation", 8)
										parent.add_child(row)
																												
										var lbl := Label.new()
										lbl.text = label_text
										lbl.custom_minimum_size = Vector2(58, 0)
										lbl.add_theme_font_size_override("font_size", 12)
										row.add_child(lbl)
																												
										var bar := ProgressBar.new()
										bar.custom_minimum_size = Vector2(240, 12)
										bar.show_percentage = false
										bar.max_value = 100.0
										bar.value = 100.0
																												
										var bg := StyleBoxFlat.new()
										bg.bg_color = Color(0.14, 0.15, 0.22, 0.9)
										bg.set_corner_radius_all(4)
										bar.add_theme_stylebox_override("background", bg)
																												
										var fg := StyleBoxFlat.new()
										fg.bg_color = fill_color
										fg.set_corner_radius_all(4)
										bar.add_theme_stylebox_override("fill", fg)
																												
										row.add_child(bar)
										return bar
																												
																												
										func _start_new_game() -> void:
											GameData.SaveManager.clear_save()
											_in_intro = false
											_intro_panel.visible = false
											_hud_root.visible = true
											_player.rotation.y = 0.0
											_player.set_controls_locked(false)
											_attach_wisp_targets()
											_audio.play("mode")
																													
																													
											func _continue_saved_game() -> void:
												var data: Dictionary = GameData.SaveManager.load_game()
												if data.is_empty():
													_start_new_game()
													return
													
													_collected_spark_ids = data.get("sparks", [])
													for s in _sparks:
														if s["id"] in _collected_spark_ids and is_instance_valid(s["area"]):
															s["area"].queue_free()
															
															var lit_ids: Array = data.get("shrines", [])
															_shrines_lit = 0
															for sh in _shrines:
																if sh.shrine_id in lit_ids:
																	sh.ignite(true)
																	_shrines_lit += 1
																	
																	var tab_ids: Array = data.get("tablets", [])
																	_tablets_read = 0
																	for tb in _tablets:
																		if tb.tablet_id in tab_ids:
																			tb.mark_discovered()
																			_tablets_read += 1
																			
																			var pos_arr: Array = data.get("player_pos", [0.0, 5.0, 12.0])
																			if pos_arr.size() == 3:
																				_player.global_position = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
																				
																				_player.warmth = float(data.get("warmth", 100.0))
																				_player.fuel = float(data.get("fuel", 100.0))
																				_play_seconds = float(data.get("play_seconds", 0.0))
																				_high_graphics = bool(data.get("high_graphics", true))
																				_apply_graphics_quality()
																				_advance_dawn_lighting()
																				_refresh_hud_stats()
																				
																				_in_intro = false
																				_intro_panel.visible = false
																				_hud_root.visible = true
																				_player.set_controls_locked(false)
																				_attach_wisp_targets()
																				
																				
																				func _attach_wisp_targets() -> void:
																					for w in _wisps:
																						w._target_player = is_multiplayer_authority()
																						
																						func _save_current_game() -> void:
																							var lit_ids: Array = []
																							for sh in _shrines:
																								if sh.is_lit:
																									lit_ids.append(sh.shrine_id)
																									var tab_ids: Array = []
																									for tb in _tablets:
																										if tb.discovered:
																											tab_ids.append(tb.tablet_id)
																											
																											var state: Dictionary = {
																												"sparks": _collected_spark_ids,player_pos"shrines": lit_ids,
																												"tablets": tab_ids,
																												"player_pos": [_player.global_position.x, _player.global_position.y, _player.global_position.z],
																												"warmth": _player.warmth,
																												"fuel": _player.fuel,
																												"play_seconds": _play_seconds,
																												"high_graphics": _high_graphics,
																												}
																												if GameData.SaveManager.save_game(state):
																													_show_lore("Progress Saved", "Your journey in the Mist Valley has been saved.")
																													_audio.play("tablet")
																													
																													
																													func _restart_world() -> void:
																														GameData.SaveManager.clear_save()
																														get_tree().reload_current_scene()
																														
																														
																														func _toggle_pause() -> void:
																															if _in_intro:
																																return
																																_is_paused = not _is_paused
																																_pause_panel.visible = _is_paused
																																_player.set_controls_locked(_is_paused)
																																if _is_paused:
																																	_refresh_journal()
																																	
																																	
																																	func _toggle_graphics_quality() -> void:
																																		_high_graphics = not _high_graphics
																																		_apply_graphics_quality()
																																		_audio.play("mode")
																																		
																																		
																																		func _refresh_journal() -> void:
																																			var bb: String = "[b]Shrines Ignited (%d / %d)[/b]\n" % [_shrines_lit, GameData.TOTAL_SHRINES]
																																			for sh in _shrines:
																																				if sh.is_lit:
																																					bb += " [color=#ffd27d]%s[/color]: %s\n" % [sh.title, sh.lore]
																																					else:
																																						bb += " [color=#7a8499]??? (Unlit Shrine)[olo
													
																															
																								
