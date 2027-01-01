extends RefCounted
## Only the collision polygons of this block are split. Keep the plot closed
## to generic planting and furniture, and keep it hidden on the street map.
const TOP_W := Vector2(491.15,465.29)
const TOP_E := Vector2(496.12,466.21)
const LOW_W := Vector2(474.04,496.21)
const LOW_E := Vector2(479.55,497.37)
const CORNER := Vector2(468.57,495.09)

static func passage(outlines: Array) -> Array:
	for i in outlines.size():
		var ring: PackedVector2Array = outlines[i]
		if ring.size()!=12 or ring[4].distance_squared_to(CORNER)>.04 or ring[1].distance_squared_to(TOP_W)>.04:
			continue
		var rings := outlines.duplicate()
		var west := ring.slice(1,5)
		west.append_array(PackedVector2Array([LOW_W,Vector2(474.2,495.42),Vector2(469.6,494.45),
			Vector2(476.3,475.44),Vector2(488.68,478.58),Vector2(490.58,470.23)]))
		var east := ring.slice(5)
		east.append_array(PackedVector2Array([TOP_E,Vector2(495.98,466.8),Vector2(502.95,468.42),
			Vector2(500.82,477.47),Vector2(498.34,486.8),Vector2(487.22,484.3),
			Vector2(481.18,488.79),LOW_E]))
		rings[i]=west
		rings.append(east)
		return rings
	return outlines

