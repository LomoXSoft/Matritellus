extends SceneTree
## Godot --headless --script <this file> -- <absolute path to the Play AAB>
## Validate the actual compressed mip chains against Godot's Image layout.
## This counts package payloads, not textures resident at any given time.

func _init() -> void:
	var archive := ZIPReader.new()
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or archive.open(args[0]) != OK:
		push_error("Expected a readable Android bundle")
		quit(1)
		return
	var count := 0
	var skipped := 0
	var saved := 0
	var failed := 0
	var kept := 0
	for path in archive.get_files():
		if not path.ends_with(".ctex"):
			continue
		var data := archive.read_file(path)
		if data.size() < 52 or data.slice(0, 4).get_string_from_ascii() != "GST2":
			failed += 1
			continue
		var name := path.get_file().to_lower()
		var w := data.decode_u16(40)
		var h := data.decode_u16(42)
		var mips := data.decode_u32(44)
		var fmt := data.decode_u32(48)
		if data.decode_u32(36) != 0 or w < 128 or h < 128 or mips <= 1 or "colormap" in name or "palette" in name or name.begins_with("edison_") or fmt not in [
				Image.FORMAT_ETC2_RGB8, Image.FORMAT_ETC2_RGBA8, Image.FORMAT_ETC2_RG11, Image.FORMAT_ASTC_4x4]:
			skipped += 1
			continue
		var full := Image.create_from_data(w, h, true, fmt, data.slice(52))
		if full == null or full.is_empty() or full.get_mipmap_count() != mips:
			push_error(path)
			failed += 1
			continue
		var offset := full.get_mipmap_offset(1)
		var smaller := Image.create_from_data(w >> 1, h >> 1, true, fmt, data.slice(52 + offset))
		if smaller == null or smaller.is_empty() or smaller.get_mipmap_count() != mips - 1:
			push_error(path)
			failed += 1
			continue
		for i in mips:
			if smaller.get_mipmap_offset(i) + offset != full.get_mipmap_offset(i + 1):
				push_error(path)
				failed += 1
				break
		saved += offset
		kept += smaller.get_data_size()
		count += 1
	archive.close()
	print("CTEX checked=%d unchanged=%d excluded_bytes=%d kept_bytes=%d failed=%d" % [count, skipped, saved, kept, failed])
	quit(0 if count > 0 and failed == 0 else 1)
