extends Node

var ability_text = "Si cette carte a subi des dégâts pendant le tour, soignez 1 PV à toutes les unités alliées blessées."
var bake_ability_text = "Octroyez moi +3 / +0."

var selection = "self"

var effect_type = "Self"
var effect_value 

var attack_boost = 3
var health_boost = 0
var heal = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	battle_manager.card_stat_boost(player_id, str(effect_value.name), attack_boost, health_boost)
	battle_manager.rpc("card_stat_boost", player_id, str(effect_value.name), attack_boost, health_boost)


@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass

func trigger_endturn(player_id, battle_manager, card):
	if card.damaged_this_turn:
		print("triggered")
		battle_manager.heal_allies(player_id, heal)
		battle_manager.rpc("heal_allies", player_id, heal)
