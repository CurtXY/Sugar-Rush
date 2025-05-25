extends Node2D
class_name OpponentCard

signal damaged
signal dead

var im_an_opps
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

func _ready():
	connect("dead", on_death)
#
func on_death():
	if card_type == "Unit":
		if has_node("CoeurFondant"):
			get_node("CoeurFondant").trigger_ability(Autoload.player_id, Autoload.battle_manager)
			
