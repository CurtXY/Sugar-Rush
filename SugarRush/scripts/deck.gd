extends Node2D

const CARD_SCENE_PATH = "res://scenes/card.tscn"
const HAND_COUNT = 5
const CARD_DRAWN_SPEED = 0.3

var player_deck = ["JiangshiMaid", "TakiyashaHime", "TakiyashaHime", "JiangshiMaid", "TakiyashaHime", "EnUneBouchée", "EnUneBouchée", "EnUneBouchée", "JiangshiMaid"]
var player_leader = "Big Boss"

var drawn_card_this_turn : bool = false

var card_database_reference 

@onready var deck_timer = $DeckTimer

# Called when the node enters the scene tree for the first time.
func _ready():
	player_deck.shuffle()
	#$DeckCount.text = str(player_deck.size())
	card_database_reference = preload("res://scripts/CardDatabase.gd")
	#for i in range(HAND_COUNT):
		#draw_card()
		#drawn_card_this_turn = false
	#drawn_card_this_turn = true

func draw_initial_hand():
	deck_timer.start()
	await deck_timer.timeout
	
	deck_timer.wait_time = 0.1
	
	var player_id = multiplayer.get_unique_id()
	
	#draw_here_and_for_clients_opponent(player_id, player_deck[player_deck.find("Big Boss")])
	#rpc("draw_here_and_for_clients_opponent", player_id, player_deck[player_deck.find("Big Boss")])
	
	for i in range(HAND_COUNT):
		var card_drawn_name = player_deck[0]
		draw_here_and_for_clients_opponent(player_id, card_drawn_name)
		rpc("draw_here_and_for_clients_opponent", player_id, card_drawn_name)
		drawn_card_this_turn = false
		deck_timer.start()
		await deck_timer.timeout
	
	drawn_card_this_turn = true

@rpc("any_peer")
func draw_here_and_for_clients_opponent(player_id, card_drawn_name):
	
	if multiplayer.get_unique_id() == player_id:
		#print(card_drawn_name)
		draw_card(card_drawn_name)
	else:
		#print(card_drawn_name)
		get_parent().get_parent().get_node("OpponentScene/OpponentDeck").draw_card(card_drawn_name)
	

func deck_clicked():
	#if drawn_card_this_turn:
		#return 
	
	var card_drawn_name = player_deck[0]
	var player_id = multiplayer.get_unique_id()
	draw_here_and_for_clients_opponent(player_id, card_drawn_name)
	rpc("draw_here_and_for_clients_opponent", player_id, card_drawn_name)

func draw_card(card_drawn_name):
	
	drawn_card_this_turn = true
	
	player_deck.erase(card_drawn_name)
	
	if player_deck.size() == 0:
		$Area2D/CollisionShape2D.disabled = true
		visible = false
	
	$DeckCount.text = str(player_deck.size())
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	var card_image_path = str("res://assets/" + card_drawn_name + ".png")
	new_card.scale = Vector2(1.5, 1.5)
	new_card.get_node("Image/CardImage").texture = load(card_image_path)
	new_card.get_node("Image/CardImage").scale = Vector2(0.026, 0.026)
	new_card.sugar_cost = card_database_reference.CARDS[card_drawn_name][2]
	new_card.get_node("Sugar/Label").text = str(card_database_reference.CARDS[card_drawn_name][2])
	new_card.card_type = card_database_reference.CARDS[card_drawn_name][3]
	if card_database_reference.CARDS[card_drawn_name][4]:
		new_card.get_node("Ability").text = card_database_reference.CARDS[card_drawn_name][4]
	if new_card.card_type == "Unit":
		new_card.attack = card_database_reference.CARDS[card_drawn_name][0]
		new_card.get_node("Attack/Label").text = str(card_database_reference.CARDS[card_drawn_name][0])
		new_card.health = card_database_reference.CARDS[card_drawn_name][1]
		new_card.current_health = new_card.health
		new_card.get_node("Health/Label").text = str(card_database_reference.CARDS[card_drawn_name][1])
		new_card.perfect_bake = card_database_reference.CARDS[card_drawn_name][6]
		new_card.burnt_bake = card_database_reference.CARDS[card_drawn_name][7]
		var new_card_ability_script_path = card_database_reference.CARDS[card_drawn_name][5]
		if new_card_ability_script_path:
			new_card.card_ability_script = load(new_card_ability_script_path).new()
	if new_card.card_type == "Spell":
		new_card.get_node("Attack").visible = false
		new_card.get_node("Health").visible = false
		var new_card_ability_script_path = card_database_reference.CARDS[card_drawn_name][5]
		if new_card_ability_script_path:
			new_card.card_ability_script = load(new_card_ability_script_path).new()
	# section plus trop utile vu que le leader n'est pas crée ici
	if new_card.card_type == "Leader":
		new_card.attack = card_database_reference.CARDS[card_drawn_name][0]
		new_card.get_node("Attack/Label").text = str(card_database_reference.CARDS[card_drawn_name][0])
		new_card.health = card_database_reference.CARDS[card_drawn_name][1]
		new_card.current_health = new_card.health
		new_card.get_node("Health/Label").text = str(card_database_reference.CARDS[card_drawn_name][1])
		new_card.get_node("Crown").visible = true
		new_card.get_node("Sugar").visible = false
		new_card.name = "Leader"
	# //
	$"../CardManager".add_child(new_card)
	if new_card.name != "Leader":
		new_card.name = card_drawn_name
	$"../PlayerHand".add_card_to_hand(new_card, CARD_DRAWN_SPEED)
	new_card.get_node("AnimationPlayer").play("card_flip")
