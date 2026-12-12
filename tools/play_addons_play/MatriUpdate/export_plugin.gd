@tool
extends EditorPlugin
## Google Play's in-app updates (tools/play_update): only in the Google Play copy (android_copia.py --play).

var export_plugin: MatriUpdateExport

func _enter_tree():
	export_plugin = MatriUpdateExport.new()
	add_export_plugin(export_plugin)

func _exit_tree():
	remove_export_plugin(export_plugin)
	export_plugin = null

class MatriUpdateExport extends EditorExportPlugin:
	const NAME := "MatriUpdate"

	func _supports_platform(platform):
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(platform, debug):
		return PackedStringArray([NAME + "/bin/" + ("debug" if debug else "release") + "/" + NAME + ("-debug" if debug else "-release") + ".aar"])

	func _get_android_dependencies(platform, debug):
		return PackedStringArray(["com.google.android.play:app-update:2.1.0"])

	func _get_name():
		return NAME
