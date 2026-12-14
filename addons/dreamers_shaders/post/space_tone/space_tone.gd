# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), World/Space/Scripts/space_tone.gd
@tool
class_name SpaceToneEffect
extends CompositorEffect

@export var white := 3.2
@export_range(0.0, 1.0) var whiten := 0.2
@export_range(0.0, 1.0) var vignette := 0.28
@export var bloom_threshold := 1.0
@export var bloom_weights := Vector4(0.3, 0.25, 0.22, 0.15)
@export var bloom_sigmas := Vector4(3.0, 10.0, 28.0, 70.0)
@export var reference_width := 1920.0

var _rd: RenderingDevice
var _blur_shader: RID
var _blur_pipeline: RID
var _tone_shader: RID
var _tone_pipeline: RID
var _sampler: RID
var _levels: Array[RID] = []
var _temps: Array[RID] = []
var _sizes: Array[Vector2i] = []
var _base := Vector2i.ZERO

func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	_rd = RenderingServer.get_rendering_device()
	RenderingServer.call_on_render_thread(_setup)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_rd):
		for r: RID in _levels + _temps + [_blur_pipeline, _blur_shader, _tone_pipeline, _tone_shader, _sampler]:
			if r.is_valid():
				_rd.free_rid(r)

func _setup() -> void:
	if _rd == null:
		return
	_blur_shader = _rd.shader_create_from_spirv((load("res://addons/dreamers_shaders/post/space_tone/space_tone_blur.glsl") as RDShaderFile).get_spirv())
	_blur_pipeline = _rd.compute_pipeline_create(_blur_shader)
	_tone_shader = _rd.shader_create_from_spirv((load("res://addons/dreamers_shaders/post/space_tone/space_tone.glsl") as RDShaderFile).get_spirv())
	_tone_pipeline = _rd.compute_pipeline_create(_tone_shader)
	var ss := RDSamplerState.new()
	ss.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	ss.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	ss.repeat_u = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	ss.repeat_v = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	_sampler = _rd.sampler_create(ss)

func _free_levels() -> void:
	for r: RID in _levels + _temps:
		if r.is_valid():
			_rd.free_rid(r)
	_levels.clear()
	_temps.clear()
	_sizes.clear()

func _texture(size: Vector2i) -> RID:
	var tf := RDTextureFormat.new()
	tf.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
	tf.width = size.x
	tf.height = size.y
	tf.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
	return _rd.texture_create(tf, RDTextureView.new())

func _ensure(size: Vector2i) -> void:
	if size == _base and _levels.size() == 4:
		return
	_free_levels()
	_base = size
	var s := size
	for _i in 4:
		s = Vector2i(maxi(s.x >> 1, 1), maxi(s.y >> 1, 1))
		_sizes.append(s)
		_levels.append(_texture(s))
		_temps.append(_texture(s))

func _uniform(type: int, binding: int, ids: Array) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = type
	u.binding = binding
	for id: RID in ids:
		u.add_id(id)
	return u

func _render_callback(callback_type: int, render_data: RenderData) -> void:
	if _rd == null or not _tone_pipeline.is_valid() or callback_type != EFFECT_CALLBACK_TYPE_POST_TRANSPARENT:
		return
	var buffers := render_data.get_render_scene_buffers() as RenderSceneBuffersRD
	if buffers == null:
		return
	var size := buffers.get_internal_size()
	if size.x == 0 or size.y == 0:
		return
	_ensure(size)
	var scale := float(size.x) / reference_width
	for view in buffers.get_view_count():
		var color := buffers.get_color_layer(view)
		_blur(color, _levels[0], _sizes[0], 0.0, 0.0)
		for k in range(1, 4):
			_blur(_levels[k - 1], _levels[k], _sizes[k], 1.0, 0.0)
		for k in 4:
			var sigma := maxf(bloom_sigmas[k] * scale / float(1 << (k + 1)), 0.5)
			_blur(_levels[k], _temps[k], _sizes[k], 2.0, sigma)
			_blur(_temps[k], _levels[k], _sizes[k], 3.0, sigma)
		var uset := UniformSetCacheRD.get_cache(_tone_shader, 0, [
			_uniform(RenderingDevice.UNIFORM_TYPE_IMAGE, 0, [color]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 1, [_sampler, _levels[0]]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 2, [_sampler, _levels[1]]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 3, [_sampler, _levels[2]]),
			_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 4, [_sampler, _levels[3]]),
		])
		var pc := PackedFloat32Array([size.x, size.y, white, whiten, bloom_weights.x, bloom_weights.y, bloom_weights.z, bloom_weights.w, vignette, 0.0, 0.0, 0.0])
		_dispatch(_tone_pipeline, uset, pc, size)

func _blur(src: RID, dst: RID, size: Vector2i, mode: float, sigma: float) -> void:
	var uset := UniformSetCacheRD.get_cache(_blur_shader, 0, [
		_uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 0, [_sampler, src]),
		_uniform(RenderingDevice.UNIFORM_TYPE_IMAGE, 1, [dst]),
	])
	_dispatch(_blur_pipeline, uset, PackedFloat32Array([size.x, size.y, mode, bloom_threshold, sigma, 0.0, 0.0, 0.0]), size)

func _dispatch(pipeline: RID, uset: RID, pc: PackedFloat32Array, size: Vector2i) -> void:
	var bytes := pc.to_byte_array()
	var list := _rd.compute_list_begin()
	_rd.compute_list_bind_compute_pipeline(list, pipeline)
	_rd.compute_list_bind_uniform_set(list, uset, 0)
	_rd.compute_list_set_push_constant(list, bytes, bytes.size())
	_rd.compute_list_dispatch(list, (size.x + 7) >> 3, (size.y + 7) >> 3, 1)
	_rd.compute_list_end()
