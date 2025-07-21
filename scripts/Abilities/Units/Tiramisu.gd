extends Node

var ability_text = "Lors de l'invocation, infligez 1 dégâts à 1 pâtisserie ennemie."

var bake_ability_text = "Cette carte reçoit 'Dernier souffle : infligez 2 dégâts à 1 cible ennemie.'."

var last_breath_text = "Dernier souffle : infligez 2 dégâts à 1 cible ennemie."

var selection = "Opponent"

var effect_type = "Allies"
var effect_value 

var last_breath : bool = false

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	last_breath = true
	Autoload.UI_selection.text = bake_ability_text
	Autoload.UI_selection.visible = true
	await battle_manager.wait(1.5)
	Autoload.UI_selection.visible = false
	Autoload.UI_selection.text = ""
	
#	créer node extrascript et une fonction lastbreath

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	var damage = 1
	var count = 1
	var cards_to_highlight = []
	Autoload.UI_selection.text = ability_text
	var opponent_card = await battle_manager.card_selection_for_CP(count, battle_manager.opponent_cards_on_field, selection)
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
		#if card_selected:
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

func trigger_last_breath(player_id, battle_manager, owner_card):
	var count = 1
	var cards_to_highlight = []
	var damage = 2
	var opponent_card
	if last_breath == true:
		Autoload.UI_selection.text = last_breath_text
		opponent_card = await battle_manager.card_selection_for_CP(count, battle_manager.opponent_cards_on_field, selection)
	
	#if owner_card is Card:
		#if last_breath == true:
			#for opponent in battle_manager.opponent_cards_on_field:
				#if opponent.card_type == "Unit":
					#cards_to_highlight.append(opponent)
			#if cards_to_highlight.size() == 0:
				#count = 0
			#while count != 0:
				#Autoload.UI_selection.visible = true
				#Autoload.UI_selection.text = Autoload.selection_text_opponent
				#battle_manager.highlight_cards(cards_to_highlight, true)
				#Autoload.input_manager.inputs_disabled = false
				#await battle_manager.card_selection()
				#Autoload.input_manager.inputs_disabled = true
				#var card_selected = Autoload.card_select
				#if card_selected:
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
	
