extends Node
class_name MusicSystem

@onready var music_slow: AudioStreamPlayer   = $Music_Slow
@onready var music_fast: AudioStreamPlayer   = $Music_Fast
@onready var music_faster: AudioStreamPlayer = $Music_Faster

@onready var drums_slow: AudioStreamPlayer   = $Drums_Slow
@onready var drums_fast: AudioStreamPlayer   = $Drums_Fast
@onready var drums_faster: AudioStreamPlayer = $Drums_Faster

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var anim_player_drums: AnimationPlayer = $AnimationPlayerDrums

enum MusicIntensity { SLOW, FAST, FASTER }
enum DrumIntensity { SLOW, FAST, FASTER }

func play_sfx(sfx_name: String):
	var sfx_player = get_node_or_null("SFX_" + sfx_name.capitalize())
	if sfx_player:
		sfx_player.play()

func _ready():
	# Alle Tracks laufen lassen
	for player: AudioStreamPlayer in [music_slow, music_fast, music_faster,
				   drums_slow, drums_fast, drums_faster]:
		#player.stream.loop_mode = AudioStreamWAV.LoopMode.LOOP_FORWARD
		player.finished.connect(_play_all)
		player.volume_db = -60.0
		player.play()

	await get_tree().process_frame
	create_animations()
	set_music_intensity(MusicIntensity.SLOW)
	set_drums_intensity(DrumIntensity.SLOW)

func create_sfx_animations():
	var lib = anim_player.get_animation_library("music")
	
	# SFX nur für FASTER (Boss!)
	var anim_faster = lib.get_animation("music_faster")
	var sfx_track = anim_faster.add_track(Animation.TYPE_AUDIO)
	
	# SFX_Explosion bei 0.5s
	var sfx_path = NodePath("SFX_Explosion")
	anim_faster.track_set_path(sfx_track, sfx_path)
	anim_faster.track_insert_key(sfx_track, 0.5, 1.0)  # play!
	anim_faster.track_insert_key(sfx_track, 1.0, 0.0)  # stop

func create_animations():
	var lib = AnimationLibrary.new()
	
	# Music Slow (dein Code, aber mit korrekter Helper)
	var anim_slow = Animation.new()
	anim_slow.length = 3.0
	add_volume_track(anim_slow, music_slow,   -60.0, 0.0)
	add_volume_track(anim_slow, music_fast,   -60.0, -60.0)
	add_volume_track(anim_slow, music_faster, -60.0, -60.0)
	lib.add_animation("music_slow", anim_slow)
	
	# Music Fast
	var anim_fast = Animation.new()
	anim_fast.length = 3.0
	add_volume_track(anim_fast, music_slow,   -60.0, 0.0)
	add_volume_track(anim_fast, music_fast,   -60.0, 0.0)
	add_volume_track(anim_fast, music_faster, -60.0, -60.0)
	lib.add_animation("music_fast", anim_fast)

	# Music Faster
	var anim_faster = Animation.new()
	anim_faster.length = 3.0
	add_volume_track(anim_faster, music_slow,   -60.0, 0.0)
	add_volume_track(anim_faster, music_fast,   -60.0, 0.0)
	add_volume_track(anim_faster, music_faster, -60.0, 0.0)
	lib.add_animation('music_faster', anim_faster)
	anim_player.add_animation_library("music", lib)
	
	var drumlib = AnimationLibrary.new()
	
	# Drums Slow
	var d_slow = Animation.new()
	d_slow.length = 3.0
	add_volume_track(d_slow, drums_slow,   -60.0, 0.0)
	add_volume_track(d_slow, drums_fast,   -60.0, -60.0)
	add_volume_track(d_slow, drums_faster, -60.0, -60.0)
	drumlib.add_animation('drums_slow', d_slow)

	# Drums Fast
	var d_fast = Animation.new()
	d_fast.length = 3.0
	add_volume_track(d_fast, drums_slow,   -60.0, -60.0)
	add_volume_track(d_fast, drums_fast,   -60.0, 0.0)
	add_volume_track(d_fast, drums_faster, -60.0, -60.0)
	drumlib.add_animation('drums_fast', d_fast)

	# Drums Faster
	var d_faster = Animation.new()
	d_faster.length = 3.0
	add_volume_track(d_faster, drums_slow,   -60.0, -60.0)
	add_volume_track(d_faster, drums_fast,   -60.0, -60.0)
	add_volume_track(d_faster, drums_faster, -60.0, 0.0)
	drumlib.add_animation('drums_faster', d_faster)

	anim_player_drums.add_animation_library("drums", drumlib)

func add_volume_track(_anim: Animation, _player: AudioStreamPlayer, _start_db: float, _end_db: float):
	var track_idx = _anim.add_track(Animation.TYPE_VALUE)
	
	# ← EINFACH & FEHLERSICHER
	var path = NodePath(_player.name + ":volume_db")
	_anim.track_set_path(track_idx, path)
	
	_anim.track_insert_key(track_idx, 0.0, _start_db)
	_anim.track_insert_key(track_idx, _anim.length, _end_db)
	
	print("✅ ", _player.name, " track hinzugefügt")

func set_music_intensity(intensity: MusicIntensity):
	var names = ["slow", "fast", "faster"]
	var anim_name = "music/music_" + names[intensity]
	match intensity:
		MusicIntensity.FASTER:
			play_sfx("explosion")
	anim_player.play(anim_name, -1, 1.0, true)

func set_drums_intensity(intensity: DrumIntensity):
	var names = ["slow", "fast", "faster"]
	var anim_name = "drums/drums_" + names[intensity]
	
	print("Verfügbare Anims: ", anim_player.get_animation_list())
	print("Spiele: ", anim_name)
	anim_player_drums.play(anim_name, -1, 1.0, true)


func _on_timer_timeout() -> void:
	
	var _ran_drum = randi() % 3
	var _intens_drum = DrumIntensity.values()[_ran_drum]

	var _ran_mus = randi() % 3
	var _intens_mus= MusicIntensity.values()[_ran_mus]
	
	
	print("drums " + str(_intens_drum))
	print("music " + str(_intens_mus))
	
	set_music_intensity(_intens_mus)
	set_drums_intensity(_intens_drum)
	
func _play_all() -> void:
	$Music_Slow.stop()
	$Music_Fast.stop()
	$Music_Faster.stop()
	$Drums_Slow.stop()
	$Drums_Fast.stop()
	$Drums_Faster.stop()
	$Drums_Slow.play()
	$Drums_Fast.play()
	$Drums_Faster.play()
	$Music_Slow.play()
	$Music_Fast.play()
	$Music_Faster.play()
