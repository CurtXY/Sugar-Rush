extends Node

var ability_text = "Réduisez les stats offensives  d’une pâtisserie ennemie à 0."

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var attack_reduc 
	var opponent_card
	var count = 1
	var cards_to_highlight = []
#	sélection d'une carte ennemie
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	if cards_to_highlight.size() == 0:
		count = 0
	while count != 0:
		Autoload.UI_selection.visible = true
		Autoload.UI_selection.text = Autoload.selection_text_opponent
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
			count -= 1
			Autoload.UI_selection.visible = false
			Autoload.UI_selection.text = ""
			opponent_card = card_selected
			attack_reduc = opponent_card.attack
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
#	réduction de son attaque à 0
	if opponent_card:
		battle_manager.card_stat_reduc(player_id, str(opponent_card.name), attack_reduc, 0)
		battle_manager.rpc("card_stat_reduc", player_id, str(opponent_card.name), attack_reduc, 0)
