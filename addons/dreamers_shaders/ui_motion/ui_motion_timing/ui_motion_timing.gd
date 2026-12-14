# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), Core/UI/Motion/ui_motion.gd
extends RefCounted

const VIDEO_FPS := 33.0

static var reduce_motion := false

static func ramp(keys: Array, t: float) -> float:
	if keys.is_empty():
		return 0.0
	var first: Vector2 = keys[0]
	if t <= first.x:
		return first.y
	for i in range(1, keys.size()):
		var b: Vector2 = keys[i]
		if t <= b.x:
			var a: Vector2 = keys[i - 1]
			return lerpf(a.y, b.y, (t - a.x) / maxf(b.x - a.x, 0.0001))
	var last: Vector2 = keys[keys.size() - 1]
	return last.y

static func pose(keys: Array, t: float, rest: Variant = null) -> Variant:
	var out: Variant = rest
	for k: Array in keys:
		if t + 0.002 >= float(k[0]):
			out = k[1]
		else:
			break
	return out

static func frame_of(t: float, fps: float = VIDEO_FPS) -> float:
	return floorf(t * fps + 0.0001) / fps

static func reduced() -> bool:
	return reduce_motion

static func cubic_out(x: float) -> float:
	var y := 1.0 - clampf(x, 0.0, 1.0)
	return 1.0 - y * y * y
