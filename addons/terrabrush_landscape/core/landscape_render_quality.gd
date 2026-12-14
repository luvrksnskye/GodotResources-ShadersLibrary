# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_render_quality.gd
class_name LandscapeRenderQuality
extends RefCounted

const AUTHORED := &"_landscape_authored"


static func apply(tree: SceneTree) -> void:
	if tree == null or Engine.is_editor_hint():
		return
	var level := Landscape.get_quality()
	for env_node in tree.root.find_children("*", "WorldEnvironment", true, false):
		var env: Environment = env_node.environment
		if env != null:
			_apply_environment(env, level)
	for light in tree.root.find_children("*", "DirectionalLight3D", true, false):
		_apply_light(light, level)
	RenderingServer.gi_set_use_half_resolution(level < Landscape.Quality.ULTRA or bool(ProjectSettings.get_setting("rendering/global_illumination/gi/use_half_resolution", false)))
	var atlas := int(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size", 4096))
	RenderingServer.directional_shadow_atlas_set_size(mini(atlas, 2048) if level == Landscape.Quality.LOW else atlas, true)


static func _apply_environment(env: Environment, level: int) -> void:
	if not env.has_meta(AUTHORED):
		env.set_meta(AUTHORED, {"sdfgi": env.sdfgi_enabled, "cascades": env.sdfgi_cascades, "glow": env.glow_enabled, "radiance": env.sky.radiance_size if env.sky != null else Sky.RADIANCE_SIZE_256})
	var a: Dictionary = env.get_meta(AUTHORED)
	env.sdfgi_enabled = a.sdfgi and level >= Landscape.Quality.HIGH
	env.sdfgi_cascades = mini(a.cascades, 2) if level == Landscape.Quality.HIGH else a.cascades
	env.glow_enabled = a.glow and level >= Landscape.Quality.MEDIUM
	if env.sky != null:
		var sizes := [Sky.RADIANCE_SIZE_32, Sky.RADIANCE_SIZE_64, Sky.RADIANCE_SIZE_128, a.radiance]
		env.sky.radiance_size = mini(sizes[level], a.radiance)


static func _apply_light(light: DirectionalLight3D, level: int) -> void:
	if not light.has_meta(AUTHORED):
		light.set_meta(AUTHORED, {"mode": light.directional_shadow_mode, "distance": light.directional_shadow_max_distance})
	var a: Dictionary = light.get_meta(AUTHORED)
	if level <= Landscape.Quality.MEDIUM:
		light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if a.mode != DirectionalLight3D.SHADOW_ORTHOGONAL else a.mode
		light.directional_shadow_max_distance = minf(a.distance, float(Landscape.by_quality([50.0, 70.0, 0.0, 0.0])))
	else:
		light.directional_shadow_mode = a.mode
		light.directional_shadow_max_distance = a.distance
