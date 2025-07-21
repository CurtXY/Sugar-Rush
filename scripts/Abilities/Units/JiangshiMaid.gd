extends Node

var ability_text = "Lors de l'invocation, infligez 1 dégâts aux pâtisseries ennemies adjacentes."
var bake_ability_text = "Cette carte reçoit 'Dernier souffle : inflige 2 dégâts à 1 cible ennemie.'."

var selection = "ally"

var effect_type = "OppAdj"
var effect_value

var attack_boost = 1
var health_boost = 0

var last_breath = false

var damage = 1

func trigger_ability(player_id, battle_manager):
	last_breath = true


func trigger_summon(player_id, battle_manager):
	var cards_to_apply = []
	
	for card in effect_value:
		if card.card_type == "Unit":
			cards_to_apply.append(card)
	
	for opponent in cards_to_apply:
		battle_manager.damage_card(player_id, str(opponent.name), damage)
		battle_manager.rpc("damage_card", player_id, str(opponent.name), damage)

func trigger_last_breath(player_id, battle_manager, owner_card):
	var count = 1
	var cards_to_highlight = []
	damage = 2
	var opponent_card
	
	if owner_card is Card:
		if last_breath == true:
			for opponent in battle_manager.opponent_cards_on_field:
				if opponent.card_type == "Unit":
					cards_to_highlight.append(opponent)
			if cards_to_highlight.size() == 0:
				count = 0
			while count != 0:
				Autoload.UI_selection.visible = true
				Autoload.UI_selection.text = Autoload.selection_text_opponent
				battle_manager.highlight_cards(cards_to_highlight, true)
				Autoload.input_manager.inputs_disabled = false
				await battle_manager.card_selection()
				Autoload.input_manager.inputs_disabled = true
				var card_selected = Autoload.card_select
				if card_selected:
					if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
						count -= 1
						Autoload.UI_selection.visible = false
						Autoload.UI_selection.text = ""
						opponent_card = card_selected
						battle_manager.highlight_cards(cards_to_highlight, false)
						cards_to_highlight.clear()
		#	infliger dégat à l'ennemi
			
			if opponent_card:
				battle_manager.damage_card(player_id, str(opponent_card.name), damage)
				battle_manager.rpc("damage_card", player_id, str(opponent_card.name), damage)
