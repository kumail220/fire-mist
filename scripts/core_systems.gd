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
										
