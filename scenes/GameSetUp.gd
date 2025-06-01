extends Node2D

signal host_drew
signal client_drew

const STARTING_SUGAR = 1

var card_database_ref = preload("res://scripts/CardDatabase.gd").new()

func host_set_up():
	Autoload.player_id = multiplayer.get_unique_id()
	Autoload.battle_manager = $BattleManager
	Autoload.opponent_scene = get_parent().get_node("OpponentScene")
	Autoload.UI_selection = $CanvasLayer/Selection
	Autoload.input_manager = $InputManager
	Autoload.card_manager = $CardManager
	Autoload.leader_name = card_database_ref.host_leader
	$Deck.player_deck = card_database_ref.host_deck
	
	$CanvasLayer/MyLabel.text = Autoload.host_name
	$CanvasLayer/OppLabel.text = Autoload.client_name
	
	$SugarCount.text = str(STARTING_SUGAR)
	$BattleManager.current_sugar = STARTING_SUGAR
	$BattleManager.opponent_sugar = STARTING_SUGAR
	
	get_parent().get_node("OpponentScene/OpponentDeck").deck_size = 30
	get_parent().get_node("OpponentScene/OpponentDeck/DeckCount").text = str(30)
	
	await $Deck.draw_initial_hand()
	
	$InputManager.inputs_disabled = true
	
	emit_signal("host_drew")

func client_set_up():
	Autoload.player_id = multiplayer.get_unique_id()
	Autoload.battle_manager = $BattleManager
	Autoload.opponent_scene = get_parent().get_node("OpponentScene")
	Autoload.UI_selection = $CanvasLayer/Selection
	Autoload.input_manager = $InputManager
	Autoload.card_manager = $CardManager
	Autoload.leader_name = card_database_ref.client_leader
	$Deck.player_deck = card_database_ref.client_deck
	
	$CanvasLayer/MyLabel.text = Autoload.client_name
	$CanvasLayer/OppLabel.text = Autoload.host_name
	
	$SugarCount.text = str(STARTING_SUGAR)
	$BattleManager.current_sugar = STARTING_SUGAR
	$BattleManager.opponent_sugar = STARTING_SUGAR
	
	get_parent().get_node("OpponentScene/OpponentDeck").deck_size = 30
	get_parent().get_node("OpponentScene/OpponentDeck/DeckCount").text = str(30)
	
	$Deck.draw_initial_hand()
	
	$InputManager.inputs_disabled = true
	
	emit_signal("client_drew")
	
