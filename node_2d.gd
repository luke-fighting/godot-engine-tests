extends Node2D

@export var path : Array[Vector2]:
	set(value):
		path = value
		queue_redraw()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _draw():
	if path:
		var _last_vector: Vector2
		for _vector in path:
			if _last_vector:
				draw_line(_last_vector, _vector, Color.WHITE_SMOKE, 1.0)
			_last_vector = _vector
