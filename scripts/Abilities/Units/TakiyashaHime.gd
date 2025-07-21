extends Node

var ability_text = "Quand je subis des dégâts lors d'une attaque, infligez 2 dégâts à mon assaillant."
var bake_ability_text = "Infligez 1 dégâts aux pâtisseries ennemies adjacentes."

var selection = null

var effect_type = "OppAdj"
var effect_value 

var attack_reduc = 1
var health_reduc = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var damage = 1
	var cards_to_apply = []
	
	for opponent in effect_value:
		if opponent.card_type == "Unit":
			cards_to_apply.append(opponent)
	
	for opponent in cards_to_apply:
		battle_manager.damage_card(player_id, str(opponent.name), damage)
		battle_manager.rpc("damage_card", player_id, str(opponent.name), damage)

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass

func trigger_damage_from_attack(player_id, battle_manager, card, attacker):
	var damage = 2
	
	battle_manager.damage_card(player_id, str(attacker.name), damage)
	battle_manager.rpc("damage_card", player_id, str(attacker.name), damage)
