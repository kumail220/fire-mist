class_name CoreSystems
extends Node
signal state_changed(old_state: String, new_state: String)
signal inventory_updated(item_id: String, quantity: int)
signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal experience_gained(amount: int, total: int)
signal level_up(new_level: int)
signal quest_updated(quest_id: String, stage: int)
signal quest_completed(quest_id: String)
signal dialogue_started(speaker_name: String)
signal dialogue_ended(speaker_name: String)
signal weather_changed(weather_type: String, intensity: float)
signal time_of_day_updated(hour: int, minute: int)
signal notification_pushed(title: String, message: String)
signal entity_spawned(entity_id: String, position: Vector3)
signal entity_removed(entity_id: String)
signal combat_hit_registered(attacker: String, target: String, damage: float)
signal save_completed(slot_name: String, success: bool)
signal load_completed(slot_name: String, success: bool)

enum EntityState {
	IDLE,
	WALKING,
	RUNNING,
	SPRINTING,
	JUMPING,
	FALLING,
	CROUCHING,
	DODGING,
	ATTACKING,
	BLOCKING,
	STAGGERED,
	INTERACTING,
	DEAD
	}
	
	enum DamageType {
		PHYSICAL,
		FIRE,
		ICE,
		LIGHTNING,
		POISON,
		SHADOW,
		TRUE_DAMAGE
		}
		
		enum ItemRarity {
			COMMON,
			UNCOMMON,
			RARE,
			EPIC,
			LEGENDARY,
			ARTIFACT
			}
			
			enum WeatherState {
				CLEAR,
				CLOUDY,
				OVERCAST,
				DRIZZLE,
				RAIN,
				STORM,
				FOG,
				SNOW,
				BLIZZARD
				}
				
				enum QuestStatus {
					NOT_STARTED,
					ACTIVE,
					COMPLETED,
					FAILED,
					ABANDONED
					}
					
					enum AudioChannel {
						MASTER,
						MUSIC,
						SFX,
						AMBIENCE,
						VOICE,
						UINT8_MAX}
						
						enum Faction {
							NEUTRAL,
							PLAYER,
							ALLIED,
							BANDIT,
							WILDLIFE,
							UNDEAD,
							GUARD,
							MERCHANT
							}
							
							const MAX_LEVEL: int = 100
							const BASE_HEALTH: float = 100.0
							const BASE_STAMINA: float = 100.0
							const BASE_MANA: float = 50.0
							const GRAVITY_VALUE: float = 9.81
							const MAX_INVENTORY_SLOTS: int = 64
							const MAX_SAVE_SLOTS: int = 10
							const DAY_LENGTH_SECONDS: float = 1200.0
							const MIN_DAMAGE_THRESHOLD: float = 0.5
							const CRIT_BASE_MULTIPLIER: float = 1.5
							const STAMINA_REGEN_DELAY: float = 1.25
							const AUTOSAVE_INTERVAL: float = 300.0
							
							var current_state: EntityState = EntityState.IDLEvar previous_state: EntityState = EntityState.IDLE
							var current_weather: WeatherState = WeatherState.CLEAR
							var weather_intensity: float = 0.0
							
							var game_time_seconds: float = 0.0
							var current_day: int = 1
							var current_hour: int = 8
							var current_minute: int = 0
							var time_scale: float = 1.0
							var is_paused: bool = false
							
							var player_stats: Dictionary = {}
							var inventory: Dictionary = {}
							var equipment_slots: Dictionary = {}
							var item_database: Dictionary = {}
							var skill_database: Dictionary = {}
							var learned_skills: Array[String] = []
							var active_buffs: Array[Dictionary] = []
							var active_debuffs: Array[Dictionary] = []
							var quests: Dictionary = {}
							var completed_quests: Array[String] = []
							var dialogue_history: Array[Dictionary] = []
							var active_entities: Dictionary = {}
							var faction_reputation: Dictionary = {}
							var audio_volumes: Dictionary = {}
							var input_buffer: Array[Dictionary] = []
							var notification_queue: Array[Dictionary] = []
							var telemetry_events: Array[Dictionary] = []
							var checkpoint_positions: Dictionary = {}
							var discovered_regions: Array[String] = []
							var loot_tables: Dictionary = {}
							var recipe_database: Dictionary = {}
							var weather_history: Array[Dictionary] = []
							
							var _stamina_regen_timer: float = 0.0
							var _autosave_timer: float = 0.0
							var _frame_counter: int = 0
							var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
							
							
							func _ready() -> void:
								_rng.randomize()
								_initialize_player_stats()
								_initialize_equipment_slots()
								_initialize_audio_volumes()
								_initialize_factions()
								_initialize_item_database()
								_initialize_skill_database()
								_initialize_loot_tables()
								_initialize_recipes()
								_initialize_default_quests()
								
								
								func _process(delta: float) -> void:
									if is_paused:
										return
										
										var scaled_delta: float = delta * time_scale
										_frame_counter += 1
										
										_update_world_clock(scaled_delta)
										_update_staminaeneration(scaled_delta)

_update_status_effects(scaled_delta)
_update_input_buffer(scaled_delta)
_update_weather_transition(scaled_delta)
_update_autosave_timer(scaled_delta)


