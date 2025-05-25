extends Node

func trigger_ability(player_id, battle_manager):
	var heal = 2
	print("vamos")
	for ally in battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			battle_manager.heal_card(player_id, str(ally.name), heal)
			battle_manager.rpc("heal_card", player_id, str(ally.name), heal)
	
