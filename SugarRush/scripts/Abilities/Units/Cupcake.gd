extends Node

var ability_text = "Effet invocation: quand un allié reçoit un bonus de stat, moi aussi.
CP 2: octroyez -1 / -1 aux ennemies adjacents.
CB 4.
"
var selection = "ally"
var selection_2 = "ally"

var effect_type = "OppAdj"
var effect_value 

var attack_reduc = 1
var health_reduc = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	battle_manager.reduc_adj_opponents()
	
	for foe in effect_value:
		if foe.card_type == "Unit":
			foe.attack -= attack_reduc
			foe.get_node("Attack/Label").text = str(foe.attack)
			foe.health -= health_reduc
			if foe.health <= 0 :
				battle_manager.destroy_card(player_id, str(foe.name), false)
			else:
				foe.get_node("Health/Label").text = str(foe.health)

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass
	#battle_manager.selection = true
	#print("sélectionne un allié")
	#battle_manager.boost_card(selection, attack_boost, health_boost)

	
	#var allies = []
	#for ally in battle_manager.ally_cards_on_field:
		#if ally.card_type == "Unit":
			#allies.append(ally)
	#
	#battle_manager.highlight_cards(allies, true)
