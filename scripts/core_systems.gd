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
									"text": "Hold [2] Fire Lantern to ignite ancient shrines, or [3] Spirit Sense to feel unlit beacons across the fog."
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
												"text": "Stepping stones 
