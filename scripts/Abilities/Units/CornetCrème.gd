extends Node

var ability_text = "Quand je tue une unité, octroyez +1 / +0 à toutes les pâtisseries alliées."
var bake_ability_text = "Quand je tue une unité adverse, soignez tous les alliés blessés de 1."

var selection = null

var effect_type = "Allies"
var effect_value 

var evolve : bool = false

var heal = 1
var attack_boost = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	evolve = true

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass

func trigger_kill(player_id, battle_manager):
	if evolve:
		battle_manager.heal_allies(player_id, heal)
		battle_manager.rpc("heal_allies", player_id, heal)
	
	var name_array = []
	for card in effect_value:
		name_array.append(str(card.name))
	for card_name in name_array:
		battle_manager.card_stat_boost(player_id, card_name, attack_boost, 0)
		battle_manager.rpc("card_stat_boost", player_id, card_name, attack_boost, 0)
