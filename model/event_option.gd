extends RefCounted
class_name EventOption
var text: String

#???remove??? check usage
var action: String
#perhaps there will always be only one result
#if no result, 
var results: Array[EventClass] = []
#only possible if condition met
var condition

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
