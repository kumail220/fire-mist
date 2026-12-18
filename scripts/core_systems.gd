class_name GameData
extends RefCounted

enum PlayerMode {
	WANDER,
	LANTERN,
	SPIRIT_SENSE,
	}
	
const WORLD_HALF_SIZE: float = 82.0
const TERRAIN_RES: int = 112
const WATER_LEVEL: float = 0.85
const TOTAL_SPARKS: int = 24
const TOTAL_SHRINES: int = 6
const TOTAL_TABLETS: int = 8

const BASE_FOG_DENSITY: float = 0.017
const MIN_FOG_DENSITY: float = 0.0025

const GAME_INTRO_TITLE: String = "FIRE & MIST"
const GAME_INTRO_SUBTITLE: String = "A Twilight Exploration Tale"
const GAME_INTRO_BODY: String = (
	"For generations, the Mist Valley slept beneath a violet twilight veil. "
	+ "As a young Lantern Bearer, you awaken at the edge of the Whispering Meadow "
	+ "with nothing but an ember charm and a flickering spirit flame.\n\n"
	+ "Roam across five forgotten biomes, glide between ancient ruins and floating "
	+ "ember cliffs, gather scattered Fire Sparks, uncover Memory Tablets, and ignite "
	+ "all six Ember Shrines to lift the valley's fog and restore the dawn."
	)
	
const MODE_NAMES: Dictionary = {
	PlayerMode.WANDER: "Wander",
	BASE_FOG_DENSITYPlayerMode.LANTERN: "Fire Lantern",
	BASE_FOG_DENSITYPlayerMode.SPIRIT_SENSE: "Spirit Sense",
		
	}
		
const ZONES: Dictionary = {
	"meadow": {
		"name": "Misty Meadow",
		"color": Color(0.24, 0.50, 0.34),
		"fog": Color(0.47, 0.46, 0.59),
		},
		"grove": {
			"name": "Whispering Sakura Grove",
			"color": Color(0.28, 0.44, 0.38),
			"fog": Color(0.58, 0.44, 0.56),
			},
			"ruins":
			{
				"name": "Sunken Stone Ruins",
				"color": Color(0.36, 0.38, 0.46),
				"fog": Color(0.38, 0.43, 0.57),
				},
				"hollow": {
					"name": "Moonlit Mist Hollow",
					"color": Color(0.20, 0.34, 0.42),
					"fog": Color(0.32, 0.42, 0.56),
					},
					"ridge": {
						"name": "Ember Ridge",
						"color": Color(0.33, 0.21, 0.24),
						"fog": Color(0.55, 0.33, 0.29),
						},
						}
								
const SHRINES: Array = [
	{
		"id": 0,
		"title": "Shrine of First Light",
		"pos": Vector2(-18.0, 12.0),
		"lore": "Wanderers kindled these meadow braziers so travelers could cross the valley before nightfall.",
		},
		{
			"id": 1,
			"title": "Sakura Spirit Altar",
			"pos": Vector2(-38.0, -24.0),
			"lore": "Petals drift endlessly here, preserving the memory of an older spring before the mist rose.",
			},
			{
				"id": 2,
				"title": "Sunken Watchtower Shrine",
				"pos": Vector2(4.0, -44.0),
				"lore": "Built atop flooded flagstones, the watchtower flame once guided caravans through the canyon.",
				},
				{
					"id": 3,
					"title": "Moonlit Basin Hearth",
					"pos": Vector2(-32.0, 36.0),
					"lore": "Reflections in the southern waters whisper of spirits waiting peacefully for sunrise.",
					},
					{
						"id": 4,
						"title": "Skybridge Beacon",
						"pos": Vector2(36.0, -24.0),
						"lore": "Only those who ride the updrafts with a wind glider reach the high stone sanctuaries.",
						},
						{
							"id": 5,
							"title": "Cinder Peak Crown",
							"pos": Vector2(50.0, 14.0),
							"lore": "When all six flames awaken together, the valley remembers the warmth of a golden dawn.",
							},
							]
							
