extends Control

var card_info

func _ready():
	card_info = Autoload.card_for_info
	if card_info.card_type == "Unit":
		update_card_info()
	elif card_info.card_type == "Leader":
		update_leader_info()
	elif card_info.card_type == "Spell":
		update_spell_info()

func update_card_info():
	var card_image_path = "res://assets/Fullsize/"+card_info.card_name+".png"
	var card_image = load(card_image_path)
	$Panel/HBoxContainer/TextureRect.texture = card_image
	$Panel/HBoxContainer/Values/CardName.text = card_info.card_name
	$Panel/HBoxContainer/Values/CardType.text = card_info.card_type
	$Panel/HBoxContainer/Values/CardSugarCost.text = str(card_info.sugar_cost)
	$Panel/HBoxContainer/Values/CardStats.text = str(card_info.attack) + " / " + str(card_info.health)
	if card_info.key_words:
		for keyword in card_info.key_words:
			$Panel/HBoxContainer/Values/CardKeywords.text += keyword
	else:
		$Panel/HBoxContainer/Values/CardKeywords.text = " - "
	
	$Panel/HBoxContainer/Values/CardBake.text = str(card_info.perfect_bake) + " / " + str(card_info.burnt_bake)
	if card_info.card_ability_script.ability_text:
		$Panel/HBoxContainer/Values/CardAbility.text = card_info.card_ability_script.ability_text
	else:
		$Panel/HBoxContainer/Values/CardAbility.text = " - "
	
	if card_info.card_ability_script.bake_ability_text:
		$Panel/HBoxContainer/Values/CardBakeAbility.text = card_info.card_ability_script.bake_ability_text
	else:
		$Panel/HBoxContainer/Values/CardBakeAbility.text = " - "

func update_leader_info():
	var card_image_path = "res://assets/Fullsize/"+card_info.card_name+".png"
	var card_image = load(card_image_path)
	$Panel/HBoxContainer/TextureRect.texture = card_image
	$Panel/HBoxContainer/Values/CardName.text = card_info.card_name
	$Panel/HBoxContainer/Values/CardType.text = card_info.card_type
	#dégage le node sugar_cost
	$Panel/HBoxContainer/Labels/CardSugarCost.queue_free()
	$Panel/HBoxContainer/Values/CardSugarCost.queue_free()
	
	$Panel/HBoxContainer/Values/CardStats.text = str(card_info.attack) + " / " + str(card_info.health)
	if card_info.key_words:
		for keyword in card_info.key_words:
			$Panel/HBoxContainer/Values/CardKeywords.text += keyword
	else:
		$Panel/HBoxContainer/Values/CardKeywords.text = " - "
	#dégage baketruc
	$Panel/HBoxContainer/Labels/CardBake.queue_free()
	$Panel/HBoxContainer/Values/CardBake.queue_free()
	
	$Panel/HBoxContainer/Labels/CardAbility.queue_free()
	$Panel/HBoxContainer/Values/CardAbility.queue_free()
	
	$Panel/HBoxContainer/Labels/CardBakeAbility.text = "Pouvoir du Commandant :"
	$Panel/HBoxContainer/Values/CardBakeAbility.text = card_info.card_ability_script.ability_text

func update_spell_info():
	var card_image_path = "res://assets/"+card_info.card_name+".png"
	var card_image = load(card_image_path)
	$Panel/HBoxContainer/TextureRect.texture = card_image
	$Panel/HBoxContainer/Values/CardName.text = card_info.card_name
	$Panel/HBoxContainer/Values/CardType.text = card_info.card_type
	$Panel/HBoxContainer/Values/CardSugarCost.text = str(card_info.sugar_cost)
	$Panel/HBoxContainer/Labels/CardStats.queue_free()
	$Panel/HBoxContainer/Values/CardStats.queue_free()
	$Panel/HBoxContainer/Labels/CardKeywords.queue_free()
	$Panel/HBoxContainer/Values/CardKeywords.queue_free()
	$Panel/HBoxContainer/Labels/CardBake.queue_free()
	$Panel/HBoxContainer/Values/CardBake.queue_free()
	$Panel/HBoxContainer/Labels/CardAbility.text = "Sort :"
	$Panel/HBoxContainer/Values/CardAbility.text = card_info.card_ability_script.ability_text
	$Panel/HBoxContainer/Labels/CardBakeAbility.queue_free()
	$Panel/HBoxContainer/Values/CardBakeAbility.queue_free()
