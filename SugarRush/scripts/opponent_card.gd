extends Node2D
class_name OpponentCard

signal damaged
signal dead

var card_is_in_slot 
var card_type
var starting_position
var attack
var health
var current_health
var sugar_cost
var move_lefts
var attack_lefts
var card_ability_script
var bake_count : int
var perfect_bake
var burnt_bake
var damaged_this_turn : bool = false

#func _ready():
	#connect("damaged", on_damaged)
#
#func on_damaged():
	#if card_type == "Unit":
		#if card_ability_script.has_method("trigger_damage"):
			#card_ability_script.rpc("trigger_damage", Autoload.player_id, Autoload.battle_manager, str(self.name))
			
