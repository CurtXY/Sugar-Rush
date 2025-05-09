extends Node

const DAMAGE = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var allies 
	var opponents 
	var cards_to_destroy = []
	
	if player_id == battle_manager.multiplayer.get_unique_id():
		allies = battle_manager.ally_cards_on_field
		opponents = battle_manager.opponent_cards_on_field
	else:
		allies = battle_manager.opponent_cards_on_field
		opponents = battle_manager.ally_cards_on_field
		
	for card in opponents:
		card.health = max(0, card.health - DAMAGE)
		card.get_node("Health/Label").text = str(card.health)
		if card.health <= 0:
			cards_to_destroy.append(card)
		
	for card in allies :
		card.health = max(0, card.health - DAMAGE)
		card.get_node("Health/Label").text = str(card.health)
		if card.health <= 0:
			cards_to_destroy.append(card)
		
	for card in cards_to_destroy:
		battle_manager.destroy_card(card)
	
	
