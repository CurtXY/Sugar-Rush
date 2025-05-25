extends Node

const CARDS = { # attack || health || sugar || card_type || ability text || ability script || cuisson parfaite || cuisson brûlée
	"JiangshiMaid" : [3, 1, 1, "Unit", null, "res://scripts/Abilities/Units/JiangshiMaid.gd", 1, 3],
	"MeringueNeko" : [2, 3, 1, "Unit", null, "res://scripts/Abilities/Units/MeringueNeko.gd", 2, 3],
	"Crème" : [3, 3, 3, "Unit", null, null, 1, 2],
	"Explosion" : [null, null, 0, "Spell", "Deal 1 damage to all opponents", "res://scripts/Abilities/Explosion.gd", null, null],
	"Shortcake" : [0, 3, 0, "Leader", null, "res://scripts/Abilities/Leader/Shortcake.gd", 1, 2],
	"ForêtNoire" : [0, 20, 0, "Leader", null, "res://scripts/Abilities/Leader/ForêtNoire.gd", 1, 2],
	"Macaron" : [0, 3, 1, "Unit", null, "res://scripts/Abilities/Units/Macaron.gd", 2, 4],
	"Cupcake" : [1, 4, 1, "Unit", null, "res://scripts/Abilities/Units/Cupcake.gd", 2, 4],
	"Profiteroles" : [0, 6, 1, "Unit", null, "res://scripts/Abilities/Units/Profiteroles.gd", 2, 4],
	"CornetCrème" : [4, 5, 1, "Unit", null, "res://scripts/Abilities/Units/CornetCrème.gd", 2, 5], 
	"Sandwiches" : [2, 4, 1, "Unit", null, "res://scripts/Abilities/Units/Sandwiches.gd", 2, 4],
	"AuBoutDuRouleau" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/AuBoutDuRouleau.gd", null, null],
	"ToutSucreToutMiel" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/ToutSucreToutMiel.gd", null, null], 
	"SucrerLesFraises" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/SucrerLesFraises.gd", null, null],
	"RamenerSaFraise" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/RamenerSaFraise.gd", null, null], 
	"Tiramisu" : [0, 3, 1, "Unit", null, "res://scripts/Abilities/Units/Tiramisu.gd", 2, 4], 
	"TakiyashaHime" : [2, 5, 1, "Unit", null, "res://scripts/Abilities/Units/TakiyashaHime.gd", 1, 4],
	"JesterTruffe" : [2, 3, 1, "Unit", null, "res://scripts/Abilities/Units/JesterTruffe.gd", 2, 4], 
	"ChocoTwins" : [3, 7, 1, "Unit", null, "res://scripts/Abilities/Units/ChocoTwins.gd", 2, 4],
	"FutakuchiOnna" : [2, 3, 1, "Unit", null, "res://scripts/Abilities/Units/FutakuchiOnna.gd", 2, 4], 
	"EnUneBouchée" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/EnUneBouchée.gd", null, null],
	"CasserDuSucre" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/CasserDuSucre.gd", null, null], 
	"FortDeCafé" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/FortDeCafé.gd", null, null],
	"CasserLesBonbons" : [null, null, 1, "Spell", null, "res://scripts/Abilities/Spells/CasserLesBonbons.gd", null, null]
}

var host_leader = "Shortcake"
var host_deck = ["Macaron", "Cupcake", "Profiteroles", "CornetCrème", "Meringue", "Sandwiches", ]
