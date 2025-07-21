extends Node

var ability_text = "Infligez 3 dégâts à 1 pâtisserie enemie.
Si celle-ci meurt, le sort se relance sur une pâtisserie adjacente.
"

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var damage = 3
	var count = 1
	var cards_to_highlight = []
	var opponent_card = await battle_manager.card_selection_for_ability(1, battle_manager.opponent_cards_on_field, false)
	if !opponent_card:
		return
#	sélection d'un ennemi
	#for opponent in battle_manager.opponent_cards_on_field:
		#if opponent.card_type == "Unit":
			#cards_to_highlight.append(opponent)
	#if cards_to_highlight.size() == 0:
		#count = 0
	#while count != 0:
		#Autoload.UI_selection.visible = true
		#Autoload.UI_selection.text = Autoload.selection_text_opponent
		#battle_manager.highlight_cards(cards_to_highlight, true)
		#await battle_manager.card_selection()
		#var card_selected = Autoload.card_select
		#if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
			#count -= 1
			#Autoload.UI_selection.visible = false
			#Autoload.UI_selection.text = ""
			#opponent_card = card_selected
			#battle_manager.highlight_cards(cards_to_highlight, false)
			#cards_to_highlight.clear()
#	infliger dégat à l'ennemi
	if opponent_card:
		battle_manager.damage_card(player_id, str(opponent_card.name), damage)
		battle_manager.rpc("damage_card", player_id, str(opponent_card.name), damage)
	
		if opponent_card.dead:
			print(opponent_card.current_health)
			battle_manager.rpc("crounch", str(opponent_card.name), damage)
	
		battle_manager.spell_played(player_id, str(battle_manager.spell_being_played.name))
		battle_manager.rpc("spell_played", player_id, str(battle_manager.spell_being_played.name))
