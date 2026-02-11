extends Node2D

var _speeds = ["slow", "fast", "faster"]

var _mute_volume: float = -100.0
var _play_volume: float = 0.0

var tween
var _current_drum_speed = "slow"

func _ready() -> void:
	$drums/slow.volume_db = _mute_volume
	$drums/fast.volume_db = _mute_volume
	$drums/faster.volume_db = _mute_volume

	$music/slow.volume_db = _mute_volume
	$music/fast.volume_db = _mute_volume
	$music/faster.volume_db = _mute_volume
	
	$drums/slow.play()
	$drums/fast.play()
	$drums/faster.play()
	$music/slow.play()
	$music/fast.play()
	$music/faster.play()
	
	$music/slow.volume_db = _play_volume
	$drums/slow.volume_db = _play_volume
	

func _on_timer_timeout() -> void:
	_fade_out($drums/slow)
	_fade_out($drums/fast)
	_fade_out($drums/faster)

	match _current_drum_speed:
		"slow":
			_fade_out($drums/slow)
		"fast":
			_fade_out($drums/fast)
		"faster":
			_fade_out($drums/faster)

	_current_drum_speed = _speeds[randi() % 3]
	match _current_drum_speed:
		"slow":
			_fade_in($drums/slow)
		"fast":
			_fade_in($drums/fast)
		"faster":
			_fade_in($drums/faster)
#
#
	var _music_speed = _speeds[randi() % 3]
	match _music_speed:
		"slow":
			_fade_out($music/fast)
			_fade_out($music/faster)
			_fade_in($music/slow)
			#fade fast and faster out and fade slow in
		"fast":
			_fade_out($music/faster)
			_fade_out($music/slow)
			_fade_in($music/fast)
		"faster":
			_fade_in($music/slow)
			_fade_in($music/fast)
			_fade_in($music/faster)

	print(_current_drum_speed + " - " + _music_speed)

func _fade_in(_node) -> void:
	get_tree().create_tween().bind_node(self).parallel().tween_property(_node, "volume_db", _play_volume, 2.0)

func _fade_out(_node) -> void:
	get_tree().create_tween().bind_node(self).parallel().tween_property(_node, "volume_db", -40.0, 2.0)
	
func _ensure_tween(_node):
	
	if tween == null or not tween.is_running():
		tween = create_tween()
	else:
		tween.kill()
		tween = create_tween()

func _on_slow_finished() -> void:
	_play_all()

func _on_fast_finished() -> void:
	_play_all()

func _on_faster_finished() -> void:
	_play_all()

func _play_all() -> void:
	$drums/slow.stop()
	$drums/fast.stop()
	$drums/faster.stop()
	$music/slow.stop()
	$music/fast.stop()
	$music/faster.stop()
	$drums/slow.play()
	$drums/fast.play()
	$drums/faster.play()
	$music/slow.play()
	$music/fast.play()
	$music/faster.play()
