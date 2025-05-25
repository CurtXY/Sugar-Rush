extends Node2D

const CARD_SCENE_PATH = "res://scenes/opponent_card.tscn"
const HAND_COUNT = 5
const CARD_DRAWN_SPEED = 0.3


var card_database_reference 
var deck_size : int 

# Called when the node enters the scene tree for the first time.
func _ready():

	#$DeckCount.text = str(opponent_deck.size())
	card_database_reference = preload("res://scripts/CardDatabase.gd")
	#for i in range(HAND_COUNT):
		#draw_card()
		



func draw_card(card_drawn_name):
	if deck_size - 1 == 0:
		visible = false
	else:
		deck_size -= 1 
		$DeckCount.text = str(deck_size)
	#$DeckCount.text = str(opponent_deck.size())
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	var card_image_path = str("res://assets/" + card_drawn_name + ".png")
	new_card.get_node("Image/CardImage").texture = load(card_image_path)
	new_card.get_node("Image/CardImage").scale = Vector2(0.026, 0.026)
	new_card.scale = Vector2(1.5, 1.5)
	new_card.sugar_cost = card_database_reference.CARDS[card_drawn_name][2]
	new_card.get_node("Sugar/Label").text = str(card_database_reference.CARDS[card_drawn_name][2])
	new_card.card_type = card_database_reference.CARDS[card_drawn_name][3]
	#if card_database_reference.CARDS[card_drawn_name][4]:
		#new_card.get_node("Ability").text = card_database_reference.CARDS[card_drawn_name][4]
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
	if new_card.card_type == "Leader":
		new_card.attack = card_database_reference.CARDS[card_drawn_name][0]
		new_card.get_node("Attack/Label").text = str(card_database_reference.CARDS[card_drawn_name][0])
		new_card.health = card_database_reference.CARDS[card_drawn_name][1]
		new_card.current_health = new_card.health
		new_card.get_node("Health/Label").text = str(card_database_reference.CARDS[card_drawn_name][1])
		new_card.get_node("Crown").visible = true
		new_card.get_node("Sugar").visible = false
		new_card.name = "Leader"
	$"../CardManager".add_child(new_card)
	if new_card.name != "Leader":
		new_card.name = card_drawn_name
	$"../OpponentHand".add_card_to_hand(new_card, CARD_DRAWN_SPEED)
	
