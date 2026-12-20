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
							
