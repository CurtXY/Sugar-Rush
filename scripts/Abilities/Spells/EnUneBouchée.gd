extends Node

var ability_text = "Infligez 3 dégâts à 1 pâtisserie enemie.
Si celle-ci meurt, le sort se relance sur une pâtisserie adjacente.
"

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var damage = 3
	var count = 1
	var cards_to_highlight = []
	var opponent_card
#	sélection d'un ennemi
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
	battle_manager.damage_card(player_id, str(opponent_card.name), damage)
	battle_manager.rpc("damage_card", player_id, str(opponent_card.name), damage)
	
	if opponent_card.dead:
		print(opponent_card.current_health)
		battle_manager.rpc("crounch", str(opponent_card.name), damage)