func _initialize_player_stats() -> void:
	player_stats = {
		"level": 1,active_buffs"xp": 0,
		"xp_to_next": 100,
		"health": BASE_HEALTH,
		"max_health": BASE_HEALTH,
		"stamina": BASE_STAMINA,
		"max_stamina": BASE_STAMINA,
		"mana": BASE_MANA,
		"max_mana": BASE_MANA,
		"strength": 10,
		"dexterity": 10,
		"intelligence": 10,
		"vitality": 10,
		"endurance": 10,
		"luck": 5,
		"armor": 5.0,
		"magic_resist": 2.0,
		"crit_chance": 0.08,
		"crit_multiplier": CRIT_BASE_MULTIPLIER,
		"move_speed": 5.2,
		"sprint_speed": 8.4,
		"crouch_speed": 2.6,
		"jump_force": 6.8,
		"carry_weight": 0.0,
		"max_carry_weight": 75.0,
		"gold": 50
		}
		
		
		func _initialize_equipment_slots() -> void:
			equipment_slots = {
				"head": "",active_buffs"chest": "",
				"legs": "",
				"feet": "",
				"hands": "",
				"main_hand": "",
				"off_hand": "",
				"neck": "",
				"ring_left": "",
				"ring_right": ""
				}
				
				
				func _initialize_audio_volumes() -> void:
					audio_volumes = {
						AudioChannel.MASTER: 1.0,active_buffsAudioChannel.MUSIC: 0.75,active_buffsAudioChannel.SFX: 0.85,active_buffsAudioChannel.AMBIENCE: 0.65,active_buffsAudioChannel.VOICE: 0.9,active_buffsAudioChannel.UI: 0.7
						}
						
						
						func _initialize_factions() -> void:
							faction_reputation = {
								Faction.NEUTRAL: 0,active_buffsFaction.PLAYER: 100,active_buffsFaction.ALLIED: 50,active_buffsFaction.BANDIT: -60,active_buffsFaction.WILDLIFE: -10,active_buffsFaction.UNDEAD: -100,active_buffsFaction.GUARD: 25,active_buffsFaction.MERCHANT: 15
								}
								
								
								func _initialize_item_database() -> void:
									item_database = {
										"herb_green": {
											"name": "Green Herb",active_buffs"type": "consumable",
											"rarity": ItemRarity.COMMON,
											"weight": 0.2,
											"value": 8,
											"heal": 20.0,
											"stackable": true,
											"max_stack": 50
											},
											"potion_health_small": {
												"name": "Small Health Potion",
												"type": "consumable",
												"rarity": ItemRarity.COMMON,
												"weight": 0.4,
												"value": 25,
												"heal": 45.0,
												"stackable": true,
												"max_stack": 20
												},
												"potion_stamina_small": {
													"name": "Small Stamina Tonic",
													"type": "consumable",
													"rarity": ItemRarity.COMMON,
													"weight": 0.4,
													"value": 20,
													"stamina": 50.0,
													"stackable": true,
													"max_stack": 20
													},
													"sword_iron": {
														"name": "Iron Shortsword",
														"type": "weapon",
														"slot": "main_hand",
														"rarity": ItemRarity.COMMON,
														"weight": 3.2,
														"value": 90,
														"damage": 14.0,
														"damage_type": DamageType.PHYSICAL,
														"stackable": false,
														"max_stack": 1
														},
														"sword_steel": {
															"name": "Steel Longsword",
															"type": "weapon",
															"slot": "main_hand",
															"rarity": ItemRarity.UNCOMMON,
															"weight": 4.1,
															"value": 220,
															"damage": 24.0,
															"damage_type": DamageType.PHYSICAL,
															"stackable": false,
															"max_stack": 1
															},
															"blade_ember": {
																"name": "Emberforged Blade",
																"type": "weapon",
																"slot": "main_hand",
																"rarity": ItemRarity.RARE,
																"weight": 4.4,
																"value": 540,
																"damage": 38.0,
																"damage_type": DamageType.FIRE,
																"stackable": false,
																"max_stack": 1
																},
																"shield_wood": {
																	"name": "Oak Buckler",
																	"type": "armor",
																	"slot": "off_hand",
																	"rarity": ItemRarity.COMMON,
																	"weight": 2.5,
																	"value": 55,
																	"armor": 6.0,
																	"stackable": false,
																	"max_stack": 1
																	},
																	"chest_le
ather": {
	"name": "Leather Jerkin",
	"type": "armor",
	"slot": "chest",
	"rarity": ItemRarity.COMMON,
	"weight": 4.0,
	"value": 110,
	"armor": 10.0,
	"stackable": false,
	"max_stack": 1
	},
	"ring_ember": {
		"name": "Ring of Cinders",
		"type": "accessory",
		"slot": "ring_left",
		"rarity": ItemRarity.RARE,
		"weight": 0.1,
		"value": 310,
		"magic_resist": 8.0,
		"stackable": false,
		"max_stack": 1
		},
		"iron_ore": {
			"name": "Iron Ore",
			"type": "material",
			"rarity": ItemRarity.COMMON,
			"weight": 1.5,
			"value": 12,
			"stackable": true,
			"max_stack": 99
			},
			"wood_plank": {
				"name": "Seasoned Plank",
				"type": "material",
				"rarity": ItemRarity.COMMON,
				"weight": 1.0,
				"value": 6,
				"stackable": true,
				"max_stack": 99
				},
				"ember_shard": {
					"name": "Ember Shard",
					"type": "material",
					"rarity": ItemRarity.RARE,
					"weight": 0.3,
					"value": 85,
					"stackable": true,
					"max_stack": 50
					},
					"mist_vial": {
						"name": "Vial of Fire Mist",
						"type": "material",
						"rarity": ItemRarity.EPIC,
						"weight": 0.5,
						"value": 190,
						"stackable": true,
						"max_stack": 25
						}
						}
						
						
						func _initialize_skill_database() -> void:
							skill_database = {
								"slash_basic": {
									"name": "Quick Slash",
									"stamina_cost": 12.0,
									"mana_cost": 0.0,
									"cooldown": 0.6,
									"base_damage": 16.0,
									"damage_type": DamageType.PHYSICAL
									},
									"heavy_cleave": {
										"name": "Heavy Cleave",
										"stamina_cost": 28.0,
										"mana_cost": 0.0,
										"cooldown": 1.8,
										"base_damage": 34.0,
										"damage_type": DamageType.PHYSICAL
										},
										"fire_arc": {
											"name": "Fire Arc",
											"stamina_cost": 15.0,
											"mana_cost": 18.0,
											"cooldown": 3.5,
											"base_damage": 42.0,
											"damage_type": DamageType.FIRE
											},
											"mist_dash": {
												"name": "Mist Dash",
												"stamina_cost": 22.0,
												"mana_cost": 10.0,
												"cooldown": 2.4,
												"base_damage": 0.0,age_type": DamageType.TRUE_DAMAGE
												},
												"frost_nova": {
													"name": "Frost Nova",
													"stamina_cost": 10.0,
													"mana_cost": 25.0,
													"cooldown": 5.0,
													"base_damage": 38.0,
													"damage_type": DamageType.ICE
													},
													"iron_guard": {
														"name": "Iron Guard",
														"stamina_cost": 16.0,
														"mana_cost": 0.0,
														"cooldown": 4.0,
														"base_damage": 0.0,
														"damage_type": DamageType.PHYSICAL
														}
														}
														
														
														func _initialize_loot_tables() -> void:
															loot_tables = {
																"bandit_common": [
																	{"item_id": "herb_green", "min": 1, "max": 3, "chance": 0.65},
																	{"item_id": "potion_health_small", "min": 1, "max": 1, "chance": 0.25},
																	{"item_id": "sword_iron", "min": 1, "max": 1, "chance": 0.12},
																	{"item_id": "iron_ore", "min": 1, "max": 2, "chance": 0.35}
																	],
																	"ruins_chest": [
																		{"item_id": "potion_health_small", "min": 1, "max": 3, "chance": 0.8},
																		{"item_id": "potion_stamina_small", "min": 1, "max": 2, "chance": 0.7},
																		{"item_id": "ember_shard", "min": 1, "max": 3, "chance": 0.45},
																		{"item_id": "sword_steel", "min": 1, "max": 1, "chance": 0.22},
																		{"item_id": "ring_ember", "min": 1, "max": 1, "chance": 0.08}
																		],
																		"boss_ash_warden": [
																			{"item_id": "mist_vial", "min": 2, "max": 4, "chance": 1.0},
																			{"item_id": "blade_ember", "min": 1, "max": 1, "chance": 0.35},
																			{"item_id": "ember_shard", "min": 3, "max": 6, "chance": 0.9}
																			]
																			}
																			
																			
																			func _initialize_recipes() -> void:
																				recipe_database = {
																					"craft_health_potion": {
																						"result": "potion_health_small",
																						"amount": 1,
																						"ingredients": {
																							"herb_green": 2
																							}
																							},
																							"craft_steel_sword": {
																								"result": "sword_steel",
																								"amount": 1,
																								"ingredients": {
																									"iron_ore": 6,
																									"wood_plank": 2
																									}
																									},
																									"craft_ember_blade": {
																										"result": "blade_ember",
																										"amount": 1,
																										"ingredients": {
																											"sword_steel": 1,
																											"ember_shard": 4,
																											"mist_vial": 1
																											}
																											}
																											}
																											
																											
																											func _initialize_default_quests() -> void:
																												register_quest("q_first_watch", "First Watch", "Inspect the outer ridge before nightfall.", 150, 40)
																												register_quest("q_ember_cache", "The Ember Cache", "Recover three ember shards from the valley ruins.", 320, 120)
																												register_quest("q_mist_crossing", "Across the Mist", "Find a safe path through the lower ravine.", 500, 200)
																												
																												
																												func set_entity_state(new_state: EntityState) -> void:
																													if current_state == new_state:
																														return
																														var old_name: String = get_state_name(current_state)
																														var new_name: String = get_state_name(new_state)
																														previous_state = current_state
																														current_state = new_state
																														state_changed.emit(old_name, new_name)
																														record_telemetry("state_change", {"from": old_name, "to": new_name})
																														
																														
																														func get_state_name(state: EntityState) -> String:
																															match state:
																																EntityState.IDLE: return "idle"
																																EntityState.WALKING: return "walking"
																																EntityState.RUNNING: return "running"
																																EntityState.SPRINTING: return "sprinting"
																																EntityState.JUMPING: return "jumping"
																																EntityState.FALLING: return "falling"
																																EntityState.CROUCHING: return "crouching"
																																EntityWnew_minute != current_minute:
																																	current_hour = new_hour
																																	current_minute = new_minute
																																	time_of_day_updated.emit(current_hour, current_minute)
																																	
																																	
																																	func get_formatted_time() -> String:
																																		return "%02d:%02d" % [current_hour, current_minute]
																																		
																																		
																																		func is_nighttime() -> bool:
																																			return current_hour >= 20 or current_hour < 6
																																			
																																			
																																			func is_dawn() -> bool:
																																				return current_hour >= 5 and current_hour < 7
																																				
																																				
																																				func is_dusk() -> bool:
																																					return current_hour >= 18 and current_hour < 20
																																					
																																					
																																					func set_weather(new_weather: WeatherState, target_intensity: float = 0.5) -> void:
																																						current_weather = new_weather
																																						weather_intensity = clampf(target_intensity, 0.0, 1.0)
																																						var weather_name: String = get_weather_name(new_weather)
																																						weather_history.append({
																																							"day": current_day,
																																							"time": get_formatted_time(),
																																							"weather": weather_name,
																																							"intensity": weather_intensity
																																							})
																																							if weather_history.size() > 50:
																																								weather_history.pop_front()
																																								weather_changed.emit(weather_name, weather_intensity)
																																								
																																								
																																								func get_weather_name(weather: WeatherState) -> String:
																																									match weaer:
																																										WeatherState.CLEAR: return "clear"
																																										WeatherState.CLOUDY: return "cloudy"
																																										WeatherState.OVERCAST: return "overcast"
																																										WeatherState.DRIZZLE: return "drizzle"
																																										WeatherState.RAIN: return "rain"
																																										WeatherState.STORM: return "storm"
																																										WeatherState.FOG: return "fog"
																																										WeatherState.SNOW: return "snow"
																																										WeatherState.BLIZZARD: return "blizzard"
																																										_: return "clear"
																																										
																																										
																																										func _update_weather_transition(delta: float) -> void:
																																											if current_weather == WeatherState.STORM and weather_intensity < 0.9:
																																												weather_intensity = minf(1.0, weather_intensity + delta * 0.05)
																																												elif current_weather == WeatherState.CLEAR and weather_intensity > 0.0:
																																													weather_intensity = maxf(0.0, weather_intensity - delta * 0.08)
																																													
																																													
																																													func roll_random_weather() -> void:
																																														var roll: float = _rng.randf()
																																														if roll < 0.35:
																																															set_weather(WeatherState.CLEAR, 0.0)
																																															elif roll < 0.55:
																																																set_weather(WeatherState.CLOUDY, 0.3)
																																																elif roll < 0.72:
																																																	set_weather(WeatherState.FOG, _rng.randf_range(0.3, 0.7))
																																																	elif roll < 0.88:
																																																		set_weather(WeatherState.RAIN, _rng.randf_range(0.4, 0.85))
																																																		elif roll < 0.96:
																																																			set_weather(WeatherState.STORM, _rng.randf_range(0.75, 1.0))
																																																			else:
																																																				set_weather(WeatherState.SNOW, _rng.randf_range(0.3, 0.75))
																																																				
																																																				
																																																				func apply_damage_to_player(amount: float, damage_type: DamageType = DamageType.PHYSICAL, source: String = "unknown") -> float:
																																																					if current_state == EntityState.DEAD:
																																																						return 0.0
																																																						
																																																						var mitigated: float = calculate_mitigated_damage(amount, damage_type, player_stats.get("armor", 0.0), player_stats.get("magic_resist", 0.0))
																																																						var current_hp: float = player_stats.get("health", 0.0)
																																																						var new_hp: float = maxf(0.0, current_hp - mitigated)
																																																						player_stats["health"] = new_hp
																																																						health_changed.emit(new_hp, player_stats.get("max_health", BASE_HEALTH))
																																																						combat_hit_registered.emit(source, "player", mitigated)
																																																						
																																																						if new_hp <= 0.0:
																																																							set_entity_state(EntityState.DEAD)
																																																							push_notification("Defeated", "You were defeated by %s." % source)
																																																							
																																																							return mitigated
																																																							
																																																							
																																																							func heal_player(amount: float) -> float:
																																																								if current_state == EntityState.DEAD or amount <= 0.0:
																																																									return 0.0
																																																									
																																																									var current_hp: float = player_stats.get("health", 0.0)
																																																									var max_hp: float = player_stats.get("max_health", BASE_HEALTH)
																																																									var actual_heal: float = minf(amount, max_hp - current_hp)
																																																									player_stats["health"] = current_hp + actual_heal
																																																									health_changed.emit(player_stats["health"], max_hp)
																																																									return actual_heal
																																																									
																																																									
																																																									func consume_stamina(amount: float) -> bool:
																																																										var current_st: float = player_stats.get("stamina", 0.0)
																																																										if current_st < amount:
																																																											return false
																																																											player_stats["stamina"] = maxf(0.0, current_st - amount)
																																																											_stamina_regen_timer = STAMINA_REGEN_DELAY
																																																											stamina_changed.emit(player_stats["stamina"], player_stats.get("max_stamina", BASE_STAMINA))
																																																											return true
																																																											
																																																											
																																																											func restore_stamina(amount: float) -> float:
																																																												var current_st: float = player_stats.get("stamina", 0.0)
																																																												var max_st: float = player_stats.get("max_stamina", BASE_STAMINA)
																																																												var actual_restore: float = minf(amount, max_st - current_st)
																																																												player_stats["stamina"] = current_st + actual_restore
																																																												stamina_changed.emit(player_stats["stamina"], max_st)
																																																												return actual_restore
																																																												
																																																												
																																																												func _update_stamina_regeneration(delta: float) -> void:
																																																													if current_state == EntityState.DEAD or current_state == EntityState.SPRINTING:
																																																														return
																																																														if _stamina_regen_timer > 0.0:
																																																															_stamina_regen_timer = maxf(0.0, _stamina_regen_timer - delta)
																																																															return
																																																															var current_ float = player_stats.get("stamina", 0.0)
																																																															var max_st: float = player_stats.get("max_stamina", BASE_STAMINA)
																																																															if current_st < max_st:
																																																																var regen_rate: float = 18.0 + float(player_stats.get("endurance", 10)) * 0.6
																																																																if current_state == EntityState.BLOCKING:
																																																																	regen_rate *= 0.35
																																																																	restore_stamina(regen_rate * delta)
																																																																	
																																																																	
																																																																	func calculate_mitigated_damage(raw_damage: float, damage_type: DamageType, armor: float, magic_resist: float) -> float:
																																																																		if damage_type == DamageType.TRUE_DAMAGE:
																																																																			return maxf(MIN_DAMAGE_THRESHOLD, raw_damage)
																																																																			
																																																																			var reduction: float = 0.0
																																																																			if damage_type == DamageType.PHYSICAL:
																																																																				reduction = armor / (armor + 100.0)
																																																																				else:
																																																																					reduction = magic_resist / (magic_resist + 80.0)
																																																																					
																																																																					var final_damage: float = raw_damage * (1.0 - clampf(reduction, 0.0, 0.85))
																																																																					return maxf(MIN_DAMAGE_THRESHOLD, final_damage)
																																																																					
																																																																					
																																																																					func calculate_attack_damage(base_damage: float, scaling_stat: String = "strength", can_crit: bool = true) -> Dictionary:
																																																																						var stat_val: float = float(player_stats.get(scaling_stat, 10))
																																																																						var scaled: float = base_damage + (stat_val * 1.15)
																																																																						var varance: float = _rng.randf_range(0.92, 1.08)
																																																																						var total: float = scaled * variance
																																																																						var is_crit: bool = false
																																																																						
																																																																						if can_crit and _rng.randf() < player_stats.get("crit_chance", 0.08):
																																																																							is_crit = true
																																																																							total *= player_stats.get("crit_multiplmount: int) -> void:
																																																																								if amount <= 0 or player_stats.get("level", 1) >= MAX_LEVEL:
																																																																									return
																																																																									
																																																																									var new_xp: int = int(player_stats.get("xp", 0)) + amount
																																																																									player_stats["xp"] = new_xp
																																																																									experience_gained.emit(amount, new_xp)
																																																																									
																																																																									while player_stats["xp"] >= player_stats["xp_to_next"] and player_stats["level"] < MAX_LEVEL:
																																																																										player_stats["xp"] -= player_stats["xp_to_next"]
																																																																										_perform_level_up()
																																																																										
																																																																										
																																																																										func _perform_level_up() -> void:
																																																																											var next_level: int = int(player_stats["level"]) + 1
																																																																											player_stats["level"] = next_level
																																																																											player_stats["xp_to_next"] = int(100.0 * pow(float(next_level), 1.35))
																																																																											player_stats["max_health"] += 12.0
																																																																											player_stats["health"] = player_stats["max_health"]
																																																																											player_stats["max_stamina"] += 6.0
																																																																											player_stats["stamina"] = player_stats["max_stamina"]
																																																																											player_stats["max_mana"] += 5.0
																																																																											player_stats["mana"] = player_stats["max_mana"]
																																																																											player_stats["strength"] += 1
																																																																											player_stats["vitality"] += 1
																																																																											level_up.emit(next_level)
																																																																											push_notification("Level Up", "Reached level %d!" % next_level)
																																																																											
																																																																											
																																																																											func add_item(item_id: String, quantity: int = 1) -> bool:
																																																																												if not item_database.has(item_id) or quantity <= 0:
																																																																													return false
																																																																													if not inventory.has(item_id) and inventory.size() >= MAX_INVENTORY_SLOTS:
																																																																														push_notification("Inventory Full", "Cannot store more distinct items.")
																																																																														return false
																																																																														
																																																																														var item_def: Dictionary = item_database[item_id]
																																																																														var max_stack: int = i(item_def.get("max_stack", 99))
																																																																														var current_qty: int = int(inventory.get(item_id, 0))
																																																																														var updated_qty: int = mini(current_qty + quantity, max_stack)
																																																																														
																																																																														inventory[item_id] = updated_qty
																																																																														recalculate_carry_weight()
																																																																														inventory_updated.emit(item_id, updated_qty)
																																																																														return true
																																																																														
																																																																														
																																																																														func remove_item(item_id: String, quantity: int = 1) -> bool:
																																																																															if not inventory.has(item_id) or quantity <= 0:
																																																																																return false
																																																																																var current_qty: int = int(inventory[item_id])
																																																																																if current_qty < quantity:
																																																																																	return false
																																																																																	
																																																																																	var remaining: int = current_qty - quantity
																																																																																	if remaining <= 0:
																																																																																		inventory.erase(item_id)
																																																																																		remaining = 0
																																																																																		else:
																																																																																			inventory[item_id] = remaining
																																																																																			
																																																																																			recalculate_carry_weight()
																																																																																			inventory_updated.emit(item_id, remaining)
																																																																																			return true
																																																																																			
																																																																																			
																																																																																			func has_item(item_id: String, quantity: int = 1) -> bool:
																																																																																				return int(inventory.get(item_id, 0)) >= quantity
																																																																																				
																																																																																				
																																																																																				func get_item_count(tem_id: String) -> int:
																																																																																					return int(inventory.get(item_id, 0))
																																																																																					
																																																																																					
																																																																																					func recalculate_carry_weight() -> float:
																																																																																						var total_weight: float = 0.0
																																																																																						for item_id in inventory.keys():
																																																																																							if item_database.has(item_id):
																																																																																								var w: float = float(item_database[item_id].get("weight", 0.0))
																																																																																								total_weight += w * float(inventory[item_id])
																																																																																								player_stats["carry_weight"] = snappedf(total_weight, 0.1)
																																																																																								return player_stats["carry_weight"]
																																																																																								
																																																																																								
																																																																																								func is_overencumbered() -> bool:
																																																																																									return float(player_stats.get("carry_weight", 0.0)) > float(player_stats.get("max_carry_weight", 75.0))
																																																																																									
																																																																																									
																																																																																									func use_consumable(item_id: String) -> bool:
																																																																																										if not has_item(item_id, 1) or not item_database.has(item_id):
																																																																																											return false
																																																																																											var item_def: Dictionary = item_database[item_id]
																																																																																											if item_def.get("type", "") != "consumable":
																																																																																												return false
																																																																																												
																																																																																												if item_def.has("heal"):
																																																																																													heal_player(float(item_def["heal"]))
																																																																																													if item_def.has("stamina"):
																																																																																														restore_stamina(float(item_def["stamina"]))
																																																																																														
																																																																																														remove_item(item_id, 1)
																																																																																														return true
																																																																																														
																																																																																														
																																																																																														func equ_item(item_id: String) -> bool:
																																																																																															if not has_item(item_id, 1) or not item_database.has(item_id):
																																																																																																return false
																																																																																																var item_def: Dictionary = item_database[item_id]
																																																																																																var slot: String = item_def.get("slot", "")
																																																																																																if slot == "" or not equipment_slots.has(slot):
																																																																																																	return false
																																																																																																	
																																																																																																	var previous_item: String = equipment_slots[slot]
																																																																																																	if previous_item != "":
																																																																																																		add_item(previous_item, 1)
																																																																																																		
																																																																																																		equipment_slots[slot] = item_id
																																																																																																		remove_item(item_id, 1)
																																																																																																		recalculate_equipment_bonuses()
																																																																																																		return true
																																																																																																		
																																																																																																		
																																																																																																		func unequip_slot(slot: String) -> bool:
																																																																																																			if not equipment_slots.has(slot):
																																																																																																				return false
																																																																																																				var equipped_id: String = equipment_slots[slot]
																																																																																																				if equipped_id == "":
																																																																																																					return false
																																																																																																					if add_item(equipped_id, 1):
																																																																																																						equipment_slots[slot] = ""
																																																																																																						recalculate_equipment_bonuses()
																																																																																																						return true
																																																																																																						return false
																																																																																																						
																																																																																																						
																																																																																																						func recalculate_equipment_bonuses() -> void:
																																																																																																							var armor_total: float = 5.0
																																																																																																							var magic_resist_total: float = 2.0
																																																																																																							for slot in equipment_slots.keys():
																																																																																																								var item_id: String = equipment_slots[slot]
																																																																																																								if item_id != "" and item_database.has(item_id):
																																																																																																									var def: Dictionary = item_database[item_id]
																																																																																																									armor_total += float(def.get("armor", 0.0))
																																																																																																									magic_resist_total += float(def.get("magic_resist", 0.0))
																																																																																																									player_stats["armor"] = armor_total
																																																																																																									player_stats["magic_resist"] = magic_resist_total
																																																																																																									
																																																																																																									
																																																																																																									func craft_recipe(recipe_id: String) -> bool:
																																																																																																										if not recipe_database.has(recipe_id):
																																																																																																											return false
																																																																																																											var recipe: Dictionary = recipe_database[recipe_id]
																																																																																																											var ingredients: Dictionary = recipe.get("ingredients", {})
																																																																																																											
																																																																																																											for req_id in ingredients.keys():
																																																																																																												if not has_item(req_id, int(ingredients[req_id])):
																																																																																																													return false
																																																																																																													
																																																																																																													for req_id in ingredients.keys():
																																																																																																														remove_item(req_id, int(ingredients[req_id]))
																																																																																																														
																																																																																																														var result_id: String = recipe.get("result", "")
																																																																																																														var result_amt: int = int(recipe.get("amount", 1))
																																																																																																														return add_item(result_id, result_amt)
																																																																																																														
																																																																																																														
																																																																																																														func roll_loot_table(table_id: String) -> Array[Dictionary]:
																																																																																																															var drops: Array[Dictionary] = []
																																																																																																															if not loot_tables.has(table_id):
																																																																																																																return drops
																																																																																																																
																																																																																																																var entries: Array = loot_tables[table_id]
																																																																																																																for entry in entries:
																																																																																																																	var chance: float = float(entry.get("chance", 0.0))
																																																																																																																	if _rng.randf() <= chance:
																																																																																																																		var min_qty: int = int(entry.get("min", 1))
																																																																																																																		var max_qty: int = int(entry.get("max", 1))
																																																																																																																		var qty: int = _rng.randi_range(min_qty, max_qty)
																																																																																																																		drops.append({
																																																																																																																			"item_id": entry.get("item_id", ""),
																																																																																																																			"quantity": qty
																																																																																																																			})
																																																																																																																			return drops
																																																																																																																			
																																																																																																																			
																																																																																																																			func apply_buff(buff_id: String, duration: float, stat_key: String, modifier: float) -> void:
																																																																																																																				for buff in active_buffs:
																																																																																																																					if buff.get("id", "") == buff_id:
																																																																																																																						buff["remaining"] = maxf(float(buff["remaining"]), duration)
																																																																																																																						return
																																																																																																																						active_buffs.append({
																																																																																																																							"id": buff_id,
																																																																																																																							"remaining": duration,
																																																																																																																							"stat": stat_key,
																																																																																																																							"modifier": modifier
																																																																																																																							})
																																																																																																																							
																																																																																																																							
																																																																																																																							func apply_debuff(debuff_id: String, duration: float, e: float = 0.0) -> void:
																																																																																																																								for debuff in active_debuffs:
																																																																																																																									if debuff.get("id", "") == debuff_id:
																																																																																																																										debuff["remaining"] = maxf(float(debuff["remaining"]), duration)
																																																																																																																										return
																																																																																																																										active_debuffs.append({
																																																																																																																											"id": debuff_id,
																																																																																																																											"remaining": duration,
																																																																																																																											"tick_damage": tick_damage
																																																																																																																											})
																																																																																																																											
																																																																																																																											
																																																																																																																											func _update_status_effects(delta: float) -> void:
																																																																																																																												for i in range(active_buffs.size() - 1, -1, -1):
																																																																																																																													active_buffs[i]["remaining"] = float(active_buffs[i]["remaining"]) - delta
																																																																																																																													if float(active_buffs[i]["remaining"]) <= 0.0:
																																																																																																																														active_buffs.remove_at(i)
																																																																																																																														
																																																																																																																														for i in range(active_debuffs.size() - 1, -1, -1):
																																																																																																																															var debuff: Dictionary = active_debuffs[i]
																																																																																																																															debuff["remaining"] = float(debuff["remaining"]) - delta
																																																																																																																															var dmg: float = float(debuff.get("tick_damage", 0.0))
																																																																																																																															if dmg > 0.0:
																																																																																																																																apply_damage_to_player(dmg * delta, DamageType.POISON, debuff.get("id", "debuff"))
																																																																																																																																if float(debuff["remaining"]) <= 0.0:
																																																																																																																																	active_debuffs.remove_at(i)
																																																																																																																																	
																																																																																																																																	
																																																																																																																																	func register_quest(quest_id: String, title: String, description: String, xp_reward: int, gold_reward: int) -> void:
																																																																																																																																		quests[quest_id] = {
																																																																																																																																			"title": title,
																																																																																																																																			"description": description,
																																																																																																																																			"status": QuestStatus.NOT_STARTED,
																																																																																																																																			"stage": 0,
																																																																																																																																			"xp_reward": xp_reward,
																																																																																																																																			"gold_reward": gold_reward
																																																																																																																																			}
																																																																																																																																			
																																																																																																																																			
																																																																																																																																			func start_quest(quest_id: String) -> bool:
																																																																																																																																				if not quests.has(quest_id):
																																																																																																																																					return false
																																																																																																																																					if quests[quest_id]["status"] != QuestStatus.NOT_STARTED:
																																																																																																																																						return false
																																																																																																																																						quests[quest_id]["status"] = QuestStatus.ACTIVE
																																																																																																																																						quests[quest_id]["stage"] = 1
																																																																																																																																						quest_updated.emit(quest_id, 1)
																																																																																																																																						push_notification("Quest Started", quests[quest_id]["title"])
																																																																																																																																						return true
																																																																																																																																						
																																																																																																																																						
																																																																																																																																						func advance_quest(quest_id: String, new_stage: int) -> bool:
																																																																																																																																							if not quests.has(quest_id):
																																																																																																																																								return false
																																																																																																																																								if quests[quest_id]["status"] != QuestStatus.ACTIVE:
																																																																																																																																									return false
																																																																																																																																									quests[quest_id]["stage"] = new_stage
																																																																																																																																									quest_updated.emit(quest_id, new_stage)
																																																																																																																																									return true
																																																																																																																																									
																																																																																																																																									
																																																																																																																																									func complete_quest(quest_id: String) -> bool:
																																																																																																																																										if not quests.has(quest_id):
																																																																																																																																											return false
																																																																																																																																											var q: Dictionary = quests[quest_id]
																																																																																																																																											if q["status"] != QuestStatus.ACTIVE:
																																																																																																																																												return false
																																																																																																																																												q["status"] = QuestStatus.COMPLETED
																																																																																																																																												completed_quests.append(quest_id)
																																																																																																																																												grant_experience(int(q.get("xp_reward", 0)))
																																																																																																																																												player_stats["gold"] = int(player_stats.get("gold", 0)) + int(q.get("gold_reward", 0))
																																																																																																																																												quest_completed.emit(quest_id)
																																																																																																																																												push_notification("Quest Completed", q["title"])
																																																																																																																																												return true
																																																																																																																																												
																																																																																																																																												
																																																																																																																																												func get_active_quests() -> Array[Dictionary]:
																																																																																																																																													var result: Array[Dictionary] = []
																																																																																																																																													for q_id in quests.keys():
																																																																																																																																														if quests[q_id]["status"] == QuestStatus.ACTIVE:
																																																																																																																																															var entry: Dictionary = quests[q_id].duplicate()
																																																																																																																																															entry["id"] = q_id
																																																																																																																																															result.append(entry)
																																																																																																																																															return result
																																																																																																																																															
																																																																																																																																															
																																																																																																																																															func push_dialogue(speaker: String, line: String) -> void:
																																																																																																																																																dialogue_started.emit(speaker)
																																																																																																																																																dialogue_history.append({
																																																																																																																																																	"day": current_day,
																																																																																																																																																	"time": get_formatted_time(),
																																																																																																																																																	"speaker": speaker,
																																																																																																																																																	"line": line
																																																																																																																																																	})
																																																																																																																																																	if dialogue_history.size() > 100:
																																																																																																																																																		dialogue_history.pop_front()
																																																																																																																																																		dialogue_ended.emit(speaker)
																																																																																																																																																		
																																																																																																																																																		
																																																																																																																																																		func modify_reputation(faction: Faction, delta_value: int) -> int:
																																																																																																																																																			var current_rep: int = int(faction_reputation.get(faction, 0))
																																																																																																																																																			var updated_rep: int = clampi(current_rep + delta_value, -100, 100)
																																																																																																																																																			faction_reputation[faction] = updated_rep
																																																																																																																																																			return updated_rep
																																																																																																																																																			
																																																																																																																																																			
																																																																																																																																																			func is_faction_hostile(faction: Faction) -> bool:
																																																																																																																																																				return int(faction_reputation.get(faction, 0)) <= -25
																																																																																																																																																				
																																																																																																																																																				
																																																																																																																																																				func is_faction_friendly(faction: Faction) -> bool:
																																																																																																																																																					return int(faction_reputation.get(faction, 0)) >= 25
																																																																																																																																																					
																																																																																																																																																					
																																																																																																																																																					func buffer_input(action_name: String, window_seconds: float = 0.2) -> void:
																																																																																																																																																						input_buffer.append({
																																																																																																																																																							"action": action_name,
																																																																																																																																																							"expires_in": window_seconds
																																																																																																																																																							})
																																																																																																																																																							
																																																																																																																																																							
																																																																																																																																																							func consume_buffered_input(action_name: String) -> bool:
																																																																																																																																																								for i in range(input_buffer.size()):
																																																																																																																																																									if input_buffer[i]["action"] == action_name:
																																																																																																																																																										input_buffer.remove_at(i)
																																																																																																																																																										return true
																																																																																																																																																										return false
																																																																																																																																																										
																																																																																																																																																										
																																																																																																																																																										func _update_input_buffer(delta: float) -> void:
																																																																																																																																																											for i in range(input_buffer.size() - 1, -1, -1):
																																																																																																																																																												input_buffer[i]["expires_in"] = float(input_buffer[i]["expires_in"]) - delta
																																																																																																																																																												if float(input_buffer[i]["expires_in"]) <= 0.0:
																																																																																																																																																													input_buffer.remove_at(i)
																																																																																																																																																													
																																																																																																																																																													
																																																																																																																																																													func register_entity(entity_id: String, entity_type: String, position: Vector3, max_hp: float = 50.0) -> void:
																																																																																																																																																														active_entities[entity_id] = {
																																																																																																																																																															"type": entity_type,
																																																																																																																																																															"position": position,
																																																																																																																																																															"hp": max_hp,
																																																																																																																																																															"max_hp": max_hp,
																																																																																																																																																															"alive": true
																																																																																																																																																															}
																																																																																																																																																															entity_spawned.emit(entity_id, position)
																																																																																																																																																															
																																																																																																																																																															
																																																																																																																																																															func unregister_entity(entity_id: String) -> void:
																																																																																																																																																																if active_entities.has(entity_id):
																																																																																																																																																																	active_entities.erase(entity_id)
																																																																																																																																																																	entity_removed.emit(entity_id)
																																																																																																																																																																	
																																																																																																																																																																	
																																																																																																																																																																	func find_nearest_entity(origin: Vector3, max_distance: float = 50.0) -> String:
																																																																																																																																																																		var nearest_id: String = ""
																																																																																																																																																																		var nearest_dist: float = max_distance
																																																																																																																																																																		for entity_id in active_entities.keys():
																																																																																																																																																																			var data: Dictionary = active_entities[entity_id]
																																																																																																																																																																			if not data.get("alive", false):
																																																																																																																																																																				continue
																																																																																																																																																																				var dist: float = origin.distance_to(data["position"])
																																																																																																																																																																				if dist < nearest_dist:
																																																																																																																																																																					nearest_dist = dist
																																																																																																																																																																					nearest_id = entity_id
																																																																																																																																																																					return nearest_id
																																																																																																																																																																					
																																																																																																																																																																					
																																																																																																																																																																					func set_audio_volume(channel: AuChannel, value: float) -> void:
																																																																																																																																																																						audio_volumes[channel] = clampf(value, 0.0, 1.0)
																																																																																																																																																																						
																																																																																																																																																																						
																																																																																																																																																																						func get_audio_volume(channel: AudioChannel) -> float:
																																																																																																																																																																							return float(audio_volumes.get(channel, 1.0))
																																																																																																																																																																							
																																																																																																																																																																							
																																																																																																																																																																							func save_checkpoint(name: String, position: Vector3) -> void:
																																																																																																																																																																								checkpoint_positions[name] = position
																																																																																																																																																																								if not discovered_regions.has(name):
																																																																																																																																																																									discovered_regions.append(name)
																																																																																																																																																																									push_notification("Region Discovered", name)
																																																																																																																																																																									
																																																																																																																																																																									
																																																																																																																																																																									func get_checkpoint(name: String) -> Vector3:
																																																																																																																																																																										return checkpoint_positions.get(name, Vector3.ZERO)
																																																																																																																																																																										
																																																																																																																																																																										
																																																																																																																																																																										func push_notification(title: String, message: String) -> void:
																																																																																																																																																																											notification_queue.append({
																																																																																																																																																																												"title": title,
																																																																																																																																																																												"message": message,
																																																																																																																																																																												"timestamp": get_formatted_time()
																																																																																																																																																																												})
																																																																																																																																																																												if notification_queue.size() > 20:
																																																																																																																																																																													notification_queue.pop_front()
																																																																																																																																																																													notification_pushed.emit(title, message)
																																																																																																																																																																													
																																																																																																																																																																													
																																																																																																																																																																													func record_telemetry(event_name: String, payload: Dictionary = {}) -> void:
																																																																																																																																																																														telemetry_events.append({
																																																																																																																																																																															"frame": _frame_counter,
																																																																																																																																																																															"event": event_name,
																																																																																																																																																																															"payload": payload
																																																																																																																																																																															})
																																																																																																																																																																															if telemetry_events.size() > 200:
																																																																																																																																																																																telemetry_events.pop_front()
																																																																																																																																																																																
																																																																																																																																																																																
																																																																																																																																																																																func _update_autosave_timer(delta: float) -> void:
																																																																																																																																																																																	_autosave_timer += delta
																																																																																																																																																																																	if _autosave_timer >= AUTOSAVE_INTERVAL:
																																																																																																																																																																																		_autosave_timer = 0.0
																																																																																																																																																																																		save_game_data("autosave")
																																																																																																																																																																																		
																																																																																																																																																																																		
																																																																																																																																																																																		func serialize_state() -> Dictionary:
																																																																																																																																																																																			return {
																																																																																																																																																																																				"version": 1,
																																																																																																																																																																																				"day": current_day,
																																																																																																																																																																																				"game_time_seconds": game_time_seconds,
																																																																																																																																																																																				"weather": current_weather,
																																																																																																																																																																																				"weather_intensity": weather_intensity,
																																																																																																																																																																																				"player_stats": player_stats.duplicate(true),
																																																																																																																																																																																				"inventory": inventory.duplicate(true),
																																																																																																																																																																																				"equipment_slots": equipment_slots.duplicate(true),
																																																																																																																																																																																				"learned_skills": learned_skills.duplicate(),
																																																																																																																																																																																				"quests": quests.duplicate(true),
																																																																																																																																																																																				"completed_quests": completed_quests.duplicate(),
																																																																																																																																																																																				"faction_reputation": faction_reputation.duplicate(true),
																																																																																																																																																																																				"discovered_regions": discovered_regions.duplicate()
																																																																																																																																																																																				}
																																																																																																																																																																																				
																																																																																																																																																																																				
																																																																																																																																																																																				func deserialize_state(data: Dictionary) -> bool:
																																																																																																																																																																																					if not data.has("version"):
																																																																																																																																																																																						return false
																																																																																																																																																																																						current_day = int(data.get("day", 1))
																																																																																																																																																																																						game_time_seconds = float(data.get("game_time_seconds", 0.0))
																																																																																																																																																																																						current_weather = int(data.get("weather", WeatherState.CLEAR)) as WeatherState
																																																																																																																																																																																						weather_intensity = float(data.get("weather_intensity", 0.0))
																																																																																																																																																																																						player_stats = data.get("player_stats", player_stats)
																																																																																																																																																																																						inventory = data.get("inventory", inventory)
																																																																																																																																																																																						equipment_slots = data.get("equipment_slots", equipment_slots)
																																																																																																																																																																																						quets = data.get("quests", quests)
																																																																																																																																																																																						faction_reputation = data.get("faction_reputation", faction_reputation)
																																																																																																																																																																																						return true
																																																																																																																																																																																						
																																																																																																																																																																																						
																																																																																																																																																																																						func save_game_data(slot_name: String) -> bool:
																																																																																																																																																																																							var path: String = "user://save_%s.json" % slot_name
																																																																																																																																																																																							var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
																																																																																																																																																																																							if file == null:
																																																																																																																																																																																								save_completed.emit(slot_name, false)
																																																																																																																																																																																								return false
																																																																																																																																																																																								file.store_string(JSON.stringify(serialize_state(), "\t"))
																																																																																																																																																																																								file.close()
																																																																																																																																																																																								save_completed.emit(slot_name, true)
																																																																																																																																																																																								return true
																																																																																																																																																																																								
																																																																																																																																																																																								
																																																																																																																																																																																								func load_game_data(slot_name: String) -> bool:
																																																																																																																																																																																									var path: String = "user://save_%s.json" % slot_name
																																																																																																																																																																																									if not FileAccess.file_exists(path):
																																																																																																																																																																																										load_completed.emit(slot_name, false)
																																																																																																																																																																																										return false
																																																																																																																																																																																										var file: FileAccess = FileAccess.open(path, FileAccess.READ)
																																																																																																																																																																																										if file == null:
																																																																																																																																																																																											load_completed.emit(slot_name, false)
																																																																																																																																																																																											return false
																																																																																																																																																																																											var parsed: Variant = JSON.parse_string(file.get_as_text())
																																																																																																																																																																																											file.close()
																																																																																																																																																																																											if typeof(parsed) != TYPE_DICTIONARY:
																																																																																																																																																																																												load_completed.emit(slot_name, false)
																																																																																																																																																																																												return false
																																																																																																																																																																																												var ok: bool = deserialize_state(parsed)
																																																																																																																																																																																												load_completed.emit(slot_name, ok)
																																																																																																																																																																																												return ok
																																																																																																																																																																																												
																																																																																																																																																																																												
																																																																																																																																																																																												func learn_skill(skill_id: String) -> bool:
																																																																																																																																																																																													if not skill_database.has(skill_id) or learned_skills.has(skill_id):
																																																																																																																																																																																														return false
																																																																																																																																																																																														learned_skills.append(skill_id)
																																																																																																																																																																																														push_notification("Skill Learned", skill_database[skill_id]["name"])
																																																																																																																																																																																														return true
																																																																																																																																																																																														
																																																																																																																																																																																														
																																																																																																																																																																																														func can_use_skill(skill_id: String) -> bool:
																																																																																																																																																																																															if not learned_skills.has(skill_id) or not skill_database.has(skill_id):
																																																																																																																																																																																																return false
																																																																																																																																																																																																var skill: Dictionary = skill_database[skill_id]
																																																																																																																																																																																																var st_cost: float = float(skill.get("stamina_cost", 0.0))
																																																																																																																																																																																																var mp_cost: float = float(skill.get("mana_cost", 0.0))
																																																																																																																																																																																																return player_stats.get("stamina", 0.0) >= st_cost and player_stats.get("mana", 0.0) >= mp_cost
																																																																																																																																																																																																
																																																																																																																																																																																																
																																																																																																																																																																																																func use_skill(skill_id: String) -> Dictionary:
																																																																																																																																																																																																	if not can_use_skill(skill_id):
																																																																																																																																																																																																		return {"success": false}
																																																																																																																																																																																																		var skill: Dictionary = skill_database[skill_id]
																																																																																																																																																																																																		consume_stamina(float(skill.get("stamina_cost", 0.0)))
																																																																																																																																																																																																		player_stats["mana"] = maxf(0.0, float(player_stats.get("mana", 0.0)) - float(skill.get("mana_cost", 0.0)))
																																																																																																																																																																																																		var base_dmg: float = float(skill.get("base_damage", 0.0))
																																																																																																																																																																																																		var dmg_result: Dictionary = calculate_attack_damage(base_dmg)
																																																																																																																																																																																																		return {
																																																																																																																																																																																																			"success": true,
																																																																																																																																																																																																			"skill": skill.get("name", ""),
																																																																																																																																																																																																			"damage": dmg_result["damage"],
																																																																																																																																																																																																			"is_crit": dmg_result["is_crit"],
																																																																																																																																																																																																			"damage_type": skill.get("damage_type", DamageType.PHYSICAL)
																																																																																																																																																																																																			}
																																																																																																																																																																																																			
																																																																																																																																																																																																			
																																																																																																																																																																																																			func compute_bezier_point(p0: Vector3, p1: Vector3, p2: Vector3, t: float) -> Vector3:
																																																																																																																																																																																																				var u: float = 1.0 - t
																																																																																																																																																																																																				return (u * u * p0) + (2.0 * u * t * p1) + (t * t * p2)
																																																																																																																																																																																																				
																																																																																																																																																																																																				
																																																																																																																																																																																																				func smooth_damp_scalar(current: float, target: float, speed: float, delta: float) -> float:
																																																																																																																																																																																																					var weight: float = 1.0 - exp(-speed * delta)
																																																																																																																																																																																																					return lerpf(current, target, clampf(weight, 0.0, 1.0))
																																																																																																																																																																																																					
																																																																																																																																																																																																					
																																																																																																																																																																																																					func horizontal_distance(a: Vector3, b: Vector3) -> float:
																																																																																																																																																																																																						var dx: float = b.x - a.x
																																																																																																																																																																																																						var dz: float = b.z - a.z
																																																																																																																																																																																																						return sqrt(dx * dx + dz * dz)
																																																																																																																																																																																																						
																																																																																																																																																																																																						
																																																																																																																																																																																																						func is_in_fov(origin: Vector3, forward: Vector3, target: Vector3, angle_degrees: float) -> bool:
																																																																																																																																																																																																							var to_target: Vector3 = (target - origin).normalized()
																																																																																																																																																																																																							var dot_val: float = forward.normalized().dot(to_target)
																																																																																																																																																																																																							var cos_limit: float = cos(deg_to_rad(angle_degrees * 0.5))
																																																																																																																																																																																																							return dot_val >= cos_limit
																																																																																																																																																																																																							
																																																																																																																																																																																																							
																																																																																																																																																																																																							func generate_patrol_ring(center: Vector3, radius: float, point_count: int) -> Array[Vector3]:
																																																																																																																																																																																																								var points: Array[Vector3] = []
																																																																																																																																																																																																								if point_count <= 0:
																																																																																																																																																																																																									return points
																																																																																																																																																																																																									for i in range(point_count):
																																																																																																																																																																																																										var angle: float = (TAU / float(point_count)) * float(i)
																																																																																																																																																																																																										var x: float = center.x + cos(angle) * radius
																																																																																																																																																																																																										var z: float = center.z + sin(angle) * radius
																																																																																																																																																																																																										points.append(Vector3(x, center.y, z))
																																																																																																																																																																																																										return points
																																																																																																																																																																																																										
																																																																																																																																																																																																										
																																																																																																																																																																																																										func compute_weighted_average(values: Array[float], weights: Array[float]) -> float:
																																																																																																																																																																																																											if values.is_empty() or values.size() != weights.size():
																																																																																																																																																																																																												return 0.0
																																																																																																																																																																																																												var numerator: float = 0.0
																																																																																																																																																																																																												func _initialize_item_database( ) -> void:
																																																																																																																																																																																																													item_database = {
																																																																																																																																																																																																														"herb_green": {
																																																																																																																																																																																																															"name": "Green Herb",
																																																																																																																																																																																																															"type": "consumable",
																																																																																																																																																																																																															"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																															"weight": 0.2,
																																																																																																																																																																																																															"value": 8,
																																																																																																																																																																																																															"heal": 20.0,
																																																																																																																																																																																																															"stackable": true,
																																																																																																																																																																																																															"max_stack": 50
																																																																																																																																																																																																															},
																																																																																																																																																																																																															"potion_health_small": {
																																																																																																																																																																																																																"name": "Small Health Potion",
																																																																																																																																																																																																																"type": "consumable",
																																																																																																																																																																																																																"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																																"weight": 0.4,
																																																																																																																																																																																																																"value": 25,
																																																																																																																																																																																																																"heal": 45.0,
																																																																																																																																																																																																																"stackable": true,
																																																																																																																																																																																																																"max_stack": 20
																																																																																																																																																																																																																},
																																																																																																																																																																																																																"potion_stamina_small": {
																																																																																																																																																																																																																	"name": "Small Stamina Tonic",
																																																																																																																																																																																																																	"type": "consumable",
																																																																																																																																																																																																																	"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																																	"weight": 0.4,
																																																																																																																																																																																																																	"value": 20,
																																																																																																																																																																																																																	"stamina": 50.0,
																																																																																																																																																																																																																	"stackable": true,
																																																																																																																																																																																																																	"max_stack": 20
																																																																																																																																																																																																																	},
																																																																																																																																																																																																																	"sword_iron": {
																																																																																																																																																																																																																		"name": "Iron Shortsword",
																																																																																																																																																																																																																		"type": "weapon",
																																																																																																																																																																																																																		"slot": "main_hand",
																																																																																																																																																																																																																		"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																																		"weight": 3.2,
																																																																																																																																																																																																																		"value": 90,
																																																																																																																																																																																																																		"damage": 14.0,
																																																																																																																																																																																																																		"damage_type": DamageType.PHYSICAL,
																																																																																																																																																																																																																		"stackable": false,
																																																																																																																																																																																																																		"max_stack": 1
																																																																																																																																																																																																																		},
																																																																																																																																																																																																																		"sword_steel": {
																																																																																																																																																																																																																			"name": "Steel Longsword",
																																																																																																																																																																																																																			"type": "weapon",
																																																																																																																																																																																																																			"slot": "main_hand",
																																																																																																																																																																																																																			"rarity": ItemRarity.UNCOMMON,
																																																																																																																																																																																																																			"weight": 4.1,
																																																																																																																																																																																																																			"value": 220,
																																																																																																																																																																																																																			"damage": 24.0,
																																																																																																																																																																																																																			"damage_type": DamageType.PHYSICAL,
																																																																																																																																																																																																																			"stackable": false,
																																																																																																																																																																																																																			"max_stack": 1
																																																																																																																																																																																																																			},
																																																																																																																																																																																																																			"blade_ember": {
																																																																																																																																																																																																																				"name": "Emberforged Blade",
																																																																																																																																																																																																																				"type": "weapon",
																																																																																																																																																																																																																				"slot": "main_hand",
																																																																																																																																																																																																																				"rarity": ItemRarity.RARE,
																																																																																																																																																																																																																				"weight": 4.4,
																																																																																																																																																																																																																				"value": 540,
																																																																																																																																																																																																																				"damage": 38.0,
																																																																																																																																																																																																																				"damage_type": DamageType.FIRE,
																																																																																																																																																																																																																				"stackable": false,
																																																																																																																																																																																																																				"max_stack": 1
																																																																																																																																																																																																																				},
																																																																																																																																																																																																																				"shield_wood": {
																																																																																																																																																																																																																					"name": "Oak Buckler",
																																																																																																																																																																																																																					"type": "armor",
																																																																																																																																																																																																																					"slot": "off_hand",
																																																																																																																																																																																																																					"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																																					"weight": 2.5,
																																																																																																																																																																																																																					"value": 55,
																																																																																																																																																																																																																					"armor": 6.0,
																																																																																																																																																																																																																					"stackable": false,
																																																																																																																																																																																																																					"max_stack": 1
																																																																																																																																																																																																																					},
																																																																																																																																																																																																																					"chest_leather": {
																																																																																																																																																																																																																						"name": "Leather Jerkin",
																																																																																																																																																																																																																						"type": "armor",
																																																																																																																																																																																																																						"slot": "chest",
																																																																																																																																																																																																																						"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																																						"weight": 4.0,
																																																																																																																																																																																																																						"value": 110,
																																																																																																																																																																																																																						"armor": 10.0,
																																																																																																																																																																																																																						"stackable": false,
																																																																																																																																																																																																																						"max_stack": 1
																																																																																																																																																																																																																						},
																																																																																																																																																																																																																						"ring_ember": {
																																																																																																																																																																																																																							"name": "Ring of Cinders",
																																																																																																																																																																																																																							"type": "accessory",
																																																																																																																																																																																																																							"slot": "ring_left",
																																																																																																																																																																																																																							"rarity": ItemRarity.RARE,
																																																																																																																																																																																																																							"weight": 0.1,
																																																																																																																																																																																																																							"value": 310,
																																																																																																																																																																																																																							"magic_resist": 8.0,
																																																																																																																																																																																																																							"stackable": false,
																																																																																																																																																																																																																							"max_stack": 1
																																																																																																																																																																																																																							},
																																																																																																																																																																																																																							"iron_ore": {
																																																																																																																																																																																																																								"name": "Iron Ore",
																																																																																																																																																																																																																								"type": "material",
																																																																																																																																																																																																																								"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																																								"weight": 1.5,
																																																																																																																																																																																																																								"value": 12,
																																																																																																																																																																																																																								"stackable": true,
																																																																																																																																																																																																																								"max_stack": 99
																																																																																																																																																																																																																								},
																																																																																																																																																																																																																								"wood_plank": {
																																																																																																																																																																																																																									"name": "Seasoned Plank",
																																																																																																																																																																																																																									"type": "material",
																																																																																																																																																																																																																									"rarity": ItemRarity.COMMON,
																																																																																																																																																																																																																									"weight": 1.0,
																																																																																																																																																																																																																									"value": 6,
																																																																																																																																																																																																																									"stackable": true,
																																																																																																																																																																																																																									"max_stack": 99
																																																																																																																																																																																																																									},
																																																																																																																																																																																																																									"ember_shard": {
																																																																																																																																																																																																																										"name" "Ember Shard",
																																																																																																																																																																																																																										"type": "material",
																																																																																																																																																																																																																										"rarity": ItemRarity.RARE,
																																																																																																																																																																																																																										"weight": 0.3,
																																																																																																																																																																																																																										"value": 85,
																																																																																																																																																																																																																										"stackable": true,
																																																																																																																																																																																																																										"max_stack": 50
																																																																																																																																																																																																																										},
																																																																																																																																																																																																																										"mist_vial": {
																																																																																																																																																																																																																											"name": "Vial of Fire Mist",
																																																																																																																																																																																																																											"type": "material",
																																																																																																																																																																																																																											"rarity": ItemRarity.EPIC,
																																																																																																																																																																																																																											"weight": 0.5,
																																																																																																																																																																																																																											"value": 190,
																																																																																																																																																																																																																											"stackable": true,
																																																																																																																																																																																																																											"max_stack": 25
																																																																																																																																																																																																																											}
																																																																																																																																																																																																																											}
																																																																																																																																																																																																																											
																																																																																																																																																																																																																											
																																																																																																																																																																																																																											func _initialize_skill_database() -> void:
																																																																																																																																																																																																																												skill_database = {
																																																																																																																																																																																																																													"slash_basic": {
																																																																																																																																																																																																																														"name": "Quick Slash",
																																																																																																																																																																																																																														"stamina_cost": 12.0,
																																																																																																																																																																																																																														"mana_cost": 0.0,
																																																																																																																																																																																																																														"cooldown": 0.6,
																																																																																																																																																																																																																														"base_damage": 16.0,
																																																																																																																																																																																																																														"damage_type": DamageType.PHYSICAL
																																																																																																																																																																																																																														},
																																																																																																																																																																																																																														"heavy_cleave": {
																																																																																																																																																																																																																															"name": "Heavy Cleave",
																																																																																																																																																																																																																															"stamina_cost": 28.0,
																																																																																																																																																																																																																															"mana_cost": 0.0,
																																																																																																																																																																																																																															"cooldown": 1.8,
																																																																																																																																																																																																																															"base_damage": 34.0,
																																																																																																																																																																																																																															"damage_type": DamageType.PHYSICAL
																																																																																																																																																																																																																															},
																																																																																																																																																																																																																															"fire_arc": {
																																																																																																																																																																																																																																"name": "Fire Arc",
																																																																																																																																																																																																																																"stamina_cost": 15.0,
																																																																																																																																																																																																																																"mana_cost": 18.0,
																																																																																																																																																																																																																																"cooldown": 3.5,
																																																																																																																																																																																																																																"base_damage": 42.0,
																																																																																																																																																																																																																																"damage_type": DamageType.FIRE
																																																																																																																																																																																																																																},
																																																																																																																																																																																																																																"mist_dash": {
																																																																																																																																																																																																																																	"name": "Mist Dash",
																																																																																																																																																																																																																																	"stamina_cost": 22.0,
																																																																																																																																																																																																																																	"mana_cost": 10.0,
																																																																																																																																																																																																																																	"cooldown": 2.4,
																																																																																																																																																																																																																																	"base_damage": 0.0,
																																																																																																																																																																																																																																	"damage_type": DamageType.TRUE_DAMAGE
																																																																																																																																																																																																																																	},
																																																																																																																																																																																																																																	"frost_nova": {
																																																																																																																																																																																																																																		"name": "Frost Nova",
																																																																																																																																																																																																																																		"stamina_cost": 10.0,
																																																																																																																																																																																																																																		"mana_cost": 25.0,
																																																																																																																																																																																																																																		"cooldown": 5.0,
																																																																																																																																																																																																																																		"base_damage": 38.0,
																																																																																																																																																																																																																																		"damage_type": DamageType.ICE
																																																																																																																																																																																																																																		},
																																																																																																																																																																																																																																		"iron_guard": {
																																																																																																																																																																																																																																			"name": "Iron Guard",
																																																																																																																																																																																																																																			"stamina_cost": 16.0,
																																																																																																																																																																																																																																			"mana_cost": 0.0,
																																																																																																																																																																																																																																			"cooldown": 4.0,
																																																																																																																																																																																																																																			"base_damage": 0.0,
																																																																																																																																																																																																																																			"damage_type": DamageType.PHYSICAL
																																																																																																																																																																																																																																			}
																																																																																																																																																																																																																																			}
																																																																																																																																																																																																																																			
																																																																																																																																																																																																																																			
																																																																																																																																																																																																																																			func _initialize_loot_tables() -> void:
																																																																																																																																																																																																																																				loot_tables = {
																																																																																																																																																																																																																																					"bandit_common": [
																																																																																																																																																																																																																																						{"item_id": "herb_green", "min": 1, "max": 3, "chance": 0.65},
																																																																																																																																																																																																																																						{"item_id": "potion_health_small", "min": 1, "max": 1, "chance": 0.25},
																																																																																																																																																																																																																																						{"item_id": "sword_iron", "min": 1, "max": 1, "chance": 0.12},
																																																																																																																																																																																																																																						{"item_id": "iron_ore", "min": 1, "max": 2, "chance": 0.35}
																																																																																																																																																																																																																																						],
																																																																																																																																																																																																																																						"ruins_chest": [
																																																																																																																																																																																																																																							{"item_id": "potion_health_small", "min": 1, "max": 3, "chance": 0.8},
																																																																																																																																																																																																																																							{"item_id": "potion_stamina_small", "min": 1, "max": 2, "chance": 0.7},
																																																																																																																																																																																																																																							{"item_id": "ember_shard", "min": 1, "max": 3, "chance": 0.45},
																																																																																																																																																																																																																																							{"item_id": "sword_steel", "min": 1, "max": 1, "chance": 0.22},
																																																																																																																																																																																																																																							{"item_id": "ring_ember", "min": 1, "max": 1, "chance": 0.08}
																																																																																																																																																																																																																																							],
																																																																																																																																																																																																																																							"boss_ash_warden": [
																																																																																																																																																																																																																																								{"item_id": "mist_vial", "min": 2, "max": 4, "chance": 1.0},
																																																																																																																																																																																																																																								{"item_id": "blade_ember", "min": 1, "max": 1, "chance": 0.35},
																																																																																																																																																																																																																																								{"item_id": "ember_shard", "min": 3, "max": 6, "chance": 0.9}
																																																																																																																																																																																																																																								]
																																																																																																																																																																																																																																								}
																																																																																																																																																																																																																																								
																																																																																																																																																																																																																																								
																																																																																																																																																																																																																																								func _initialize_recipes() -> void:
																																																																																																																																																																																																																																									recipe_database = {
																																																																																																																																																																																																																																										"craft_health_potion": {
																																																																																																																																																																																																																																											"result": "potion_health_small",
																																																																																																																																																																																																																																											"amount": 1,
																																																																																																																																																																																																																																											"ingredients": {
																																																																																																																																																																																																																																												"herb_green": 2
																																																																																																																																																																																																																																												}
																																																																																																																																																																																																																																												},
																																																																																																																																																																																																																																												"craft_steel_sword": {
																																																																																																																																																																																																																																													"result": "sword_steel",
																																																																																																																																																																																																																																													"amount": 1,
																																																																																																																																																																																																																																													"ingredients": {
																																																																																																																																																																																																																																														"iron_ore": 6,
																																																																																																																																																																																																																																														"wood_plank": 2
																																																																																																																																																																																																																																														}
																																																																																																																																																																																																																																														},
																																																																																																																																																																																																																																														"craft_ember_blade": {
																																																																																																																																																																																																																																															"result": "blade_ember",
																																																																																																																																																																																																																																															"amount": 1,
																																																																																																																																																																																																																																															"ingredients": {
																																																																																																																																																																																																																																																"sword_steel": 1,
																																																																																																																																																																																																																																																"ember_shard": 4,
																																																																																																																																																																																																																																																"mist_vial": 1
																																																																																																																																																																																																																																																}
																																																																																																																																																																																																																																																}
																																																																																																																																																																																																																																																}
																																																																																																																																																																																																																																																
																																																																																																																																																																																																																																																
																																																																																																																																																																																																																																																func _initialize_default_quests() -> void:
																																																																																																																																																																																																																																																	register_quest("q_first_watch", "First Watch", "Inspect the outer ridge before nightfall.", 150, 40)
																																																																																																																																																																																																																																																	register_quest("q_ember_cache", "The Ember Cache", "Recover three ember shards from the valley ruins.", 320, 120)
																																																																																																																																																																																																																																																	register_quest("q_mist_crossing", "Across the Mist", "Find a safe path through the lower ravine.", 500, 200)
																																																																																																																																																																																																																																																	
																																																																																																																																																																																																																																																	
																																																																																																																																																																																																																																																	func set_entity_state(new_state: EntityState) -> void:
																																																																																																																																																																																																																																																		if current_state == new_state:
																																																																																																																																																																																																																																																			return
																																																																																																																																																																																																																																																			var old_name: String = get_state_name(current_state)
																																																																																																																																																																																																																																																			var new_name: String = get_state_name(new_state)
																																																																																																																																																																																																																																																			previous_state = current_state
																																																																																																																																																																																																																																																			current_state = new_state
																																																																																																																																																																																																																																																			state_changed.emit(old_name, new_name)
																																																																																																																																																																																																																																																			record_telemetry("state_change", {"from": old_name, "to": new_name})
																																																																																																																																																																																																																																																			
																																																																																																																																																																																																																																																			
																																																																																																																																																																																																																																																			func get_state_name(state: EntityState) -> String:
																																																																																																																																																																																																																																																				match state:
																																																																																																																																																																																																																																																					EntityState.IDLE: return "idle"
																																																																																																																																																																																																																																																					EntityState.WALKING: return "walking"
																																																																																																																																																																																																																																																					EntityState.RUNNING: return "running"
																																																																																																																																																																																																																																																					EntityState.SPRINTING: return "sprinting"
																																																																																																																																																																																																																																																					EntityState.JUMPING: return "jumping"
																																																																																																																																																																																																																																																					EntityState.FALLING: return "falling"
																																																																																																																																																																																																																																																					EntityState.CROUCHING: return "crouching"
																																																																																																																																																																																																																																																					EntityState.DODGING: return "dodging"
																																																																																																																																																																																																																																																					EntityState.ATTACKING: return "attacking"
																																																																																																																																																																																																																																																					EntityState.BLOCKING: return "blocking"
																																																																																																																																																																																																																																																					EntityState.STAGGERED: return "staggered"
																																																																																																																																																																																																																																																					EntityState.INTERACTING: return "interacting"
																																																																																																																																																																																																																																																					EntityState.DEAD: return "dead"
																																																																																																																																																																																																																																																					_: return "unknown"
																																																																																																																																																																																																																																																					
																																																																																																																																																																																																																																																					
																																																																																																																																																																																																																																																					func can_transition_to(target_state: EntityState) -> bool:
																																																																																																																																																																																																																																																						if current_state == EntityState.DEAD:
																																																																																																																																																																																																																																																							return false
																																																																																																																																																																																																																																																							if current_state == EntityState.STAGGERED and target_state != EntityState.IDLE and target_state != EntityState.DEAD:
																																																																																																																																																																																																																																																								return false
																																																																																																																																																																																																																																																								if target_state == EntityState.SPRINTING and player_stats.get("stamina", 0.0) <= 5.0:
																																																																																																																																																																																																																																																									return false
																																																																																																																																																																																																																																																									if target_state == EntityState.DODGING and player_stats.get("stamina", 0.0) < 15.0:
																																																																																																																																																																																																																																																										return false
																																																																																																																																																																																																																																																										return true
																																																																																																																																																																																																																																																										
																																																																																																																																																																																																																																																										
																																																																																																																																																																																																																																																										func _update_world_clock(delta: float) -> void:
																																																																																																																																																																																																																																																											game_time_seconds += delta
																																																																																																																																																																																																																																																											var total_day_progress: float = fmod(game_time_seconds, DAY_LENGTH_SECONDS) / DAY_LENGTH_SECONDS
																																																																																																																																																																																																																																																											var computed_day: int = int(game_time_seconds / DAY_LENGTH_SECONDS) + 1
																																																																																																																																																																																																																																																											var total_minutes: int = int(total_day_progress * 1440.0)
																																																																																																																																																																																																																																																											var new_hour: int = int(total_minutes / 60)
																																																																																																																																																																																																																																																											var new_minute: int = total_minutes % 60
																																																																																																																																																																																																																																																											
																																																																																																																																																																																																																																																											if computed_day != current_day:
																																																																																																																																																																																																																																																												current_day = computed_day
																																																																																																																																																																																																																																																												push_notification("New Day", "Day %d has begun." % current_day)
																																																																																																																																																																																																																																																												
																																																																																																																																																																																																																																																												if new_hour != current_hour or new_minute != current_minute:
																																																																																																																																																																																																																																																													current_hour = new_hour
																																																																																																																																																																																																																																																													current_minute = new_minute
																																																																																																																																																																																																																																																													time_of_day_updated.emit(current_hour, current_minute)
																																																																																																																																																																																																																																																													
																																																																																																																																																																																																																																																													
																																																																																																																																																																																																																																																													func get_formatted_time() -> String:
																																																																																																																																																																																																																																																														return "%02d:%02d" % [current_hour, current_minute]
																																																																																																																																																																																																																																																														
																																																																																																																																																																																																																																																														
																																																																																																																																																																																																																																																														func is_nighttime() -> bool:
																																																																																																																																																																																																																																																															return current_hour >= 20 or current_hour < 6
																																																																																																																																																																																																																																																															
																																																																																																																																																																																																																																																															
																																																																																																																																																																																																																																																															func is_dawn() -> bool:
																																																																																																																																																																																																																																																																return current_hour >= 5 and current_hour < 7
																																																																																																																																																																																																																																																																
																																																																																																																																																																																																																																																																
																																																																																																																																																																																																																																																																func is_dusk() -> bool:
																																																																																																																																																																																																																																																																	return current_hour >= 18 and current_hour < 20
																																																																																																																																																																																																																																																																	
																																																																																																																																																																																																																																																																	
																																																																																																																																																																																																																																																																	func set_weather(new_weather: WeatherState, target_intensity: float = 0.5) -> void:
																																																																																																																																																																																																																																																																		current_weather = new_weather
																																																																																																																																																																																																																																																																		weather_intensity = clampf(target_intensity, 0.0, 1.0)
																																																																																																																																																																																																																																																																		var weather_name: String = get_weather_name(new_weather)
																																																																																																																																																																																																																																																																		weather_history.append({
																																																																																																																																																																																																																																																																			"day": current_day,
																																																																																																																																																																																																																																																																			"time": get_formatted_time(),
																																																																																																																																																																																																																																																																			"weather": weather_name,
																																																																																																																																																																																																																																																																			"intensity": weather_intensity
																																																																																																																																																																																																																																																																			})
																																																																																																																																																																																																																																																																			if weather_history.size() > 50:
																																																																																																																																																																																																																																																																				weather_history.pop_front()
																																																																																																																																																																																																																																																																				weather_changed.emit(weather_name, weather_intensity)
																																																																																																																																																																																																																																																																				
																																																																																																																																																																																																																																																																				
																																																																																																																																																																																																																																																																				func get_weather_name(weather: WeatherState) -> String:
																																																																																																																																																																																																																																																																					match weather:
																																																																																																																																																																																																																																																																						WeatherState.CLEAR: return "clear"
																																																																																																																																																																																																																																																																						WeatherState.CLOUDY: return "cloudy"
																																																																																																																																																																																																																																																																						WeatherState.OVERCAST: return "overcast"
																																																																																																																																																																																																																																																																						WeatherState.DRIZZLE: return "drizzle"
																																																																																																																																																																																																																																																																						WeatherState.RAIN: return "rain"
																																																																																																																																																																																																																																																																						WeatherState.STORM: return "storm"
																																																																																																																																																																																																																																																																						WeatherState.FOG: return "fog"
																																																																																																																																																																																																																																																																						WeatherState.SNOW: return "snow"
																																																																																																																																																																																																																																																																						WeatherState.BLIZZARD: return "blizza
																																																																																																																																																																																																																																																																						_: return "clear"
																																																																																																																																																																																																																																																																						
																																																																																																																																																																																																																																																																						
																																																																																																																																																																																																																																																																						func _update_weather_transition(delta: float) -> void:
																																																																																																																																																																																																																																																																							if current_weather == WeatherState.STORM and weather_intensity < 0.9:
																																																																																																																																																																																																																																																																								weather_intensity = minf(1.0, weather_intensity + delta * 0.05)
																																																																																																																																																																																																																																																																								elif current_weather == WeatherState.CLEAR and weather_intensity > 0.0:
																																																																																																																																																																																																																																																																									weather_intensity = maxf(0.0, weather_intensity - delta * 0.08)
																																																																																																																																																																																																																																																																									
																																																																																																																																																																																																																																																																									
																																																																																																																																																																																																																																																																									func roll_random_weather() -> void:
																																																																																																																																																																																																																																																																										var roll: float = _rng.randf()
																																																																																																																																																																																																																																																																										if roll < 0.35:
																																																																																																																																																																																																																																																																											set_weather(WeatherState.CLEAR, 0.0)
																																																																																																																																																																																																																																																																											elif roll < 0.55:
																																																																																																																																																																																																																																																																												set_weather(WeatherState.CLOUDY, 0.3)
																																																																																																																																																																																																																																																																												elif roll < 0.72:
																																																																																																																																																																																																																																																																													set_weather(WeatherState.FOG, _rng.randf_range(0.3, 0.7))
																																																																																																																																																																																																																																																																													elif roll < 0.88:
																																																																																																																																																																																																																																																																														set_weather(WeatherState.RAIN, _rng.randf_range(0.4, 0.85))
																																																																																																																																																																																																																																																																														elif roll < 0.96:
																																																																																																																																																																																																																																																																															set_weather(WeatherState.STORM, _rng.randf_range(0.75, 1.0))
																																																																																																																																																																																																																																																																															else:
																																																																																																																																																																																																																																																																																set_weather(WeatherState.SNOW, _rng.randf_range(0.3, 0.75))
																																																																																																																																																																																																																																																																																
																																																																																																																																																																																																																																																																																
																																																																																																																																																																																																																																																																																func apply_damage_to_player(amount: float, damage_type: DamageType = DamageType.PHYSICAL, source: String = "unknown") -> float:
																																																																																																																																																																																																																																																																																	if current_state == EntityState.DEAD:
																																																																																																																																																																																																																																																																																		return 0.0
																																																																																																																																																																																																																																																																																		
																																																																																																																																																																																																																																																																																		var mitigated: float = calculate_mitigated_damage(amount, damage_type, player_stats.get("armor", 0.0), player_stats.get("magic_resist", 0.0))
																																																																																																																																																																																																																																																																																		var 
