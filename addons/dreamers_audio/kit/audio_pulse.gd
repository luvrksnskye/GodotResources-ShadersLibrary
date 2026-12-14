# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/Audio/kit/audio_pulse.gd
class_name AudioPulse
extends Node

signal beat

const LOW_HZ := Vector2(30.0, 160.0)

@export var fallback_bpm := 128.0

var value := 0.0
var level := 0.0
var beats := 0
var _analyzer: AudioEffectSpectrumAnalyzerInstance
var _avg := 0.0
var _since := 10.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bus := AudioServer.get_bus_index(&"Music")
	if bus < 0:
		return
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectSpectrumAnalyzer:
			_analyzer = AudioServer.get_bus_effect_instance(bus, i) as AudioEffectSpectrumAnalyzerInstance
			return
	var fx := AudioEffectSpectrumAnalyzer.new()
	fx.buffer_length = 0.1
	AudioServer.add_bus_effect(bus, fx)
	_analyzer = AudioServer.get_bus_effect_instance(bus, AudioServer.get_bus_effect_count(bus) - 1) as AudioEffectSpectrumAnalyzerInstance


func listening() -> bool:
	return _analyzer != null and AudioKit.current != null and AudioKit.current.music.active


func _process(delta: float) -> void:
	_since += delta
	var hit := false
	if listening():
		var m := _analyzer.get_magnitude_for_frequency_range(LOW_HZ.x, LOW_HZ.y).length()
		level = clampf(m * 6.0, 0.0, 1.0)
		_avg = lerpf(_avg, m, clampf(delta * 3.0, 0.0, 1.0))
		hit = m > _avg * 1.35 and m > 0.01 and _since > 0.22
	else:
		level = 0.0
		hit = _since >= 60.0 / fallback_bpm
	if hit:
		_since = 0.0
		beats += 1
		value = 1.0
		beat.emit()
	value = maxf(value - delta * 4.5, 0.0)
