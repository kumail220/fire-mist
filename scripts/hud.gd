extends CanvasLayer

var zone_label: Labelvar 
var mode_label: Labelvar 
var banner_label: Label

func _ready() -> void:
	_build_ui()
	
	
func _build_ui() -> void:
		var root := Control.new()
		root.set_anchors_preset(Control.PRESET_FULL_RECT)
		root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(root)
		
		# Top-left status card
		var panel := PanelContainer.new()
		panel.position = Vector2(18, 18)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.08, 0.09, 0.14, 0.72)
		style.border_color = Color(0.95, 0.58, 0.28, 0.85)
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		style.set_content_margin_all(12)
		panel.add_theme_stylebox_override("panel", style)
		root.add_child(panel)
		
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		panel.add_child(box)
		
		zone_label = Label.new()
		zone_label.text = "FIRE & MIST  |  Misty Meadow"
		zone_label.add_theme_font_size_override("font_size", 18)
		zone_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.68))
		box.add_child(zone_label)
		
		stats_label = Label.new()
		stats_label.text = "Fire Sparks: 0 / 12   |   Shrines Lit: 0 / 3"
		stats_label.add_theme_font_size_override("font_size", 14)
		box.add_child(stats_label)
		
		mode_label = Label.new()
		mode_label.text = "Mode: Wander [Q]   |   View: 3rd Person [V]"
		mode_label.add_theme_font_size_override("font_size", 13)
		mode_label.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
		box.add_child(mode_label)
		
		# Center crosshair dot
		var crosshair := ColorRect.new()
		crosshair.size = Vector2(4, 4)
		crosshair.color = Color(1, 1, 1, 0.75)
		crosshair.set_anchors_preset(Control.PRESET_CENTER)
		crosshair.offset_left = -2
		crosshair.offset_top = -2
		crosshair.offset_right = 2
		crosshair.offset_bottom = 2
		crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(crosshair)
		
		# Interaction prompt
		prompt_label = Label.new()
		prompt_label.text = ""
		prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		prompt_label.offset_left = -220
		prompt_label.offset_right = 220
		prompt_label.offset_top = -95
		prompt_label.offset_bottom = -65
		prompt_label.add_theme_font_size_override("font_size", 17)
		prompt_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
		root.add_child(prompt_label)
		
		# Center completion banner
		banner_label = Label.new()
		banner_label.text = ""
		banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
		banner_label.offset_left = -260
		banner_label.offset_right = 260
		banner_label.offset_top = 80
		banner_label.offset_bottom = 120
		banner_label.add_theme_font_size_override("font_size", 24)
		banner_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.45))
		root.add_child(banner_label)
		
		# Controls footer
		var controls := Label.new()
		controls.text = "WASD: Move | Shift: Sprint | Space: Jump | V: 1st/3rd View | Q: Wander/Lantern | E: Ignite | Esc: Mouse"
		controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		controls.offset_left = 18
		controls.offset_top = -32
		controls.offset_right = 820
		controls.offset_bottom = -10
		controls.add_theme_font_size_override("font_size", 12)
		controls.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9, 0.75))
		root.add_child(controls)
		
		
func update_stats(sparks: int, total_sparks: int, shrines: int, total_shrines: int) -> void:
			stats_label.text = "Fire Sparks: %d / %d   |   Shrines Lit: %d / %d" % [sparks, total_sparks, shrines, total_shrines]
			if shrines >= total_shrines and sparks >= total_sparks:
				banner_label.text = "The Mist Has Cleared! (Phase 1 Complete)"
			elif shrines >= total_shrines:
					banner_label.text = "All Shrines Ignited! Collect remaining Sparks."
					
					
func update_zone(zone_name: String) -> void:
						zone_label.text = "FIRE & MIST  |  %s" % zone_name
						
						
func update_state(lantern_on: bool, first_person: bool) -> void:
							var mode_text := "Fire Lantern [Q]" if lantern_on else "Wander [Q]"
							var view_text := "1st Person [V]" if first_person else "3rd Person [V]"
							mode_label.text = "Mode: %s   |   View: %s" % [mode_text, view_text]
							
							
func set_prompt(text: String) -> void:
		prompt_label.text = text
