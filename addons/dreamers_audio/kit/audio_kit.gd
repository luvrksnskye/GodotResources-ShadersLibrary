# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/kit/audio_kit.gd
class_name AudioKit
extends Node

const GLOBAL := 0
const FLAT := 1
const SPACE := 2
const WARM := 12
const LIMIT := 64
const SILENT := -60.0

var library: AudioLibrary
var music: MusicChannel
var _free: Array = [[], [], []]
var _made: Array[int] = [0, 0, 0]
var _info := {}
var _last_play := {}
var _count := {}
var _clock := 0.0
var _warned := {}

static var current: AudioKit


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music = MusicChannel.new()
	music.name = "MusicChannel"
	add_child(music)
	for kind in 3:
		for i in WARM:
			_free[kind].append(_make(kind))


func play_sound(s: Sound) -> Node:
	var entry: AudioEntry = library.entry(s.id) if library and s.id != &"" else null
	if s.id != &"" and entry == null and s.stream == null:
		if not _warned.has(s.id):
			_warned[s.id] = true
			push_warning("Audio: no entry named %s" % s.id)
		return null
	if entry:
		if entry.cooldown > 0.0 and _clock - float(_last_play.get(s.id, -99.0)) < entry.cooldown:
			return null
		if entry.max_voices > 0 and int(_count.get(s.id, 0)) >= entry.max_voices:
			_stop_now(_oldest_of(s.id))
	var stream: AudioStream = s.stream if s.stream else (entry.pick() if entry else null)
	if stream == null:
		return null
	if s.delay_time > 0.0:
		get_tree().create_timer(s.delay_time, true, false, true).timeout.connect(func() -> void: s.voice = _start(s, entry, stream))
		return null
	return _start(s, entry, stream)


func stop_voice(p: Node, fade: float = 0.0) -> void:
	if not _info.has(p):
		return
	_info[p]["stopping"] = true
	if fade <= 0.0:
		_stop_now(p)
		return
	var tw := create_tween()
	tw.tween_property(p, ^"volume_db", SILENT, fade)
	tw.tween_callback(_stop_now.bind(p))


func stop_all(bus: StringName = &"") -> void:
	for p: Node in _info.keys():
		if bus == &"" or StringName(p.get(&"bus")) == bus:
			_stop_now(p)


func voice_owner(p: Node) -> Sound:
	return _info[p]["owner"] if _info.has(p) else null


func active_voices() -> int:
	return _info.size()


func _start(s: Sound, entry: AudioEntry, stream: AudioStream) -> Node:
	var kind := SPACE if s.spatial else (FLAT if s.position2d != null else GLOBAL)
	var p := _acquire(kind, entry.priority if entry else 5)
	if p == null:
		return null
	p.set(&"stream", stream)
	p.set(&"bus", s.bus if s.bus != &"" else (entry.output if entry else &"SFX"))
	var base := (entry.volume_db if entry else 0.0) + linear_to_db(maxf(s.gain, 0.0001))
	var pitch := 1.0
	if s.pitch_scale > 0.0:
		pitch = s.pitch_scale
	elif s.pitch_range != Vector2.ZERO:
		pitch = randf_range(s.pitch_range.x, s.pitch_range.y)
	elif entry:
		pitch = entry.pitch()
	p.set(&"pitch_scale", pitch)
	if kind == SPACE:
		var p3 := p as AudioStreamPlayer3D
		if entry:
			p3.max_distance = entry.max_distance
			p3.unit_size = entry.unit_size
			p3.attenuation_model = entry.attenuation
		if s.follow_target is Node3D:
			p3.global_position = (s.follow_target as Node3D).global_position
		elif s.position3d != null:
			p3.global_position = s.position3d
	elif kind == FLAT:
		(p as AudioStreamPlayer2D).global_position = s.position2d
	p.set(&"volume_db", SILENT if s.fade_in_time > 0.0 else base)
	p.set(&"stream_paused", false)
	p.call(&"play", s.start_at)
	if s.fade_in_time > 0.0:
		create_tween().tween_property(p, ^"volume_db", base, s.fade_in_time)
	var looped := s.looping == 1 or (s.looping == -1 and entry != null and entry.loop)
	_info[p] = {"owner": s, "id": s.id, "loop": looped, "kind": kind, "started": _clock, "stopping": false, "priority": entry.priority if entry else 5}
	_count[s.id] = int(_count.get(s.id, 0)) + 1
	_last_play[s.id] = _clock
	s.voice = p
	return p


func _make(kind: int) -> Node:
	var p: Node
	match kind:
		FLAT:
			p = AudioStreamPlayer2D.new()
		SPACE:
			p = AudioStreamPlayer3D.new()
		_:
			p = AudioStreamPlayer.new()
	p.name = "Voice%d_%d" % [kind, _made[kind]]
	_made[kind] += 1
	add_child(p)
	p.connect(&"finished", _on_finished.bind(p))
	return p


func _acquire(kind: int, priority: int) -> Node:
	if not _free[kind].is_empty():
		return _free[kind].pop_back()
	if _made[kind] < LIMIT:
		return _make(kind)
	var victim: Node = null
	for p: Node in _info:
		var info: Dictionary = _info[p]
		if int(info["kind"]) == kind and int(info["priority"]) <= priority and (victim == null or float(info["started"]) < float(_info[victim]["started"])):
			victim = p
	if victim == null:
		return null
	_stop_now(victim)
	return _free[kind].pop_back()


func _oldest_of(id: StringName) -> Node:
	var best: Node = null
	for p: Node in _info:
		if _info[p]["id"] == id and (best == null or float(_info[p]["started"]) < float(_info[best]["started"])):
			best = p
	return best


func _on_finished(p: Node) -> void:
	if not _info.has(p):
		return
	if bool(_info[p]["loop"]) and not bool(_info[p]["stopping"]):
		p.call(&"play", 0.0)
		return
	_stop_now(p)


func _stop_now(p: Node) -> void:
	if p == null or not _info.has(p):
		return
	var info: Dictionary = _info[p]
	_info.erase(p)
	p.call(&"stop")
	p.set(&"stream", null)
	var id: StringName = info["id"]
	_count[id] = maxi(int(_count.get(id, 1)) - 1, 0)
	_free[int(info["kind"])].append(p)
	var who: Sound = info["owner"]
	if who and who.done.is_valid():
		who.done.call()


func _process(delta: float) -> void:
	_clock += delta
	for p: Node in _info:
		var who: Sound = _info[p]["owner"]
		if who and is_instance_valid(who.follow_target) and who.follow_target is Node3D:
			(p as Node3D).global_position = (who.follow_target as Node3D).global_position
