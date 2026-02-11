extends RefCounted
class_name EffectClass

var text: String
#ion storm, asteroids, and so on
var environment: String
var enemyShips: Array[Ship]
var damage: int
#loot types: ResourceClass.types
var loot
var quest: String
#module types
var upgrade
#shields reduced, system deactivated and so on
#add field for malus instead of changing actual shield value
#module.shields - 1
var tempEffect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
