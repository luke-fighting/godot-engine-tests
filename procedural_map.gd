extends Node2D

var _generated_beacons: Array[Vector2]
var _star_count: int
var _start_beacon_index: int = 0
var _end_beacon_index: int
 
func _gen_stars() -> void:
	_star_count = (next_random(40) + 10)
	#_star_count = 50
	_start_beacon_index = next_random(10)
	_end_beacon_index = next_random(_star_count - 10) + 10
	print(str(_star_count))
	var _positions: Array[Vector2] = []
	for i in _star_count:
		var line2d: Line2D = $SVC/SV/Line2D.duplicate()
		#start and end beacon
		if i == _start_beacon_index or i == _end_beacon_index:
			line2d.width = 20
		var _position = _next_position()
		if i == _start_beacon_index:
			_position = _next_position()
		else:
			_position = _next_position()
		
		#expect a minimum range each ship can fulfill
		var _ikki = 0
		while _is_too_close(_positions, _position, 50) or _is_too_far(_positions, _position, 200):
			_ikki += 1
			if _ikki % 100000 == 0:
				print(str(i) + " - " + str(_position))
			if i == _start_beacon_index:
				_position = _next_position()
			else:
				_position = _next_position()
		_positions.append(_position)
		line2d.position = _position
		$SVC/SV.add_child(line2d)
		line2d.show()
	print(str(_positions.size()) + "/" + str(_star_count) + " generated")

	for i in 13:
		var line2d: Line2D = $SVC/SV/Line2D.duplicate() 
		var _position = _next_position_2()
		var _counter = 20
		while _is_too_close(_positions, _position, 300) and _counter > 0:
			_counter -= 1
			_position = _next_position_2()
		_positions.append(_position)
		line2d.position = _position
		$SVC/SV.add_child(line2d)
		line2d.show()
	print(str(_star_count + 13) + "/" + str(_positions.size()) + " generated")
	_generated_beacons = _positions

func _next_position_2() -> Vector2:
	_iterations = _iterations + 1
	return Vector2(next_random(5120 - 600) + 300, next_random(2880 - 500) + 250)

func _next_position() -> Vector2:
	_iterations = _iterations + 1
	var _vec = Vector2(next_random(2560 - 300) + 150, next_random(1440 - 250) + 125)
	return _vec

func _is_too_far(_positions: Array[Vector2], _position: Vector2, _distance: int) -> bool:
	if _positions.size() == 0:
		return false
	for _pos in _positions:
		if abs(_pos.distance_to(_position)) < _distance:
			return false
	return true

func _is_too_close(_positions: Array[Vector2], _position: Vector2, _distance: int) -> bool:
	if _positions.size() == 0:
		return false
	for _pos in _positions:
		if abs(_pos.distance_to(_position)) < _distance:
			return true
	return false

@warning_ignore("integer_division")
var _initial_seed = absi(randi()) + 100
var current_speudo_random: int = _initial_seed
var _iterations = 0

func _ready() -> void:
	#current_speudo_random = 2473142514
	#seed 852090194
	var _seed: int = 2249729834
	current_speudo_random = _seed

	print("seed " + str(current_speudo_random))
	_gen_stars()
	somth()

func next_random(values: int) -> int:
	if current_speudo_random > 2000000000:
		current_speudo_random = int(current_speudo_random / 133.1313131316 - 1)
	var modulo: int = 100
	if values > 0:
		modulo = values
	var result = (current_speudo_random % modulo)
	current_speudo_random = abs(current_speudo_random * 13.1313131361 - 1)
	return result

var _source_vector: Vector2
var _target_vector: Vector2
#array of array of vectors
var _paths: Array

func somth() -> void:
	var _distance: int = 200
	#depth is used to limit recursive call
	var _depth: int = 200
	_source_vector = _generated_beacons[_start_beacon_index]
	_target_vector = _generated_beacons[_end_beacon_index]
	
	_recursive(_target_vector, [_source_vector], _distance, _depth)
	
	var _shortest_path = _paths[0]
	
	for _path in _paths:
		
		if _path != _shortest_path:
			print("path length: " + str(_path.size() - 1) + " - distance: " + str(_cumulated_distance(_path)))
			if _path.size() < _shortest_path.size():
				_shortest_path = _path
			elif _cumulated_distance(_path) < _cumulated_distance(_shortest_path):
				_shortest_path = _path
	print()
	var _string = "shortest path length: " + str(_shortest_path.size() - 1) + " - distance: " + str(_cumulated_distance(_shortest_path)) + "\n"
	var _last_frag: Vector2
	for _frag: Vector2 in _shortest_path:
		_string += (" - (" + str(_frag.x) + " - " + str(_frag.y) + ")")
		if _last_frag:
			_string += " - distance: " + str(_frag.distance_to(_last_frag))
		_last_frag = _frag
		_string += "\n"
	print(_string)
	
	$SVC/SV/Node2D.path = _shortest_path

func _cumulated_distance(_vectors: Array[Vector2]) -> int:
	var _distance_sum = 0
	var _current_vector: Vector2
	for _vector in _vectors:
		if _current_vector:
			_distance_sum += abs(_current_vector.distance_to(_vector))
		_current_vector = _vector
	return _distance_sum

func _recursive(_target: Vector2, _current_path: Array[Vector2], _range: int, _depth: int) -> void:
	if _depth <= 0:
		print("depth limit reached")
		return

	for _vector_it in _generated_beacons:
		if !_current_path.has(_vector_it):
			#check if in range of last beacon in path if yes add to path
			if abs(_vector_it.distance_to(_current_path[_current_path.size() - 1])) <= _range:
				var _new_path = _current_path.duplicate(true)
				_new_path.append(_vector_it)
				if _new_path.size() > 10:
					pass
				elif _vector_it.is_equal_approx(_target):
					_paths.append(_new_path)
					#print("path " + str(_paths.size()))
					print(str(_new_path))
				else:
					_recursive(_target, _new_path, _range, _depth - 1)
