extends Node

const CARDS = { # attack || health || sugar || card_type || ability text || ability scipt || cuisson parfaite || cuisson brûlée
	"Flan" : [20, 1, 1, "Unit", null, "res://scripts/Abilities/CuissonParfaite.gd", 1, 2],
	"Gateau" : [2, 2, 2, "Unit", null, null, 1, 2],
	"Crème" : [3, 3, 3, "Unit", null, null, 1, 2],
	"Explosion" : [null, null, 0, "Spell", "Deal 1 damage to all opponents", "res://scripts/Abilities/Explosion.gd", null, null],
	"Big Boss" : [0, 20, 0, "Leader", null, null, 1, 2]
}
