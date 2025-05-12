extends Node

const CARDS = { # attack || health || sugar || card_type || ability text || ability scipt
	"Flan" : [20, 1, 1, "Unit", null, null],
	"Gateau" : [2, 2, 2, "Unit", null, null],
	"Crème" : [3, 3, 3, "Unit", null, null],
	"Explosion" : [null, null, 2, "Spell", "Deal 1 damage to all opponents", "res://scripts/Abilities/Explosion.gd"],
	"Big Boss" : [0, 20, 0, "Leader", null, null]
}