const TABLETS: Array = [
	{
		"id": 0,
		"title": "Stone I: The Bearer's Oath",
		"pos": Vector2(-6.0, 14.0),
		"text": "Hold [2] Fire Lantern to ignite ancient shrines, or [3] Spirit Sense to feel unlit beacons across the fog.",
		{
		"id": 1,
		"title": "Stone II: Wings of Silk",
			"pos": Vector2(-22.0, 24.0),
			"text": "Hold [Space] while falling to open your Wind Glider and cross wide ravines or flooded basins.",
			},
			{
				"id": 2,
				"title": "Stone III: Blossom Sanctuary",
				"pos": Vector2(-32.0, -10.0),
				"text": "Beneath the pink canopies, ancient sakura roots drink clean mist and keep darker wisps at a distance.",
				},
				{
					"id": 3,
					"title": "Stone IV: The Flooded Causeway",
					"pos": Vector2(-4.0, -24.0),
					"text": "Stepping stones still bridge the sunken archways. Dash [F] carefully from pillar to pillar.",
					},
					{
						"id": 4,
						"title": "Stone V: Pulse of Ember",
						"pos": Vector2(16.0, -32.0),
						"text": "When Mist Wisps close in, press [R] in Fire Lantern mode to release a burst of light and stun them.",
						},
						{"id": 5,
						"title": "Stone VI: Moonlit Mirror",
						"pos": Vector2(-24.0, 44.0),
						"text": "Lit shrines restore both warmth and lantern oil to weary explorers standing near their embers.",
						},
						{
							"id": 6,
							"title": "Stone VII: High Obsidian Road",
							"pos": Vector2(30.0, 4.0),
							"text": "The eastern ridge rises sharply toward Cinder Peak. Double-jump [Space x2] onto terraced ledges.",
							},
							{
								"id": 7,
								"title": "Stone VIII: Dawn's Promise",
								"pos": Vector2(46.0, 24.0),
								"text": "Each shrine weakens the valley fog. Six flames united turn endless twilight into clear morning.",
								},
								]
															
								const SPARK_SPOTS: Array = [
									Vector2(-8.0, 18.0),
									Vector2(-24.0, 22.0),
									Vector2(-34.0, 8.0),
									Vector2(-48.0, -10.0),
									Vector2(-28.0, -16.0),
									Vector2(-44.0, -36.0),
									Vector2(-18.0, -34.0),
									Vector2(-4.0, -28.0),
									Vector2(14.0, -48.0),
									Vector2(26.0, -28.0),
									Vector2(34.0, -10.0),
									Vector2(52.0, -16.0),
									Vector2(54.0, 16.0),
									Vector2(38.0, 30.0),
									Vector2(20.0, 36.0),
									Vector2(2.0, 28.0),
									Vector2(12.0, 4.0),
									Vector2(-14.0, -4.0),
									Vector2(-20.0, 40.0),
									Vector2(-40.0, 32.0),
									Vector2(-48.0, 18.0),
									Vector2(24.0, -44.0),
									Vector2(44.0, -36.0),
									Vector2(42.0, 28.0),
									]
																
const WISP_ROUTES: Array = [
	[Vector2(-28.0, -1), Vector2(-12.0, -22.0)],
	[Vector2(-4.0, -36.0), Vector2(16.0, -34.0)],
	[Vector2(24.0, -14.0), Vector2(38.0, 4.0)],
	[Vector2(28.0, 18.0), Vector2(46.0, 22.0)],
	[Vector2(-30.0, 16.0), Vector2(-16.0, 28.0)],
	[Vector2(-36.0, 34.0), Vector2(-20.0, 48.0)],
	[Vector2(32.0, -34.0), Vector2(46.0, -24.0)],
	]
																	
																	
static func register_inputs() -> void:
	var bindings: Dictionary = {
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_SPACE],
		"sprint": [KEY_SHIFT],
		"dash": [KEY_F],
		"switch_view": [KEY_V],
		"switch_mode": [KEY_Q],
		"interact": [KEY_E],
		"pulse": [KEY_R],
		"pause_menu": [KEY_TAB, KEY_P],
		"mode_1": [KEY_1],
		"mode_2": [KEY_2],
		"mode_3": [KEY_3],
		}
																			
	for action_name in bindings:
	if InputMap.has_action(action_name):
	continue
	InputMap.add_action(action_name)
for key in bindings[action_name]:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(action_name, ev)
						
						
	static func get_zone_id(world_pos: Vector3) -> String:
		if world_pos.x >= 24.0:
			return "ridge"
			if world_pos.z <= -18.0 and world_pos.x >= -14.0:
				return "ruins"
				if world_pos.x <= -14.0 and world_pos.z <= -6.0:
					return "grove"
					if world_pos.x <= -12.0 and world_pos.z >= 24.0:
						return "hollow"
						return "meadow"
											
											
