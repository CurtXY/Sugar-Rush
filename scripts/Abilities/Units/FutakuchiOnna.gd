extends Node

var ability_text = "Effet invocation: -
CP 3: infligez 2 dégâts à tous les ennemis adjacents.
CB 4.
"
var selection = null

var effect_type = "OppAdj"
var effect_value 


@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var damage = 2
	var cards_to_apply = []
	
	for card in effect_value:
		if card.card_type == "Unit":
			cards_to_apply.append(card)
	
	for opponent in cards_to_apply:
		battle_manager.damage_card(player_id, str(opponent.name), damage)
		battle_manager.rpc("damage_card", player_id, str(opponent.name), damage)

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass
