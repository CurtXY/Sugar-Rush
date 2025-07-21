extends Node

var ability_text = "Quand un allié reçoit un bonus de stats, cette carte le reçoit aussi."
var bake_ability_text = "Octroyez -1 / -1 aux ennemies adjacents."

var selection = null

var effect_type = "OppAdj"
var effect_value 

var attack_reduc = 1
var health_reduc = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var card_name_array = []
	for card in effect_value:
		card_name_array.append(str(card.name))
	
	battle_manager.reduc_adj_opponents(player_id, card_name_array, attack_reduc, health_reduc)
	battle_manager.rpc("reduc_adj_opponents", player_id, card_name_array, attack_reduc, health_reduc)


@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass

func trigger_perma(player_id, battle_manager, atk_boost, hp_boost):
	battle_manager.card_stat_boost(player_id, "Cupcake", atk_boost, hp_boost)
	battle_manager.rpc("card_stat_boost", player_id, "Cupcake", atk_boost, hp_boost)
