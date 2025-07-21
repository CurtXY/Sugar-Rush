extends Node2D

signal host_drew
signal client_drew
signal opponent_name_received

const STARTING_SUGAR = 1

var card_database_ref = preload("res://scripts/CardDatabase.gd").new()

func _ready():
	connect("opponent_name_received", opponent_scene_update)
	
func host_set_up():
	Autoload.player_id = multiplayer.get_unique_id()
	Autoload.battle_manager = $BattleManager
	Autoload.opponent_scene = get_parent().get_node("OpponentScene")
	Autoload.UI_selection = $CanvasLayer/Selection
	Autoload.input_manager = $InputManager
	Autoload.card_manager = $CardManager
	Autoload.leader_name = card_database_ref.host_leader
	rpc("opponent_leader_name", Autoload.leader_name)
	$Deck.player_deck = card_database_ref.host_deck
	$"DerrièreSlots/Commandant".texture = load("res://assets/PROFIL_"+Autoload.leader_name+".png")
	$Deck/DeckTexture.texture = load("res://assets/DOS-CARTES_" + Autoload.leader_name +".png")
	$LeaderAbility.visible = true
	
	$BackgroundMusic.stream.loop_end = 2304000
	$BackgroundMusic.stream.loop_begin = 0
	$BackgroundMusic.stream.loop_mode = 1
	$BackgroundMusic.playing = true
	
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
	rpc("opponent_leader_name", Autoload.leader_name)
	$Deck.player_deck = card_database_ref.client_deck
	$"DerrièreSlots/Commandant".texture = load("res://assets/PROFIL_"+Autoload.leader_name+".png")
	$Deck/DeckTexture.texture = load("res://assets/DOS-CARTES_" + Autoload.leader_name +".png")
	$LeaderAbility.visible = true
	
	$BackgroundMusic.stream.loop_end = 2304000
	$BackgroundMusic.stream.loop_begin = 0
	$BackgroundMusic.stream.loop_mode = 1
	$BackgroundMusic.playing = true
	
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
	
@rpc("any_peer")
func opponent_leader_name(name):
	Autoload.opponent_leader_name = name
	emit_signal("opponent_name_received")

func opponent_scene_update():
	Autoload.opponent_scene.get_node("OpponentDeck/DeckTexture").texture = load("res://assets/DOS-CARTES_" + Autoload.opponent_leader_name +".png")
