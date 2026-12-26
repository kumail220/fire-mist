# Fire & Mist

Fire & Mist is a 3D exploration game built in Godot 4.8 (Forward+). You play as a Lantern Bearer waking up in a mist-covered valley with an ember charm, a Wind Glider, and a small spirit flame.

The goal is to explore the five regions of the valley, track down Fire Sparks and Memory Tablets, and light all six Ember Shrines. Every shrine you ignite pushes back the fog, brightens the world, and shifts the sky from twilight toward morning.

- **Engine:** Godot 4.8 (Forward+ / Jolt Physics)
- **Platform:** Windows PC
- **Genre:** 3D Exploration / Adventure
- **Made by:** K

## Features

- Five distinct biomes with procedural terrain, swaying trees, animated water, stone ruins, and floating sky platforms.
- Six Ember Shrines to find and ignite, changing the valley lighting and fog in real time.
- 24 Fire Sparks and 8 readable Memory Tablets stored in an in-game Lore Journal.
- Three switchable lantern modes with different traversal and combat perks.
- Full movement kit: swimming, sprinting, double-jumping, flame dashing, and gliding.
- Patrolling Mist Wisps that chase you if you get too close unless countered.
- JSON save/load system so you can continue a run later.

## Running the Game

1. Open **Godot 4.8**.
2. Click **Import** in the Project Manager and select `project.godot` in this folder.
3. Open `world.tscn` and press `F5` (or hit Play).

## Controls

### Movement & Camera
| Key                    | Action                                        |
| ---------------------- | --------------------------------------------- |
| `W A S D` / Arrow keys | Move / Swim                                   |
| `Shift`                | Sprint                                        |
| `Space`                | Jump / Double jump                            |
| Hold `Space` (in air)  | Open Wind Glider                              |
| `F`                    | Flame Dash forward                            |
| `Mouse`                | Look around                                   |
| `Scroll Wheel`         | Zoom in / out (3rd-person)                    |
| `V`                    | Switch between 3rd-person and 1st-person view |
| `Esc`                  | Lock / unlock mouse cursor                    |

### Lantern & Menus

| Key             | Action                                  |
| --------------- | --------------------------------------- |
| `Q`             | Cycle lantern modes                     |
| `1` / `2` / `3` | Pick a specific lantern mode            |
| `E`             | Ignite shrine / Read Memory Tablet      |
| `R`             | Lantern Pulse (stuns nearby Mist Wisps) |
| `Tab` / `P`     | Pause menu / Valley Lore Journal        |

## Lantern Modes

Each lantern mode trades off speed, visibility, and fuel:
	
	### 1. Wander Mode (`1`)
	
	Best for general travel. Your lantern drops to a calm blue glow, sprint speed and stamina recovery go up, and your lantern fuel slowly recharges over time.
	
	### 2. Fire Lantern Mode (`2`)
	
	Switches to a bright amber flame that cuts through heavy fog, warms you up, and slows down chasing Mist Wisps. You need Fire Lantern active to ignite shrines (`E`) and fire a Lantern Pulse (`R`), though it drains fuel while on.
	
	### 3. Spirit Sense Mode (`3`)
	
	Turns your flame violet and gives a slight jump boost. It also reveals uncollected Fire Sparks on your radar and shows the distance and compass direction to the nearest unlit shrine.
	
	## Biomes of the Valley
	
	| Biome                    | What's There                                                                                                             |
	| ------------------------ | ------------------------------------------------------------------------------------------------------------------------ |
	| Misty Meadow             | The central starting highland around Mist Lake, crossed by stone stepping paths and lantern posts.                       |
	| Whispering Sakura Grove  | Northwest grove marked by crimson Torii gates, cherry blossom trees, and drifting petals around the Sakura Spirit Altar. |
	| Sunken Stone Ruins       | Northern valley filled with weathered stone arches, pillars, and flooded causeways.                                      |
	| Moonlit Mist Hollow      | Quiet southwest pools and misty shores leading to the Moonlit Basin Hearth.                                              |
	| Ember Ridge & Skybridges | Steep eastern slopes with glowing obsidian spires, rising ash, and floating sky platforms leading to Cinder Peak.        |
	
	## Survival & Mist Wisps
	
	Keep an eye on three bars while exploring:
		
		- **Warmth:** Drops when Mist Wisps hit you. If it hits zero, you respawn back in the meadow.
		- **Lantern Fuel:** Spent by Fire Lantern Mode and Lantern Pulse (`R`). Collecting Fire Sparks and lighting shrines tops your fuel back up.
		- **Stamina:** Used for sprinting, Flame Dash (`F`), and keeping the Wind Glider open. Recovers automatically when you ease off.
		
		Seven Mist Wisps patrol the ruins, hollow, and eastern ridge. If you get too close, they lock on and chase you. Switching to Fire Lantern (`2`) slows them down, and pressing `R` fires a pulse that stuns nearby wisps for a few seconds. Standing near a lit shrine also refills Warmth and fuel.
		
		## HUD & Radar
		
		The top-left panel tracks your Warmth, Lantern Fuel, and Stamina bars alongside your current zone, Spark/Shrine/Tablet counts, and play timer. A compass sits at the top center, and a live radar sits in the top-right:
			
			- White arrow - Your position and facing direction
			- Blue dot - Unlit shrine
			- Orange dot - Lit shrine
			- Purple dot - Mist Wisp
			- Gold dot - Fire Spark (shown while using Spirit Sense)
			
			## Saving & Graphics Settings
			
			From the title screen you can start a **New Journey** or click **Continue Saved** to load your last run. Pressing `Tab` or `P` opens the pause menu, where you can:
				
				- Read unlocked Shrine and Memory Tablet entries in the **Valley Lore Journal**.
				- Save your progress (`user://fire_mist_save.json`).
				- Reset and start a fresh run.
				- Switch between **High** graphics (Volumetric Fog, SSAO, SSIL, shadows) and **Performance** mode (also on the intro screen).
				
				---
				
				Made by K using Godot 4.8.