static func get_zone_name(zone_id: String) -> String:
	if ZONES.has(zone_id):
		return ZONES[zone_id]["name"]
		return "Mist Valley"
													
													
		static func get_height(wx: float, wz: float) -> float:
			var h: float = 2.25
			h += sin(wx * 0.062) * cos(wz * 0.062) * 2.5
			h += sin(wx * 0.13 + 1.1) *0.85 + cos(wz * 0.12 - 0.6) * 0.85
			h += sin((wx + wz) * 0.21) * 0.32
			
			# Central mist lake depression
			var lake_dist: float = Vector2(wx + 2.0, wz - 2.0).length()
			h -= exp(-(lake_dist * lake_dist) / 280.0) * 3.15
			
			# Southern Moonlit Hollow pool
			var south_dist: float = Vector2(wx + 28.0, wz - 38.0).length()
			h -= exp(-(south_dist * south_dist) / 180.0) * 2.1
			
			# Eastern Ember Ridge climb
			if wx > 18.0:
				var ridge_t: float = clampf((wx - 18.0) / 38.0, 0.0, 1.0)
				h += ridge_t * ridge_t * 7.0
				
				# Soft anime plateau terracing
				var terrace: float = floorf(h * 1.15) / 1.15
				h = lerpf(h, terrace, 0.36)
				
				# Valley rim wall
				var edge_dist: float = maxf(absf(wx), absf(wz))
				if edge_dist > WORLD_HALF_SIZE - 10.0:
					var rim_t: float = clampf((edge_dist - (WORLD_HALF_SIZE - 10.0)) / 10.0, 0.0, 1.0)
					h += rim_t * 8.5
					
					return maxf(-0.9, h)
					
					
					static func get_surface_normal(wx: float, wz: float) -> Vector3:
						var eps: float = 0.75
						var h_l: float = get_height(wx - eps, wz)
						var h_r: float = get_height(wx + eps, wz)
						var h_d: float = get_height(wx, wz - eps)
						var h_u: float = get_height(wx, wz + eps)
						return Vector3(h_l - h_r, 2.0 * eps, h_d - h_u).normalized()
						
						
						static func get_biome_color(wx: float, wz: float, height: float, slope_y: float) -> Color:
							var zone_id: String = get_zone_id(Vector3(wx, height, wz))
							var base_col: Color = ZONES[zone_id]["color"]
							
							if height < WATER_LEVEL + 0.36:
								return Color(0.54, 0.49, 0.41)
								
								if slope_y < 0.80:
									var cliff := Color(0.30, 0.31, 0.37)
									if zone_id == "ridge":
										cliff = Color(0.24, 0.16, 0.18)
										elif zone_id == "hollow":
											cliff = Color(0.24, 0.30, 0.38)
											return cliff
											
											var peak_t: float = clampf((height - 5.2) / 5.5, 0.0, 1.0)
											return base_col.lerp(Color(0.54, 0.43, 0.40), peak_t * 0.45)
											
											
											class AudioSynth extends Node:
												const MIX_RATE: int = 22050
												const POOL_SIZE: int = 10
												
												var _players: Array[AudioStreamPlayer] = []
												var _pool_idx: int = 0
												var _streams: Dictionary = {}
												
												func _ready() -> void:
													for i in range(POOL_SIZE):
														var p := AudioStreamPlayer.new()
														p.volume_db = -8.0
														add_child(p)
														_players.append(p)
														
														_streams["spark"] = _build_chime([660.0, 880.0, 1320.0], 0.28, 0.38)
														_streams["tablet"] = _build_chime([440.0, 554.37, 659.25], 0.42, 0.34)
														_streams["shrine"] = _build_chime([220.0, 330.0, 440.0, 660.0], 0.95, 0.42)
														_streams["jump"] = _build_sweep(210.0, 430.0, 0.16, 0.26)
														_streams["double_jump"] = _build_sweep(340.0, 660.0, 0.17, 0.28)
														_streams["glide"] = _build_noise_whoosh(0.22, 0.20)
														_streams["dash"] = _build_noise_whoosh(0.25, 0.32)
														_streams["mode"] = _build_sweep(520.0, 690.0, 0.11, 0.22)
														_streams["pulse"] = _build_sweep(780.0, 240.0, 0.38, 0.36)
														_streams["hurt"] = _build_sweep(160.0, 72.0, 0.26, 0.36)
														_streams["victory"] = _build_fanfare()
														
														func play(sound_name: String, pitch_jitter: float = 0.04) -> void:
															if not _streams.has(sound_name) or _players.is_empty():
																return
																var p: AudioStreamPlayer = _players[_pool_idx]
																_pool_idx = (_pool_idx + 1) % _players.size()
																p.stream = _streams[sound_name]
																p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
																p.play()
																
																func _pack_samples(samples: PackedFloat32Array) -> AudioStreamWAV:
																	var count: int = samples.size()
																	var bytes := PackedByteArray()
																	bytes.resize(count * 2)
																	for i in range(count):
																		var s: float = clampf(samples[i], -1.0, 1.0)
																		bytes.encode_s16(i * 2, int(s * 32767.0))
																		
																		var wav := AudioStreamWAV.new()
																		wav.format = AudioStreamWAV.FORMAT_16_BITS
																		wav.mix_rate = MIX_RATE
																		wav.stereo = false
																		wav.data = bytes
																		return wav
																		
																		func _build_chime(freqs: Array, duration: float, amp: float) -> AudioStreamWAV:
																			var total: int = int(duration * MIX_RATE)
																			var samples := PackedFloat32Array()
																			samples.resize(total)
																			
																			for i in range(total):
																				var t: float = float(i) / float(MIX_RATE)
																				var env: float = minf(t / 0.015, 1.0) * exp(-t * (4.2 / duration))
																				var val: float = 0.0
																				for f_idx in range(freqs.size()):
																					var freq: float = freqs[f_idx]
																					var weight: float = 1.0 / float(f_idx + 1)
																					val += sin(TAU * freq * t) * weight
																					samples[i] = (val / maxf(1.0, float(freqs.size()) * 0.65)) * env * amp
																					
																					return _pack_samples(samples)
																					
																					func _build_sweep(f_start: float, f_end: float, duration: float, amp: float) -> AudioStreamWAV:
																						var total: int = int(duration * MIX_RATE)
																						var samples := PackedFloat32Array()
																						samples.resize(total)
																						var phase: float = 0.0
																						
																						for i in range(total):
																							var frac: float = float(i) / float(max(1, total - 1))
																							var freq: float = lerpf(f_start, f_end, frac)
																							phase += TAU * freq / float(MIX_RATE)
																							var env: float = minf(frac / 0.08, 1.0) * (1.0 - frac)
																							samples[i] = sin(phase) * env * amp
																							
																							return _pack_samples(samples)
																							
																							func _build_noise_whoosh(duration: float, amp: float) -> AudioStreamWAV:
																								var total: int = int(duration * MIX_RATE)
																								var samples := PackedFloat32Array()
																								samples.resize(total)
																								var lp: float = 0.0
																								
																								for i in range(total):
																									var frac: float = float(i) / float(max(1, total - 1))
																									var white: float = randf_range(-1.0, 1.0)
																									lp = lerpf(lp, white, 0.25)
																									var env: float = sin(PI * frac) * (1.0 - frac * 0.35)
																									samples[i] = lp * env * amp
																									
																									return _pack_samples(samples)
																									
																									func _build_fanfare() -> AudioStreamWAV:
																										var notes: Array = [523.25, 659.25, 783.99, 1046.5]
																										var note_dur: float = 0.22
																										var total: int = int(note_dur * notes.size() * MIX_RATE)
																										var samples := PackedFloat32Array()
																										samples.resize(total)
																										
																										for i in range(total):
																											var t: float = float(i) / float(MIX_RATE)
																											var note_idx: int = mini(int(t / note_dur), notes.size() - 1)
																											
																											var local_t: float = t - float(note_idx) * note_dur
																											var freq: float = notes[note_idx]
																											var env: float = minf(local_t / 0.015, 1.0) * exp(-local_t * 5.0)
																											var tone: float = sin(ewTwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwaA65u * FREQ * LOCAL_T) * 0.7RN _PACK_SAMPLES(SAMPLES)
																											
																											
																											CLASS sAVEmANAGER EXTENDS rEFcOUNTED:
																												CONST save_path: sTRING = "USER://FIRE_MIST_SAVE.JSON"
																												
																												STATIC FUNC HAS_SAVE() -> BOOL:
																													RETURN fILEaCCESS.FILE_EXISTS(save_path)
																													
																													STATIC FUNC SAVE_GAME(STATE: dICTIONARY) -> BOOL:
																														VAR FILE := fILEaCCESS.OPEN(save_path, fILEaCCESS.write)
																														IF FILE == NULL:
																															RETURN FALSE
																															FILE.STORE_STRING(json.STRINGIFY(STATE, "\T"))
																															RETURN TRUE
																															
																															STATIC FUNC LOAD_GAME() -> dICTIONARY:
																																IF NOT HAS_SAVE():
																																	RETURN {}
																																	VAR FILE := fILEaCCESS.OPEN(save_path, fILEaCCESS.read)
																																	IF FILE == NULL:
																																		RETURN {}
																																		VAR PARSED: vARIANT = json.PARSE_STRING(FILE.GET_AS_TEXT())
																																		IF PARSED IS dICTIONARY:
																																			RETURN PARSED
																																			RETURN {}
																																			
																																			STATIC FUNC CLEAR_SAVE() -> VOID:
																																				IF HAS_SAVE():
																																					dIRaCCESS.REMOVE_ABSOLUTE(pROJECTsETTINGS.GLOBALIZE_PATH(save_path))
:
