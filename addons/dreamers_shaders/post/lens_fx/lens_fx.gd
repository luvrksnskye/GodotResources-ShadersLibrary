# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), World/Ark/Scripts/ark_lens_fx.gd
@tool
class_name LensFxEffect
extends CompositorEffect

@export var sun_direction := Vector3(0.88, 0.36, -0.3)
@export_range(0.0, 3.0) var rays := 0.9
@export_range(0.0, 3.0) var flare := 1.0
@export var threshold := 1.4
@export_range(0.8, 1.0) var decay := 0.965
@export_range(0.0, 1.0) var vignette := 0.35
@export_range(0.0, 0.2) var grain := 0.04

var _rd: RenderingDevice
var _shader: RID
var _pipeline: RID
var _sampler: RID
var _temp: RID
var _temp_size := Vector2i.ZERO

func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	_rd = RenderingServer.get_rendering_device()
	RenderingServer.call_on_render_thread(_setup)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _rd:
		for r: RID in [_temp, _pipeline, _shader, _sampler]:
			if r.is_valid():
				_rd.free_rid(r)

func _setup() -> void:
	if _rd == null:
		return
	var file := load("res://addons/dreamers_shaders/post/lens_fx/lens_fx.glsl") as RDShaderFile
	_shader = _rd.shader_create_from_spirv(file.get_spirv())
	_pipeline = _rd.compute_pipeline_create(_shader)
	var ss := RDSamplerState.new()
	ss.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	ss.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	ss.repeat_u = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	ss.repeat_v = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	_sampler = _rd.sampler_create(ss)

func _ensure_temp(size: Vector2i) -> void:
	if _temp.is_valid() and _temp_size == size:
		return
	if _temp.is_valid():
		_rd.free_rid(_temp)
	var tf := RDTextureFormat.new()
	tf.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
	tf.width = size.x
	tf.height = size.y
	tf.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
	_temp = _rd.texture_create(tf, RDTextureView.new())
	_temp_size = size

func _uniform(type: int, binding: int, ids: Array) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = type
	u.binding = binding
	for id: RID in ids:
		u.add_id(id)
	return u

func _render_callback(callback_type: int, render_data: RenderData) -> void:
	if _rd == null or not _pipeline.is_valid() or callback_type != EFFECT_CALLBACK_TYPE_POST_TRANSPARENT:
		return
	var buffers := render_data.get_render_scene_buffers() as RenderSceneBuffersRD
	var scene := render_data.get_render_scene_data()
	if buffers == null or scene == null:
		return
	var size := buffers.get_internal_size()
	if size.x == 0 or size.y == 0:
		return
	var half := Vector2i(maxi(size.x >> 1, 1), maxi(size.y >> 1, 1))
	_ensure_temp(half)
	var cam := scene.get_cam_transform()
	var proj := scene.get_cam_projection()
	var sun := sun_direction.normalized()
	var sun_view := cam.basis.inverse() * sun
	var sun_uv := Vector2(-1, -1)
	var sun_on := 0.0
	if sun_view.z < 0.0:
		var clip := proj * Vector4(sun_view.x, sun_view.y, sun_view.z, 0.0)
		if absf(clip.w) > 0.00001:
			var ndc := Vector2(clip.x, clip.y) / clip.w
			sun_uv = Vector2(ndc.x * 0.5 + 0.5, 0.5 - ndc.y * 0.5)
			var edge := maxf(absf(ndc.x), absf(ndc.y))
			sun_on = clampf(1.6 - edge, 0.0, 1.0)
	var t := float(Time.get_ticks_msec()) * 0.001
	for view in buffers.get_view_count():
		var color := buffers.get_color_layer(view)
		var depth := buffers.get_depth_layer(view)
		var set_a := UniformSetCacheRD.get_cache(_shader, 0, [
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 0, [_sampler, color]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 1, [_sampler, depth]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 2, [_sampler, depth]),
			_uniform(RenderingDevice.UNIFORM_TYPE_IMAGE, 3, [_temp]),
		])
		_dispatch(set_a, half, sun_uv, 0.0, sun_on, t, float(size.x) / float(size.y))
		var set_b := UniformSetCacheRD.get_cache(_shader, 0, [
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 0, [_sampler, depth]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 1, [_sampler, depth]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 2, [_sampler, _temp]),
			_uniform(RenderingDevice.UNIFORM_TYPE_IMAGE, 3, [color]),
		])
		_dispatch(set_b, size, sun_uv, 1.0, sun_on, t, float(size.x) / float(size.y))

func _dispatch(uset: RID, size: Vector2i, sun_uv: Vector2, mode: float, sun_on: float, t: float, aspect: float) -> void:
	var pc := PackedFloat32Array([size.x, size.y, sun_uv.x, sun_uv.y, mode, sun_on, rays, flare, threshold, decay, vignette, grain, t, aspect, 0.0, 0.0])
	var bytes := pc.to_byte_array()
	var list := _rd.compute_list_begin()
	_rd.compute_list_bind_compute_pipeline(list, _pipeline)
	_rd.compute_list_bind_uniform_set(list, uset, 0)
	_rd.compute_list_set_push_constant(list, bytes, bytes.size())
	_rd.compute_list_dispatch(list, (size.x + 7) >> 3, (size.y + 7) >> 3, 1)
	_rd.compute_list_end()
