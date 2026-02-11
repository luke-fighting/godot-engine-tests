extends Camera2D

# Lower cap for the `_zoom_level`.
@export var min_zoom := 0.5
# Upper cap for the `_zoom_level`.
@export var max_zoom := 2.0
# Controls how much we increase or decrease the `_zoom_level` on every turn of the scroll wheel.
@export var zoom_factor := 0.1
# Duration of the zoom's tween animation.
@export var zoom_duration := 0.2

# The camera's target zoom level.
@warning_ignore("unused_private_class_variable")
var _zoom_level := 1.0

var tween: Tween
var is_right_mouse_pressed = false
var last_mouse_position: Vector2

func _set_zoom_level(value: float) -> void:
	tween = get_tree().create_tween().bind_node(self)
	# We limit the value between `min_zoom` and `max_zoom`
	_zoom_level = clamp(value, min_zoom, max_zoom)
	# Then, we ask the tween node to animate the camera's `zoom` property from its current value
	# to the target zoom level.
	tween.tween_property(
		self,
		"zoom",
		Vector2(_zoom_level, _zoom_level),
		zoom_duration
	)
	tween.play()
	
func _unhandled_input(event):
	if event.is_action_pressed("zoom_in"):
		# Inside a given class, we need to either write `self._zoom_level = ...` or explicitly
		# call the setter function to use it.
		_set_zoom_level(_zoom_level + zoom_factor)
	if event.is_action_pressed("zoom_out"):
		_set_zoom_level(_zoom_level - zoom_factor)

func _process(_delta: float) -> void:
	
	if is_right_mouse_pressed:
		tween = get_tree().create_tween().bind_node(self)
		# We limit the value between `min_zoom` and `max_zoom`
		#_zoom_level = clamp(value, min_zoom, max_zoom)
		# Then, we ask the tween node to animate the camera's `zoom` property from its current value
		# to the target zoom level.
		tween.tween_property(
			self,
			"offset",
			offset - ((get_global_mouse_position() - last_mouse_position) * 10),
			zoom_duration
		)
		tween.play()
		last_mouse_position = get_global_mouse_position()
	
	if Input.is_action_just_pressed("right_click"):
		is_right_mouse_pressed = true
		last_mouse_position = get_global_mouse_position()
	elif Input.is_action_just_released("right_click"):
		is_right_mouse_pressed = false
		
