# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Skye (@luvrksnskye)
# Part of GodotResources-ShadersLibrary, https://github.com/luvrksnskye/GodotResources-ShadersLibrary
# Origin: Dreamers Journey (Godot edition), addons/terrabrush/Landscape/Core/landscape_io.gd
@tool
class_name LandscapeIO
extends RefCounted

const HEIGHT_FILTERS := ["*.exr ; OpenEXR float heights", "*.r16, *.raw ; 16-bit RAW (Unreal, Gaea, World Machine)", "*.png ; 8-bit PNG preview"]
const IMPORT_HEIGHT_FILTERS := ["*.exr, *.hdr ; Float heights", "*.r16, *.raw ; 16-bit RAW", "*.png, *.jpg, *.jpeg, *.webp ; Normalized image"]
const WEIGHT_FILTERS := ["*.png ; Grayscale weightmap"]


static func export_heightmap(data: LandscapeData, path: String) -> Dictionary:
	var rect := data.grid_bounds(data.height_size)
	var rg := data.read(LandscapeData.Channel.HEIGHT, 0, rect)
	var heights := PackedFloat32Array()
	heights.resize(rect.size.x * rect.size.y)
	var lo := INF
	var hi := -INF
	for i in heights.size():
		heights[i] = rg[i * 2]
		lo = minf(lo, heights[i])
		hi = maxf(hi, heights[i])
	var span := maxf(hi - lo, 1e-5)
	var ext := path.get_extension().to_lower()
	var err := OK
	match ext:
		"exr":
			var image := Image.create_from_data(rect.size.x, rect.size.y, false, Image.FORMAT_RF, heights.to_byte_array())
			err = image.save_exr(path, true)
		"r16", "raw":
			var f := FileAccess.open(path, FileAccess.WRITE)
			if f == null:
				return {"error": FileAccess.get_open_error()}
			f.big_endian = false
			for v in heights:
				f.store_16(int(round((v - lo) / span * 65535.0)))
			f.close()
		_:
			var bytes := PackedByteArray()
			bytes.resize(heights.size())
			for i in heights.size():
				bytes[i] = int(round((heights[i] - lo) / span * 255.0))
			var image := Image.create_from_data(rect.size.x, rect.size.y, false, Image.FORMAT_L8, bytes)
			err = image.save_png(path)
	var info := {"width": rect.size.x, "height": rect.size.y, "min": lo, "max": hi, "cell": data.cell_size(data.height_size)}
	if ext != "exr":
		var meta := FileAccess.open(path.get_basename() + ".json", FileAccess.WRITE)
		if meta != null:
			meta.store_string(JSON.stringify(info, "\t"))
			meta.close()
	info["error"] = err
	return info


static func load_height_image(path: String, low: float, high: float) -> Image:
	var ext := path.get_extension().to_lower()
	var image: Image
	var normalized := true
	if ext == "r16" or ext == "raw":
		var bytes := FileAccess.get_file_as_bytes(path)
		var count := floori(bytes.size() / 2.0)
		var size := Vector2i.ONE * int(round(sqrt(count)))
		var meta_path := path.get_basename() + ".json"
		if FileAccess.file_exists(meta_path):
			var meta = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
			if meta is Dictionary and meta.has("width") and meta.has("height"):
				size = Vector2i(int(meta.width), int(meta.height))
		if size.x * size.y != count:
			return null
		var values := PackedFloat32Array()
		values.resize(count)
		for i in count:
			values[i] = float(bytes.decode_u16(i * 2)) / 65535.0
		image = Image.create_from_data(size.x, size.y, false, Image.FORMAT_RF, values.to_byte_array())
	else:
		image = Image.load_from_file(path)
		if image == null:
			return null
		if image.is_compressed():
			image.decompress()
		normalized = not (image.get_format() in [Image.FORMAT_RF, Image.FORMAT_RGF, Image.FORMAT_RGBF, Image.FORMAT_RGBAF, Image.FORMAT_RH, Image.FORMAT_RGH, Image.FORMAT_RGBH, Image.FORMAT_RGBAH])
		image.convert(Image.FORMAT_RF)
	if normalized:
		var values := image.get_data().to_float32_array()
		for i in values.size():
			values[i] = lerpf(low, high, values[i])
		image = Image.create_from_data(image.get_width(), image.get_height(), false, Image.FORMAT_RF, values.to_byte_array())
	return image


static func fit_to_grid(image: Image, size: Vector2i, filter := Image.INTERPOLATE_CUBIC) -> PackedFloat32Array:
	var copy := image.duplicate()
	if copy.get_size() != size:
		copy.resize(size.x, size.y, filter)
	return copy.get_data().to_float32_array()


static func export_weightmap(values: PackedFloat32Array, size: Vector2i, path: String) -> int:
	var bytes := PackedByteArray()
	bytes.resize(values.size())
	for i in values.size():
		bytes[i] = int(round(clampf(values[i], 0.0, 1.0) * 255.0))
	var image := Image.create_from_data(size.x, size.y, false, Image.FORMAT_L8, bytes)
	return image.save_png(path)


static func load_weightmap(path: String, size: Vector2i) -> PackedFloat32Array:
	var image := Image.load_from_file(path)
	if image == null:
		return PackedFloat32Array()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RF)
	return fit_to_grid(image, size, Image.INTERPOLATE_BILINEAR)
