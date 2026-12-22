extends "res://scripts/obra.gd"
## Las bombillas, los bastones y el fuego del horno conservan su emisión.
## Solo se revisan las piezas nuevas al construir cada grupo del desfile.
func _commit_merged(node: Node) -> void:
	var first := node.get_child_count()
	super._commit_merged(node)
	for i in range(first,node.get_child_count()):
		var part := node.get_child(i) as MeshInstance3D
		if part==null: continue
		var mat := part.material_override as StandardMaterial3D
		if mat!=null and mat.emission_enabled:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
