# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/audio_manager.gd
extends Node

const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC: StringName = &"Music"
const BUS_AMBIENCE: StringName = &"Ambience"
const BUS_SFX: StringName = &"SFX"
const BUS_VOICE: StringName = &"Voice"
const BUS_UI: StringName = &"UI"

@export var sfx_bank: SoundBank
@export var ui_bank: SoundBank
@export var world_music: MusicPalette
@export var library: AudioLibrary

var music: MusicDirector
var ambience: AmbienceDirector
var kit: AudioKit
var pulse: AudioPulse

var _ui_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()

	_ui_player = _make_poly_player(BUS_UI)
	_sfx_player = _make_poly_player(BUS_SFX)
	_voice_player = _make_poly_player(BUS_VOICE)

	music = MusicDirector.new()
	music.name = "MusicDirector"
	music.palette = world_music
	add_child(music)

	ambience = AmbienceDirector.new()
	ambience.name = "AmbienceDirector"
	add_child(ambience)

	if library == null:
		library = AudioLibrary.load_default()
	kit = AudioKit.new()
	kit.name = "AudioKit"
	kit.library = library
	add_child(kit)

	pulse = AudioPulse.new()
	pulse.name = "AudioPulse"
	add_child(pulse)


func play(id: StringName) -> Sound:
	return Sound.of(id).play()


func sound(id: StringName) -> Sound:
	return Sound.of(id)


func play_at(id: StringName, pos: Vector3) -> Sound:
	return Sound.of(id).at(pos).play()


func outputs() -> PackedStringArray:
	var out: PackedStringArray = []
	for i in AudioServer.bus_count:
		out.append(AudioServer.get_bus_name(i))
	return out


func play_ui(id: StringName) -> void:
	_play_from_bank(ui_bank, id, _ui_player)


func play_sfx(id: StringName) -> void:
	_play_from_bank(sfx_bank, id, _sfx_player)


func play_blip(voice: CharacterVoice) -> void:
	if voice == null or voice.blip == null:
		return
	var playback: AudioStreamPlaybackPolyphonic = _get_playback(_voice_player)
	if playback == null:
		return
	playback.play_stream(voice.blip, 0.0, voice.volume_db,
			voice.get_random_pitch(), AudioServer.PLAYBACK_TYPE_DEFAULT, voice.bus)


func play_sfx_3d(id: StringName, global_pos: Vector3, parent: Node = null) -> AudioStreamPlayer3D:
	if sfx_bank == null:
		return null
	var fx: SoundEffect = sfx_bank.get_effect(id)
	if fx == null:
		return null
	return play_3d(fx, global_pos, parent)


func play_3d(effect: SoundEffect, global_pos: Vector3, parent: Node = null) -> AudioStreamPlayer3D:
	if effect == null or effect.stream == null:
		return null

	var host: Node = parent
	if host == null:
		host = get_tree().current_scene
	if host == null:
		return null

	var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	player.stream = effect.stream
	player.bus = effect.bus
	player.volume_db = effect.volume_db
	player.pitch_scale = effect.get_random_pitch()
	player.max_distance = effect.max_distance
	player.unit_size = effect.unit_size
	player.attenuation_model = effect.attenuation
	host.add_child(player)
	player.global_position = global_pos
	player.finished.connect(player.queue_free)
	player.play()
	return player


func push_music(track: MusicTrack) -> void:
	if music != null:
		music.push_override(track)


func pop_music() -> void:
	if music != null:
		music.pop_override()


func clear_music_overrides() -> void:
	if music != null:
		music.clear_overrides()


func set_bus_volume(bus: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus)
	if idx < 0:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(linear, 0.0001, 1.0)))


func get_bus_volume(bus: StringName) -> float:
	var idx: int = AudioServer.get_bus_index(bus)
	if idx < 0:
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(idx))


func set_bus_muted(bus: StringName, muted: bool) -> void:
	var idx: int = AudioServer.get_bus_index(bus)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, muted)


func is_bus_muted(bus: StringName) -> bool:
	var idx: int = AudioServer.get_bus_index(bus)
	if idx < 0:
		return false
	return AudioServer.is_bus_mute(idx)


func _play_from_bank(bank: SoundBank, id: StringName, player: AudioStreamPlayer) -> void:
	if bank == null:
		return
	var fx: SoundEffect = bank.get_effect(id)
	if fx == null or fx.stream == null:
		return
	var playback: AudioStreamPlaybackPolyphonic = _get_playback(player)
	if playback == null:
		return
	playback.play_stream(fx.stream, 0.0, fx.volume_db,
			fx.get_random_pitch(), AudioServer.PLAYBACK_TYPE_DEFAULT, fx.bus)


func _get_playback(player: AudioStreamPlayer) -> AudioStreamPlaybackPolyphonic:
	if player == null:
		return null
	if not player.playing:
		player.play()
	var playback: AudioStreamPlaybackPolyphonic = player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	return playback


func _ensure_buses() -> void:
	for bus: StringName in [BUS_MUSIC, BUS_AMBIENCE, BUS_SFX, BUS_VOICE, BUS_UI]:
		if AudioServer.get_bus_index(bus) >= 0:
			continue
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus)
		AudioServer.set_bus_send(idx, BUS_MASTER)


func _make_poly_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	var poly: AudioStreamPolyphonic = AudioStreamPolyphonic.new()
	poly.polyphony = 32
	player.stream = poly
	player.bus = bus
	add_child(player)
	return player
