extends Node

var ability_text = "Effet invocation: que je subis des dégâts, rendez 1 pv aux pâtisseries alliées adjacentes.
CP 2: octroyez -1 / - 0 à 2 pâtisseries ennemies.
CB 4.
"
var selection = null

var effect_type = "Allies"
var effect_value 

var evolve : bool = false

var heal = 1


@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	pass

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass

@rpc("any_peer")
func trigger_damage(player_id, battle_manager, card):
	for ally in card.ally_cards_adjacent:
		battle_manager.heal_card(player_id, str(ally.name), heal)
		battle_manager.rpc("heal_card", player_id, str(ally.name), heal)
