@tool
extends EditorPlugin
# Hands Starhold's own Android plugin (bin/StarholdNative.aar, built from android_plugin/ by
# tools/dev/build_native.sh) to Godot's Gradle build when exporting for Android. Editor only: nothing here
# runs in the game. The game reaches the plugin through native.gd (Engine.get_singleton("StarholdNative")).

var _export: StarholdNativeExport

func _enter_tree() -> void:
	_export = StarholdNativeExport.new()
	add_export_plugin(_export)

func _exit_tree() -> void:
	remove_export_plugin(_export)
	_export = null

class StarholdNativeExport extends EditorExportPlugin:
	const NAME := "StarholdNative"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	# (paths are relative to res://addons/)
	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["starhold_native/bin/StarholdNative.aar"])

	func _get_name() -> String:
		return NAME
