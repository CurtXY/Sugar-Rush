extends Node

var ability_text = "Effet invocation: octroyer +1 / + 0 à 1 pâtisserie alliée (moi compris)
CP 2: octroyez +2 / + 1 à 1 pâtisserie alliée (moi compris).
CB 4.
"
var selection = "ally"

var effect_type = "Ally"
var effect_value

var attack_boost = 1
var health_boost = 0


func trigger_ability(player_id, battle_manager):
	attack_boost += 1
	health_boost += 1
	battle_manager.selection = true
	battle_manager.boost_card(selection, attack_boost, health_boost)


func trigger_summon(player_id, battle_manager):
	battle_manager.selection = true
	
	battle_manager.boost_card(selection, attack_boost, health_boost)

	
	#var allies = []
	#for ally in battle_manager.ally_cards_on_field:
		#if ally.card_type == "Unit":
			#allies.append(ally)
	#
	#battle_manager.highlight_cards(allies, true)
