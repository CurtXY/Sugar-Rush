extends Node

var ability_text = "Infligez 2 dégâts à 1 pâtisserie alliée pour en infligez 4 à 1 pâtisserie ennemie.
"

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var ally_damage = 2
	var opp_damage = 4
	var count = 1
	var cards_to_highlight = []
	var opponent_card
	var ally_card
#	sélection d'un ennemi
	for ally in battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			cards_to_highlight.append(ally)
	if cards_to_highlight.size() == 0:
		return
	while count != 0:
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.ally_cards_on_field:
			count -= 1
			ally_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
	count += 1
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	if cards_to_highlight.size() == 0:
		return
	while count != 0:
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
			count -= 1
			opponent_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
#	infliger dégat à l'ennemi
	battle_manager.damage_card(player_id, str(ally_card.name), ally_damage, true)
	battle_manager.rpc("damage_card", player_id, str(ally_card.name), ally_damage, true)
	battle_manager.wait(0.5)
	battle_manager.damage_card(player_id, str(opponent_card.name), opp_damage)
	battle_manager.rpc("damage_card", player_id, str(opponent_card.name), opp_damage)
