# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/SkyTime/SkyPhaseStateMachine.gd
@tool
class_name SkyPhaseStateMachine
extends RefCounted

enum Phase {
	DAWN,
	NOON,
	DUSK,
	NIGHT,
	DEEP_NIGHT,
}

enum SubPhase {
	EARLY,
	MID,
	LATE,
}

var phase_durations: Array[float] = [5400.0, 5400.0, 5400.0, 5400.0, 5400.0]
var cycle_time: float = 0.0
var current_phase: int = Phase.DAWN
var current_subphase: int = SubPhase.EARLY
var phase_progress: float = 0.0
var subphase_progress: float = 0.0
var current_day: int = 0

var _triggered_milestones: Dictionary = {}
var _last_phase: int = -1
var _last_subphase: int = -1

const MILESTONES: Dictionary = {
	Phase.DAWN: [
		{"name": "first_light", "at": 0.05},
		{"name": "horizon_glow", "at": 0.30},
		{"name": "sun_rising", "at": 0.55},
		{"name": "full_dawn", "at": 0.85},
	],
	Phase.NOON: [
		{"name": "morning_peak", "at": 0.20},
		{"name": "midday", "at": 0.50},
		{"name": "afternoon_warm", "at": 0.80},
	],
	Phase.DUSK: [
		{"name": "golden_hour", "at": 0.15},
		{"name": "horizon_burn", "at": 0.45},
		{"name": "sun_setting", "at": 0.70},
		{"name": "twilight_blue", "at": 0.92},
	],
	Phase.NIGHT: [
		{"name": "stars_appear", "at": 0.10},
		{"name": "milky_way_visible","at": 0.35},
		{"name": "moon_rising", "at": 0.55},
		{"name": "deep_night_warmup","at": 0.90},
	],
	Phase.DEEP_NIGHT: [
		{"name": "carousel_arm", "at": 0.05},
		{"name": "carousel_active", "at": 0.20},
		{"name": "carousel_peak", "at": 0.50},
		{"name": "carousel_fade", "at": 0.85},
		{"name": "predawn_hint", "at": 0.95},
	],
}

var total_cycle_seconds: float:
	get:
		var total: float = 0.0
		for d in phase_durations:
			total += d
		return total


func set_phase_durations(new_durations: Array[float]) -> void:
	var old_phase := current_phase
	var old_progress := phase_progress
	phase_durations = new_durations

	var accumulated: float = 0.0
	for i in range(old_phase):
		accumulated += phase_durations[i]
	cycle_time = accumulated + old_progress * phase_durations[old_phase]

	var dummy: Array[String] = []
	_recalculate_state(dummy)


func advance(delta_scaled: float) -> Array[String]:
	var triggered: Array[String] = []
	if delta_scaled <= 0.0:
		_recalculate_state(triggered)
		return triggered

	cycle_time += delta_scaled
	var cycle_total := total_cycle_seconds

	if cycle_time >= cycle_total:
		var n_wraps: int = int(cycle_time / cycle_total)
		cycle_time = fposmod(cycle_time, cycle_total)
		current_day += n_wraps
		_triggered_milestones.clear()

	_recalculate_state(triggered)
	return triggered


func goto_phase(phase: int, sub: int = SubPhase.EARLY, progress_within_sub: float = 0.0) -> void:
	phase = clampi(phase, 0, Phase.size() - 1)
	sub = clampi(sub, 0, SubPhase.size() - 1)
	progress_within_sub = clampf(progress_within_sub, 0.0, 1.0)

	var sub_size: float = phase_durations[phase] / float(SubPhase.size())
	var time_in_phase: float = float(sub) * sub_size + progress_within_sub * sub_size

	var accumulated: float = 0.0
	for i in range(phase):
		accumulated += phase_durations[i]

	cycle_time = accumulated + time_in_phase
	_triggered_milestones.clear()
	_mark_past_milestones_as_triggered()

	var dummy: Array[String] = []
	_recalculate_state(dummy)


func set_from_day_time(day_time: float) -> void:
	cycle_time = clampf(day_time, 0.0, 1.0) * total_cycle_seconds
	_triggered_milestones.clear()
	_mark_past_milestones_as_triggered()
	var dummy: Array[String] = []
	_recalculate_state(dummy)


