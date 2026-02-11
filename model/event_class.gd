extends RefCounted
class_name EventClass
#also trigger event with effect (loot) and one option without result


var headline: String
var text: String
var effect: EffectClass
#(enemy) ship, envionment, damage, contact, discovery
#this can also influence game music
var type: String
#var Initiator: String
var options: Array[EventOption] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
