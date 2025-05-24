extends Node

var ability_text = "1 pâtisserie alliée frappe 1 pâtisserie ennemie adjacente (attaque gratuite). Si elle tue, soignez-la entièrement.
"

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var count = 1
	var cards_to_highlight = []
	var ally_card
	var opponent_card
	
#	sélection d'un allié
	for ally in battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			cards_to_highlight.append(ally)
	while count != 0:
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.ally_cards_on_field:
			count -= 1
			ally_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
#	sélection d'un ennemi
	count = 1
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	while count != 0:
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
			count -= 1
			opponent_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
#	frappe de l'allié sur l'ennemi (attaque gratuite)
	battle_manager.card_attack(player_id, str(ally_card.name), str(opponent_card.name))
	battle_manager.rpc("card_attack", player_id, str(ally_card.name), str(opponent_card.name))
	ally_card.attack_lefts += 1
#	si mort, soin full health

	if ally_card.kill:
		await battle_manager.wait(1)
		
		battle_manager.heal_card(player_id, str(ally_card.name), ally_card.health)
		battle_manager.rpc("heal_card", player_id, str(ally_card.name), ally_card.health)
		#ally_card.current_health = ally_card.health
		#ally_card.get_node("Health/Label").text = str(ally_card.current_health)