func _mark_past_milestones_as_triggered() -> void:
	var phase_idx: int = 0
	var accumulated: float = 0.0
	for i in range(phase_durations.size()):
		var d := phase_durations[i]
		if cycle_time < accumulated + d:
			phase_idx = i
			break
		accumulated += d

	phase_idx = clampi(phase_idx, 0, Phase.size() - 1)
	var time_in_phase: float = cycle_time - accumulated
	var progress: float = clampf(time_in_phase / phase_durations[phase_idx], 0.0, 1.0)

	for p in range(phase_idx):
		if MILESTONES.has(p):
			for ms in MILESTONES[p]:
				_triggered_milestones["%d:%s" % [p, ms["name"]]] = true

	if MILESTONES.has(phase_idx):
		for ms in MILESTONES[phase_idx]:
			if ms["at"] <= progress:
				_triggered_milestones["%d:%s" % [phase_idx, ms["name"]]] = true


func get_day_time() -> float:
	var total := total_cycle_seconds
	if total <= 0.001:
		return 0.0
	return cycle_time / total


func get_phase_weights() -> Array[float]:
	var weights: Array[float] = []
	weights.resize(Phase.size())
	for i in range(Phase.size()):
		weights[i] = 0.0

	var total := total_cycle_seconds
	var accumulated: float = 0.0

	for i in range(Phase.size()):
		var duration := phase_durations[i]
		var center: float = accumulated + duration * 0.5
		var blend_band: float = duration * 0.15
		var half: float = duration * 0.5 + blend_band
		var d: float = absf(cycle_time - center)
		d = minf(d, total - d)
		var w: float = smoothstep(half, half - blend_band, d)
		weights[i] = w
		accumulated += duration

	var s: float = 0.0
	for w in weights:
		s += w
	if s > 0.001:
		var inv: float = 1.0 / s
		for i in range(weights.size()):
			weights[i] *= inv
	else:
		weights[Phase.DAWN] = 1.0

	return weights


func phase_name(p: int) -> String:
	match p:
		Phase.DAWN:
			return "Dawn"
		Phase.NOON:
			return "Noon"
		Phase.DUSK:
			return "Dusk"
		Phase.NIGHT:
			return "Night"
		Phase.DEEP_NIGHT:
			return "DeepNight"
	return "Unknown"


func subphase_name(s: int) -> String:
	match s:
		SubPhase.EARLY:
			return "Early"
		SubPhase.MID:
			return "Mid"
		SubPhase.LATE:
			return "Late"
	return "Unknown"


func current_phase_name() -> String:
	return phase_name(current_phase)


func current_subphase_name() -> String:
	return subphase_name(current_subphase)


func current_full_state_name() -> String:
	return "%s/%s" % [current_phase_name(), current_subphase_name()]


func _recalculate_state(triggered_out: Array[String]) -> void:
	var phase_idx: int = 0
	var accumulated: float = 0.0
	for i in range(phase_durations.size()):
		var d := phase_durations[i]
		if cycle_time < accumulated + d:
			phase_idx = i
			break
		accumulated += d

	phase_idx = clampi(phase_idx, 0, Phase.size() - 1)
	current_phase = phase_idx

	var time_in_phase: float = cycle_time - accumulated
	phase_progress = clampf(time_in_phase / phase_durations[phase_idx], 0.0, 1.0)

	var sub_size: float = phase_durations[phase_idx] / float(SubPhase.size())
	var sub_idx: int = int(time_in_phase / sub_size)
	sub_idx = clampi(sub_idx, 0, SubPhase.size() - 1)
	current_subphase = sub_idx

	var time_in_sub: float = time_in_phase - float(sub_idx) * sub_size
	subphase_progress = clampf(time_in_sub / sub_size, 0.0, 1.0)

	if MILESTONES.has(current_phase):
		var ms_list: Array = MILESTONES[current_phase]
		for ms in ms_list:
			var key: String = "%d:%s" % [current_phase, ms["name"]]
			if _triggered_milestones.has(key):
				continue
			if phase_progress >= ms["at"]:
				_triggered_milestones[key] = true
				triggered_out.append(ms["name"])


func consume_transitions() -> Array[bool]:
	var phase_changed: bool = (_last_phase != current_phase)
	var sub_changed: bool = (_last_subphase != current_subphase or phase_changed)
	_last_phase = current_phase
	_last_subphase = current_subphase
	return [phase_changed, sub_changed]
