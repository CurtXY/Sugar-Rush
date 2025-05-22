extends Node

const CARDS = { # attack || health || sugar || card_type || ability text || ability script || cuisson parfaite || cuisson brûlée
	"JiangshiMaid" : [20, 1, 1, "Unit", null, "res://scripts/Abilities/CuissonParfaite.gd", 1, 2],
	"MeringueNeko" : [2, 2, 2, "Unit", null, null, 1, 2],
	"Crème" : [3, 3, 3, "Unit", null, null, 1, 2],
	"Explosion" : [null, null, 0, "Spell", "Deal 1 damage to all opponents", "res://scripts/Abilities/Explosion.gd", null, null],
	"Big Boss" : [0, 20, 0, "Leader", null, null, 1, 2],
	"Macaron" : [0, 3, 1, "Unit", null, "res://scripts/Abilities/Units/Macaron.gd", 2, 4],
	"Cupcake" : [1, 4, 1, "Unit", null, "res://scripts/Abilities/Units/Cupcake.gd", 2, 4],
	"Profiteroles" : [0, 6, 1, "Unit", null, "res://scripts/Abilities/Units/Profiteroles.gd", 2, 4],
	"CornetCrème" : [4, 5, 1, "Unit", null, "res://scripts/Abilities/Units/CornetCrème.gd", 2, 5], 
	"Sandwiches" : [2, 4, 1, "Unit", null, "res://scripts/Abilities/Units/Sandwiches.gd", 2, 4]
}

var host_leader = "Shortcake"
var host_deck = ["Macaron", "Cupcake", "Profiteroles", "CornetCrème", "Meringue", "Sandwiches", ]
