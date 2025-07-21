extends Node

const CARDS = { # attack || health || sugar || card_type || key words || ability script || cuisson parfaite || cuisson brûlée
	"JiangshiMaid" : [3, 1, 3, "Unit", ["Frappe Rapide"], "res://scripts/Abilities/Units/JiangshiMaid.gd", 2, 3],
	"MeringueNeko" : [2, 3, 4, "Unit", ["Bouclier"], "res://scripts/Abilities/Units/MeringueNeko.gd", 2, 4],
	"Shortcake" : [0, 20, 0, "Leader", null, "res://scripts/Abilities/Leader/Shortcake.gd", 1, 2],
	"ForêtNoire" : [0, 20, 0, "Leader", null, "res://scripts/Abilities/Leader/ForêtNoire.gd", 1, 2],
	"Macaron" : [0, 3, 1, "Unit", ["Régénération"], "res://scripts/Abilities/Units/Macaron.gd", 2, 4],
	"Cupcake" : [1, 4, 3, "Unit", ["Frappe Rapide"], "res://scripts/Abilities/Units/Cupcake.gd", 2, 4],
	"Profiteroles" : [0, 6, 5, "Unit", ["Provocation", "Régénération"], "res://scripts/Abilities/Units/Profiteroles.gd", 2, 4],
	"CornetCrème" : [4, 5, 6, "Unit", null, "res://scripts/Abilities/Units/CornetCrème.gd", 2, 5], 
	"Sandwiches" : [2, 4, 2, "Unit", null, "res://scripts/Abilities/Units/Sandwiches.gd", 2, 4],
	"AuBoutDuRouleau" : [null, null, 3, "Spell", null, "res://scripts/Abilities/Spells/AuBoutDuRouleau.gd", null, null],
	"ToutSucreToutMiel" : [null, null, 3, "Spell", null, "res://scripts/Abilities/Spells/ToutSucreToutMiel.gd", null, null], 
	"SucrerLesFraises" : [null, null, 2, "Spell", null, "res://scripts/Abilities/Spells/SucrerLesFraises.gd", null, null],
	"RamenerSaFraise" : [null, null, 3, "Spell", null, "res://scripts/Abilities/Spells/RamenerSaFraise.gd", null, null], 
	"Tiramisu" : [0, 3, 1, "Unit", ["Provocation"], "res://scripts/Abilities/Units/Tiramisu.gd", 2, 3], 
	"TakiyashaHime" : [2, 5, 5, "Unit", ["Régénération"], "res://scripts/Abilities/Units/TakiyashaHime.gd", 2, 4],
	"JesterTruffe" : [2, 3, 4, "Unit", ["Berserk"], "res://scripts/Abilities/Units/JesterTruffe.gd", 2, 4], 
	"ChocoTwins" : [3, 7, 6, "Unit", ["Vol-vie"], "res://scripts/Abilities/Units/ChocoTwins.gd", 2, 4],
	"FutakuchiOnna" : [2, 3, 2, "Unit", null, "res://scripts/Abilities/Units/FutakuchiOnna.gd", 3, 4], 
	"EnUneBouchée" : [null, null, 4, "Spell", null, "res://scripts/Abilities/Spells/EnUneBouchée.gd", null, null],
	"CasserDuSucre" : [null, null, 2, "Spell", null, "res://scripts/Abilities/Spells/CasserDuSucre.gd", null, null], 
	"FortDeCafé" : [null, null, 3, "Spell", null, "res://scripts/Abilities/Spells/FortDeCafé.gd", null, null],
	"CasserLesBonbons" : [null, null, 2, "Spell", null, "res://scripts/Abilities/Spells/CasserLesBonbons.gd", null, null]
}

const host_leader = "Shortcake"
var host_deck = ["Macaron", "Macaron", "Macaron", "Macaron", "Cupcake", "Cupcake", "Cupcake", "Cupcake", 
	"Profiteroles", "Profiteroles", "Profiteroles", "CornetCrème", "CornetCrème","MeringueNeko", 
	"MeringueNeko", "MeringueNeko", "MeringueNeko", "Sandwiches", "Sandwiches", "Sandwiches", "AuBoutDuRouleau", 
	"AuBoutDuRouleau", "AuBoutDuRouleau", "RamenerSaFraise", "RamenerSaFraise", "ToutSucreToutMiel", 
	"ToutSucreToutMiel", "SucrerLesFraises", "SucrerLesFraises", "SucrerLesFraises"]

#var host_deck = ["Macaron", "Macaron","Macaron", "Macaron", "AuBoutDuRouleau", "RamenerSaFraise","ToutSucreToutMiel", "SucrerLesFraises",]

const client_leader = "ForêtNoire"

var client_deck = ["Tiramisu", "Tiramisu", "Tiramisu", "Tiramisu", "JiangshiMaid", "JiangshiMaid", "JiangshiMaid",
	"JiangshiMaid", "TakiyashaHime",  "TakiyashaHime", "TakiyashaHime", "JesterTruffe", "JesterTruffe", 
	"JesterTruffe", "ChocoTwins", "ChocoTwins", "FutakuchiOnna", "FutakuchiOnna", "FutakuchiOnna", 
	"FutakuchiOnna", "EnUneBouchée", "EnUneBouchée", "CasserDuSucre", "CasserDuSucre", "FortDeCafé", 
	"FortDeCafé", "FortDeCafé", "CasserLesBonbons", "CasserLesBonbons", "CasserLesBonbons"]

#var client_deck = ["Tiramisu", "Tiramisu", "Tiramisu", "EnUneBouchée","CasserDuSucre", "FortDeCafé", "CasserLesBonbons", "Tiramisu",]
