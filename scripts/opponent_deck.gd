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
	Autoload.opponent_deck.erase(card_drawn_name)
	
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	var card_image_path = str("res://assets/Inhand/INHAND_" + card_drawn_name + ".png")
	new_card.get_node("OnField/Image/CardImage").texture = load(card_image_path)
	new_card.card_name = card_drawn_name
	new_card.get_node("OnField/Image/CardImage").scale = Vector2(0.026, 0.026)
	new_card.get_node("OnField/Image/CardBack").texture = Autoload.opponent_scene.get_node("OpponentDeck/DeckTexture").texture
	new_card.scale = Vector2(1, 1)
	new_card.sugar_cost = card_database_reference.CARDS[card_drawn_name][2]
	#new_card.get_node("Sugar/Label").text = str(card_database_reference.CARDS[card_drawn_name][2])
	new_card.card_type = card_database_reference.CARDS[card_drawn_name][3]
	if card_database_reference.CARDS[card_drawn_name][4]:
		var new_keywords = card_database_reference.CARDS[card_drawn_name][4]
		new_card.key_words = new_keywords.duplicate()
	if new_card.card_type == "Unit":
		new_card.attack = card_database_reference.CARDS[card_drawn_name][0]
		new_card.get_node("OnField/Attack/Label").text = str(card_database_reference.CARDS[card_drawn_name][0])
		new_card.health = card_database_reference.CARDS[card_drawn_name][1]
		new_card.current_health = new_card.health
		new_card.get_node("OnField/Health/Label").text = str(card_database_reference.CARDS[card_drawn_name][1])
		new_card.perfect_bake = card_database_reference.CARDS[card_drawn_name][6]
		new_card.burnt_bake = card_database_reference.CARDS[card_drawn_name][7]
		var new_card_ability_script_path = card_database_reference.CARDS[card_drawn_name][5]
		if new_card_ability_script_path:
			new_card.card_ability_script = load(new_card_ability_script_path).new()
	if new_card.card_type == "Spell":
		new_card.get_node("OnField/Attack").visible = false
		new_card.get_node("OnField/Health").visible = false
		new_card.get_node("OnField/Keywords").visible = false
		new_card.get_node("OnField/BakeCount").visible = false
		var new_card_ability_script_path = card_database_reference.CARDS[card_drawn_name][5]
		if new_card_ability_script_path:
			new_card.card_ability_script = load(new_card_ability_script_path).new()
	$"../CardManager".add_child(new_card)
	if new_card.name != "Leader":
		new_card.name = card_drawn_name
#	spécifique à opponent 
	new_card.get_node("Area2D/CollisionShape2D").disabled = true
	$"../OpponentHand".add_card_to_hand(new_card, CARD_DRAWN_SPEED)
	
