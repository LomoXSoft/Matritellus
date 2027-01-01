## Dry plants on the bare ground (the user, 21 Nov 2026: "poner plantas secas sueltas, para que no quede todo tan plano").
## Tufts of dead grass and the odd dry bush on the earth of empty lots, verges and the edges of the town: thicker at
## the foot of walls and along the roadside, in loose patches elsewhere, as weeds grow. Never on a road or its
## pavement, inside a block of houses, on a lawn, a park, a vineyard or water, or on a place built by hand; and a ray
## down must meet the bare terrain itself (not a floor, a deck, a car). Fewer on the fields of bare earth and furrows.
##
## They are MultiMeshes, one per 64 m square and kind, not drawn from far (Parts._range, so the draw-distance option
## applies), with no shadow and nothing to bump into. The same ones every time (fixed seeds). They go in once the
## physics of the world is up, a slice at a time while the town is being built (a step of world.gd's).
##
## And trees (the user, 24 Nov 2026: "Las partes sin construir o de tierra son muy vacías, sin árboles ni matojos. No
## podríamos añadir unos pocos donde no haya solares ni construcciones"): now and then, on the open earth of the town's
## edges and verges, well clear of streets, walls and the map's own trees, an olive, an almond or a stand of umbrella
## pines (as at the north entrance), and among the dry tufts the odd grey-green shrub (retama, romero, coscoja). Never
## in a block (the solares are the Catastro's, inside the blocks), a field, a park or a place built by hand. The trees
## are the town's like the rest (world.gd add_trees: solid, felled by a car, back the next day).
##
## And along the Carretera Antigua de Madrid a Cádiz (the user, 24 Nov 2026): rows of shade trees planted in square
## tree pits (alcorques) along the outer edge of the lateral pavements wherever there are no adjacent constructions
## behind that side, clear of junctions, roundabouts, hand-built places and the north entrance sightline.
extends Node3D

const Parts = preload("res://scripts/parts.gd")

const CELL := 64.0          # the squares they are drawn in
const STEP := 6.4           # one candidate spot on a jittered grid this far apart (5 by 5 in each square of GRID)
const REACH := 2            # how many squares of GRID past the last block of houses they still grow (64 m)
const TREE_REACH := 4       # and the trees (128 m: the open land round the town is where it looked emptiest)
const FAR := 120.0          # not drawn past this (times the draw-distance option)
const ROAD_Y := -0.18       # (world.gd's: the drawn ground lies this far under the physics one)
const MADRID_CADIZ := "Carretera Antigua de Madrid a Cádiz"
const AVE_STEP := 14.0      # spacing of the shade trees along the old Madrid-Cádiz pavements (matches PNOA orthophotos)
const AVE_OFF := 1.38       # past the asphalt edge: outer edge of the 1.6 m pavement, clear of walkers at +0.9 m
const AVE_GAP := 9.5        # minimum gap from another tree

var world
var count := 0              # plants placed (for the self-test and --timing)
var avenue_trees := 0       # roadside shade trees along the Carretera Antigua de Madrid a Cádiz
var trees: Array = []       # the trees grown here: [x, z, kind, size, turn] (world.gd add_trees)
var ready_done := false

static func start(w) -> Node3D:
	var m = load("res://scripts/matojos.gd").new()
	m.name = "Matojos"
	m.world = w
	w.child_entered_tree.connect(m._child_in)      # (the world's children counted as they come and go: asking it how many it has
	w.child_exiting_tree.connect(m._child_out)     #  after one went makes Godot list them all again, 3 ms on a computer)
	if w.get_parent() != null:                     # (and the game's: the V.I.P.'s and the Recress's sets come to it after the list was made)
		w.get_parent().child_entered_tree.connect(m._child_in)
		w.get_parent().child_exiting_tree.connect(m._child_out)
	# They never move: with the project's physics interpolation on, each of the ~6000 squares cost ~0.1 ms to add on
	# Vulkan (Forward+/Mobile; not on GL Compatibility), 0.6 s on a computer and 7 s on a phone (6 Dec 2026). Off here,
	# for every square under this node; what is drawn is the same.
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	w.add_child(m)
	return m

# ---------------- where they may grow ----------------
var _blocks := {}           # Vector2i cell -> [ring...] (the blocks of houses)
var _areas := {}            # Vector2i cell -> [[ring, kind]...]
var _places: Array = []     # [inverse transform, local Rect2 grown a metre] of each place built by hand
var _post_bounds: Array[Rect2] = []
var _indexed := {}          # instance id -> true: the places built by hand already in _places (late_places: the rest)
const GRID := 32.0

func _gk(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / GRID), floori(z / GRID))

func _grid_put(grid: Dictionary, ring: PackedVector2Array, item) -> void:
	var lo := ring[0]
	var hi := ring[0]
	for q in ring:
		lo = lo.min(q)
		hi = hi.max(q)
	for cx in range(floori(lo.x / GRID), floori(hi.x / GRID) + 1):
		for cz in range(floori(lo.y / GRID), floori(hi.y / GRID) + 1):
			var k := Vector2i(cx, cz)
			if not grid.has(k):
				grid[k] = []
			grid[k].append(item)

## Paved yards where nothing grows: [x0, z0, x1, z1]. The concrete yard of Plásticos Gaspar inside its gate, between
## the brick house, the office and the white nave (Pretil, 6 Dec 2026: «en las fotos es un patio de hormigón con coches
## aparcados»; its paving is the "solado" of casas_calles.gd sie_pl_patio).
const PAVED_YARDS := [[-302.0, 317.0, -282.0, 340.0], [-316.0, 319.0, -302.0, 337.0], [884.0, 185.0, 900.0, 201.0], [-528.5, -576.0, -518.5, -564.0]]
## The forecourts of the naves and shops of the Carretera Antigua (casas.gd "explanada", Texturas, 6 Dec 2026: the user,
## «falta la entrada o el asfalto delante de ellos que les da acceso via coche»): rings of x, z where nothing grows and
## no tree of the avenue stands. Written by side-session-notes/.../antigua_este/explanada_casas.py from calles.json.
const PAVED_RINGS := [
	[720.68, 387.53, 749.74, 401.63, 747.84, 405.54, 718.78, 391.44], # the lanes behind Pablo Picasso, Salvador Dalí and Guzmán el Bueno, of concrete (casas_calles.gd rzp_at, rzd_ct, rzg_dt: Texturas, 28 Dec 2026)...
	[706.4, 417.59, 735.43, 431.75, 733.59, 435.52, 704.56, 421.37],
	[690.28, 450.59, 718.2, 464.05, 716.34, 467.92, 688.41, 454.47],
	[708.62, 455.82, 713.4, 458.13, 711.99, 461.05, 707.21, 458.75],
	[-358.1, -122.95, -359.6, -121.5, -357.2, -113.6, -359.2, -112.0, -361.28, -112.0, -361.0, -114.1, -362.4, -117.35, -364.2, -117.86, -364.6, -119.6, -361.4, -121.6], # the passage of the Rosa (rosa.gd)...
	[-359.2, -112.0, -361.28, -112.0, -362.76, -104.75, -361.61, -102.41, -366.38, -96.64, -359.42, -92.52, -347.03, -85.4, -341.0, -81.9, -338.6, -84.35, -342.0, -86.6, -345.1, -88.65, -351.7, -94.1, -354.2, -96.1, -354.7, -98.5, -355.35, -101.3, -353.8, -103.9, -354.5, -104.5], # ...its lane...
	[-359.42, -92.52, -362.7, -86.1, -369.6, -90.2, -366.32, -96.62], # ...the house at its end...
	[-358.1, -122.95, -359.6, -121.5, -357.2, -113.6, -359.2, -112.0, -354.5, -104.5, -349.85, -112.2, -351.6, -117.1], # ...the garden...
	[-364.2, -117.86, -362.4, -117.35, -361.0, -114.1, -361.25, -112.0, -365.53, -113.19, -365.6, -117.0], # ...and three yards
	[-389.41, -134.6, -393.85, -135.45, -391.4, -143.3, -386.4, -142.2],
	[-396.8, -126.86, -393.53, -125.28, -396.4, -115.6, -399.1, -118.3],
	[385.0, 342.7, 379.6, 351.9, 402.6, 365.4, 408.0, 356.1], # Suspiro: the white house's yard...
	[374.1, 361.6, 362.2, 382.0, 367.9, 385.5, 374.4, 388.7, 376.7, 384.8, 385.2, 368.7], # ...and the garden of Villa La Mancha (suspiro.gd)
	[370,-597,446,-665,449,-662,446,-638,423,-636,404,-605,393,-598,373,-593], # Villacañas, bodega and Talleres Xandro
	[882.7, 99.8, 882.5, 98.8, 882.4, 97.8, 882.3, 96.9, 882.2, 95.9, 882.1, 94.9, 882.0, 93.9, 881.9, 92.9, 881.7, 91.9, 881.6, 91.0, 881.5, 90.0, 881.4, 89.0, 881.3, 88.0, 881.2, 87.0, 881.1, 86.0, 880.9, 85.1, 891.2, 83.9, 891.3, 84.8, 891.5, 85.8, 891.6, 86.8, 891.7, 87.8, 891.8, 88.8, 891.9, 89.8, 892.1, 90.7, 892.2, 91.7, 892.3, 92.7, 892.4, 93.7, 892.5, 94.7, 892.6, 95.7, 892.7, 96.6, 892.9, 97.6, 893.0, 98.6], [880.9, 85.1, 880.8, 84.1, 880.7, 83.1, 880.6, 82.1, 880.5, 81.1, 880.4, 80.2, 880.3, 79.2, 880.1, 78.2, 880.0, 77.2, 879.9, 76.3, 879.8, 75.3, 879.7, 74.3, 879.6, 73.3, 879.5, 72.4, 879.3, 71.4, 879.2, 70.4, 879.1, 69.4, 879.0, 68.4, 878.9, 67.5, 878.8, 66.5, 878.7, 65.5, 878.5, 64.5, 878.4, 63.6, 878.3, 62.6, 878.2, 61.6, 878.1, 60.6, 878.0, 59.6, 877.9, 58.7, 877.7, 57.7, 877.6, 56.7, 877.5, 55.7, 877.4, 54.8, 877.3, 53.8, 887.2, 52.6, 887.3, 53.6, 887.5, 54.6, 887.6, 55.5, 887.7, 56.5, 887.9, 57.5, 888.0, 58.5, 888.2, 59.4, 888.3, 60.4, 888.4, 61.4, 888.6, 62.4, 888.7, 63.3, 888.8, 64.3, 889.0, 65.3, 889.1, 66.3, 889.2, 67.2, 889.3, 68.2, 889.5, 69.2, 889.6, 70.2, 889.7, 71.2, 889.8, 72.1, 889.9, 73.1, 890.0, 74.1, 890.1, 75.1, 890.3, 76.0, 890.4, 77.0, 890.5, 78.0, 890.6, 79.0, 890.7, 79.9, 890.8, 80.9, 891.0, 81.9, 891.1, 82.9, 891.2, 83.9], [882.9, 110.2, 882.9, 109.2, 882.8, 108.3, 882.8, 107.3, 882.8, 106.4, 882.8, 105.5, 882.8, 104.5, 882.7, 103.6, 882.7, 102.6, 882.7, 101.7, 882.7, 100.7, 882.7, 99.8, 893.1, 99.6, 893.2, 100.5, 893.3, 101.5, 893.4, 102.4, 893.5, 103.3, 893.6, 104.3, 893.6, 105.2, 893.7, 106.2, 893.8, 107.1, 893.9, 108.1, 894.0, 109.0, 894.1, 110.0], [883.4, 133.9, 883.3, 132.9, 883.3, 131.9, 883.3, 130.9, 883.3, 129.9, 883.3, 129.0, 883.2, 128.0, 883.2, 127.0, 883.2, 126.0, 883.2, 125.0, 883.2, 124.0, 883.1, 123.0, 883.1, 122.0, 883.1, 121.1, 883.1, 120.1, 883.1, 119.1, 883.0, 118.1, 883.0, 117.1, 883.0, 116.1, 883.0, 115.1, 883.0, 114.1, 882.9, 113.1, 882.9, 112.2, 882.9, 111.2, 882.9, 110.2, 894.1, 110.0, 894.2, 110.9, 894.2, 111.9, 894.3, 112.9, 894.3, 113.9, 894.4, 114.9, 894.4, 115.9, 894.5, 116.9, 894.5, 117.9, 894.6, 118.8, 894.7, 119.8, 894.7, 120.8, 894.8, 121.8, 894.8, 122.8, 894.9, 123.8, 894.9, 124.8, 895.0, 125.8, 895.0, 126.7, 895.0, 127.7, 895.1, 128.7, 895.1, 129.7, 895.1, 130.7, 895.2, 131.7, 895.2, 132.7, 895.2, 133.7], [920.9, 188.5, 920.9, 189.4, 920.8, 190.3, 920.7, 191.2, 920.7, 192.1, 920.6, 193.1, 908.1, 192.1, 908.2, 191.2, 908.3, 190.3, 908.4, 189.4, 908.5, 188.5, 908.6, 187.5], [932.2, 189.3, 932.2, 190.2, 932.2, 191.2, 932.1, 192.2, 932.1, 193.1, 932.0, 194.1, 932.0, 195.1, 931.9, 196.1, 931.9, 197.0, 931.8, 198.0, 931.8, 199.0, 931.7, 200.0, 931.7, 200.9, 931.6, 201.9, 931.6, 202.9, 931.5, 203.8, 931.5, 204.8, 931.4, 205.8, 931.4, 206.8, 931.3, 207.7, 907.1, 206.5, 907.1, 205.6, 907.1, 204.6, 907.1, 203.6, 907.1, 202.6, 907.1, 201.7, 907.1, 200.7, 907.2, 199.7, 907.3, 198.8, 907.4, 197.8, 907.5, 196.8, 907.6, 195.9, 907.7, 194.9, 907.8, 193.9, 908.0, 192.9, 908.1, 192.0, 908.2, 191.0, 908.3, 190.0, 908.4, 189.1, 908.5, 188.1], [844.8, 372.4, 845.0, 371.4, 845.1, 370.4, 845.3, 369.5, 845.5, 368.5, 845.7, 367.5, 845.8, 366.5, 846.0, 365.6, 846.2, 364.6, 846.4, 363.6, 846.5, 362.6, 846.7, 361.7, 846.9, 360.7, 847.0, 359.7, 847.2, 358.7, 847.4, 357.8, 847.6, 356.8, 847.7, 355.8, 847.9, 354.8, 848.1, 353.9, 848.2, 352.9, 865.9, 356.0, 865.7, 357.0, 865.5, 358.0, 865.3, 358.9, 865.1, 359.9, 864.9, 360.9, 864.8, 361.8, 864.6, 362.8, 864.4, 363.8, 864.2, 364.8, 864.0, 365.7, 863.8, 366.7, 863.6, 367.7, 863.4, 368.6, 863.2, 369.6, 863.0, 370.6, 862.9, 371.6, 862.7, 372.5, 862.5, 373.5, 862.3, 374.5, 862.1, 375.4], [847.3, 400.7, 847.4, 399.7, 847.5, 398.7, 847.7, 397.8, 847.8, 396.8, 847.9, 395.8, 848.0, 394.8, 848.2, 393.8, 848.3, 392.9, 848.4, 391.9, 848.5, 390.9, 848.7, 389.9, 848.8, 388.9, 848.9, 388.0, 859.4, 389.3, 859.2, 390.3, 859.0, 391.2, 858.8, 392.2, 858.7, 393.2, 858.5, 394.2, 858.3, 395.1, 858.1, 396.1, 857.9, 397.1, 857.7, 398.0, 857.5, 399.0, 857.3, 400.0, 857.1, 401.0, 856.9, 401.9], [836.5, 419.6, 836.7, 418.6, 836.9, 417.7, 837.0, 416.7, 837.2, 415.7, 837.4, 414.7, 837.5, 413.7, 837.7, 412.8, 854.3, 415.7, 854.1, 416.7, 853.9, 417.6, 853.7, 418.6, 853.5, 419.6, 853.3, 420.6, 853.1, 421.5, 853.0, 422.5], [826.4, 478.6, 826.6, 477.6, 826.8, 476.7, 826.9, 475.8, 827.1, 474.8, 827.3, 473.9, 827.4, 472.9, 827.6, 472.0, 827.7, 471.1, 827.9, 470.1, 828.1, 469.2, 828.2, 468.3, 828.4, 467.3, 828.6, 466.4, 828.7, 465.5, 844.2, 468.2, 844.0, 469.1, 843.8, 470.0, 843.6, 471.0, 843.5, 471.9, 843.3, 472.8, 843.1, 473.8, 842.9, 474.7, 842.8, 475.6, 842.6, 476.6, 842.4, 477.5, 842.2, 478.4, 842.1, 479.4, 841.9, 480.3, 841.7, 481.3], [823.8, 493.5, 824.0, 492.6, 824.1, 491.7, 824.3, 490.7, 824.5, 489.8, 824.6, 488.8, 824.8, 487.9, 825.0, 487.0, 825.1, 486.0, 825.3, 485.1, 825.5, 484.1, 825.6, 483.2, 825.8, 482.2, 841.0, 484.9, 840.9, 485.9, 840.7, 486.8, 840.5, 487.7, 840.3, 488.7, 840.2, 489.6, 840.0, 490.6, 839.8, 491.5, 839.6, 492.4, 839.5, 493.4, 839.3, 494.3, 839.1, 495.3, 838.9, 496.2], [848.2, 352.9, 848.4, 351.9, 848.6, 351.0, 848.8, 350.0, 848.9, 349.0, 849.1, 348.0, 849.3, 347.1, 849.4, 346.1, 849.6, 345.1, 849.8, 344.2, 850.0, 343.2, 850.1, 342.2, 850.3, 341.2, 850.5, 340.3, 850.6, 339.3, 850.8, 338.3, 851.0, 337.4, 851.1, 336.4, 851.3, 335.4, 869.3, 338.6, 869.1, 339.5, 868.9, 340.5, 868.7, 341.5, 868.5, 342.4, 868.3, 343.4, 868.1, 344.4, 868.0, 345.3, 867.8, 346.3, 867.6, 347.3, 867.4, 348.2, 867.2, 349.2, 867.0, 350.2, 866.8, 351.2, 866.6, 352.1, 866.5, 353.1, 866.3, 354.1, 866.1, 355.0, 865.9, 356.0], [734.6, -288.4, 734.2, -289.3, 733.8, -290.2, 733.4, -291.1, 733.0, -292.0, 732.6, -292.9, 732.2, -293.8, 731.8, -294.7, 731.4, -295.5, 731.0, -296.4, 730.6, -297.3, 730.2, -298.2, 729.8, -299.1, 729.3, -300.0, 728.9, -300.9, 728.5, -301.8, 728.1, -302.7, 727.7, -303.6, 727.3, -304.5, 726.9, -305.4, 726.5, -306.3, 726.1, -307.2, 725.7, -308.0, 725.3, -308.9, 724.9, -309.8, 724.5, -310.7, 724.1, -311.6, 723.7, -312.5, 723.3, -313.4, 722.9, -314.3, 722.5, -315.2, 743.0, -324.5, 743.3, -323.6, 743.7, -322.7, 744.1, -321.8, 744.5, -320.9, 744.9, -320.0, 745.3, -319.1, 745.7, -318.2, 746.1, -317.3, 746.5, -316.4, 746.9, -315.5, 747.3, -314.6, 747.7, -313.7, 748.1, -312.8, 748.4, -311.9, 748.8, -311.0, 749.2, -310.1, 749.6, -309.2, 750.0, -308.3, 750.4, -307.4, 750.8, -306.5, 751.2, -305.6, 751.6, -304.7, 752.0, -303.8, 752.4, -302.9, 752.8, -302.0, 753.2, -301.1, 753.6, -300.2, 753.9, -299.3, 754.3, -298.4, 754.7, -297.5], [777.4, -327.1, 777.8, -326.2, 778.1, -325.3, 778.4, -324.4, 778.8, -323.4, 779.1, -322.5, 779.4, -321.6, 779.8, -320.7, 780.1, -319.8, 780.4, -318.9, 780.8, -318.0, 781.1, -317.0, 781.5, -316.1, 781.8, -315.2, 782.1, -314.3, 782.5, -313.4, 782.8, -312.5, 783.1, -311.6, 783.5, -310.7, 783.8, -309.7, 784.1, -308.8, 784.5, -307.9, 784.8, -307.0, 785.1, -306.1, 785.5, -305.2, 785.8, -304.3, 786.1, -303.3, 786.5, -302.4, 786.8, -301.5, 787.1, -300.6, 787.5, -299.7, 787.8, -298.8, 788.1, -297.9, 788.5, -296.9, 788.8, -296.0, 789.2, -295.1, 789.5, -294.2, 789.8, -293.3, 774.5, -287.7, 774.1, -288.6, 773.7, -289.4, 773.3, -290.3, 772.9, -291.2, 772.5, -292.1, 772.1, -293.0, 771.7, -293.9, 771.3, -294.8, 771.0, -295.7, 770.6, -296.6, 770.2, -297.5, 769.8, -298.4, 769.4, -299.3, 769.0, -300.2, 768.6, -301.1, 768.2, -302.0, 767.8, -302.9, 767.4, -303.7, 767.1, -304.6, 766.7, -305.5, 766.3, -306.4, 765.9, -307.3, 765.5, -308.2, 765.1, -309.1, 764.7, -310.0, 764.3, -310.9, 763.9, -311.8, 763.5, -312.7, 763.2, -313.6, 762.8, -314.5, 762.4, -315.4, 762.0, -316.3, 761.6, -317.2, 761.2, -318.0, 760.8, -318.9, 760.4, -319.8, 760.0, -320.7], [846.8, -176.1, 847.3, -175.3, 847.8, -174.5, 848.2, -173.6, 848.7, -172.8, 849.2, -171.9, 849.7, -171.1, 850.1, -170.3, 850.6, -169.4, 851.1, -168.6, 851.6, -167.7, 852.0, -166.9, 852.5, -166.1, 853.0, -165.2, 853.5, -164.4, 853.9, -163.5, 854.4, -162.7, 854.9, -161.9, 855.4, -161.0, 855.8, -160.2, 856.3, -159.3, 856.8, -158.5, 857.3, -157.7, 857.8, -156.8, 858.2, -156.0, 858.7, -155.1, 859.2, -154.3, 859.7, -153.5, 860.1, -152.6, 839.3, -140.8, 838.9, -141.7, 838.5, -142.6, 838.1, -143.5, 837.7, -144.4, 837.4, -145.3, 837.0, -146.1, 836.6, -147.0, 836.2, -147.9, 835.8, -148.8, 835.4, -149.7, 835.0, -150.6, 834.6, -151.5, 834.2, -152.4, 833.9, -153.3, 833.5, -154.2, 833.1, -155.0, 832.7, -155.9, 832.3, -156.8, 831.9, -157.7, 831.5, -158.6, 831.1, -159.5, 830.7, -160.4, 830.4, -161.3, 830.0, -162.2, 829.6, -163.0, 829.2, -163.9, 828.8, -164.8, 828.4, -165.7], [825.2, -91.6, 824.9, -92.5, 824.5, -93.4, 824.2, -94.4, 823.8, -95.3, 823.5, -96.2, 823.1, -97.1, 822.8, -98.0, 822.4, -98.9, 822.1, -99.8, 821.7, -100.7, 821.4, -101.6, 821.0, -102.5, 820.7, -103.4, 820.3, -104.3, 820.0, -105.2, 819.6, -106.1, 819.3, -107.1, 818.9, -108.0, 818.6, -108.9, 818.2, -109.8, 834.6, -116.1, 835.0, -115.2, 835.4, -114.3, 835.8, -113.4, 836.2, -112.5, 836.6, -111.6, 837.0, -110.7, 837.4, -109.9, 837.7, -109.0, 838.1, -108.1, 838.5, -107.2, 838.9, -106.3, 839.3, -105.4, 839.7, -104.5, 840.1, -103.6, 840.5, -102.7, 840.9, -101.8, 840.6, -100.7, 840.0, -99.4, 839.4, -98.1, 838.8, -96.8], [773.1, -231.0, 772.8, -232.0, 772.4, -232.9, 772.1, -233.8, 771.8, -234.7, 771.4, -235.7, 771.1, -236.6, 780.3, -240.0, 780.7, -239.1, 781.1, -238.2, 781.5, -237.3, 781.9, -236.4, 782.3, -235.5, 782.7, -234.6], [550.8, -717.1, 550.4, -718.1, 550.0, -719.0, 549.6, -719.9, 549.2, -720.8, 548.8, -721.7, 548.4, -722.6, 548.0, -723.6, 547.6, -724.5, 547.2, -725.4, 546.8, -726.3, 546.4, -727.2, 546.1, -728.2, 545.7, -729.1, 545.3, -730.0, 544.9, -730.9, 544.5, -731.8, 544.1, -732.7, 543.7, -733.7, 543.3, -734.6, 542.9, -735.5, 558.7, -742.3, 559.6, -741.5, 560.4, -740.8, 561.1, -740.0, 561.5, -739.1, 561.9, -738.2, 562.3, -737.2, 562.7, -736.3, 563.1, -735.4, 563.4, -734.5, 563.8, -733.6, 564.2, -732.7, 564.6, -731.8, 565.0, -730.8, 565.4, -729.9, 565.8, -729.0, 566.2, -728.1, 566.6, -727.2, 567.0, -726.3, 567.4, -725.4, 567.8, -724.4], [560.9, -693.5, 560.5, -694.4, 560.1, -695.3, 559.7, -696.2, 559.3, -697.1, 558.9, -698.0, 558.5, -698.9, 558.2, -699.8, 557.8, -700.7, 557.4, -701.7, 557.0, -702.6, 556.6, -703.5, 556.2, -704.4, 555.8, -705.3, 555.4, -706.2, 555.0, -707.1, 554.7, -708.0, 554.3, -708.9, 553.9, -709.9, 553.5, -710.8, 553.1, -711.7, 552.7, -712.6, 552.3, -713.5, 551.9, -714.4, 551.5, -715.3, 551.1, -716.2, 550.8, -717.1, 567.8, -724.4, 568.2, -723.5, 568.6, -722.6, 569.0, -721.7, 569.4, -720.8, 569.8, -719.9, 570.2, -719.0, 570.6, -718.1, 571.0, -717.2, 571.4, -716.3, 571.8, -715.4, 572.2, -714.5, 572.6, -713.5, 573.0, -712.6, 573.4, -711.7, 573.8, -710.8, 574.2, -709.9, 574.6, -709.0, 575.0, -708.1, 575.4, -707.2, 575.8, -706.3, 576.2, -705.4, 576.6, -704.5, 576.9, -703.6, 577.3, -702.6, 577.7, -701.7, 578.1, -700.8], [566.1, -680.3, 565.8, -681.2, 565.4, -682.1, 565.1, -682.9, 564.8, -683.8, 564.4, -684.7, 564.1, -685.6, 563.7, -686.4, 563.4, -687.3, 563.1, -688.2, 562.7, -689.0, 562.4, -689.9, 579.9, -696.7, 580.3, -695.8, 580.7, -695.0, 581.0, -694.1, 581.4, -693.3, 581.8, -692.4, 582.2, -691.6, 582.5, -690.7, 582.9, -689.9, 583.3, -689.0, 583.7, -688.2, 584.0, -687.3], [508.2, -814.8, 507.8, -815.7, 507.4, -816.6, 507.1, -817.5, 506.7, -818.4, 506.4, -819.3, 506.0, -820.1, 505.7, -821.0, 505.3, -821.9, 504.9, -822.8, 504.6, -823.7, 521.5, -830.5, 521.9, -829.6, 522.3, -828.7, 522.7, -827.8, 523.0, -826.9, 523.4, -826.1, 523.8, -825.2, 524.2, -824.3, 524.6, -823.4, 525.0, -822.5, 525.4, -821.6], [560.9, -826.3, 561.5, -825.6, 562.2, -824.9, 562.8, -824.2, 563.4, -823.5, 564.0, -822.8, 564.6, -822.2, 565.3, -821.5, 565.9, -820.8, 566.5, -820.1, 567.1, -819.4, 567.8, -818.7, 549.5, -802.1, 549.1, -803.0, 548.7, -803.9, 548.3, -804.8, 547.9, -805.7, 547.5, -806.6, 547.1, -807.5, 546.7, -808.4, 546.4, -809.2, 546.0, -810.1, 545.6, -811.0, 545.2, -811.9], [542.9, -896.9, 543.2, -895.9, 543.5, -895.0, 543.8, -894.1, 544.1, -893.1, 544.4, -892.2, 544.7, -891.2, 545.0, -890.3, 545.3, -889.3, 545.6, -888.4, 545.9, -887.4, 546.2, -886.5, 546.5, -885.6, 546.8, -884.6, 547.2, -883.7, 547.5, -882.7, 547.8, -881.8, 548.1, -880.8, 548.4, -879.9, 548.7, -878.9, 549.0, -878.0, 520.1, -868.6, 519.7, -869.6, 519.3, -870.5, 518.8, -871.4, 518.4, -872.3, 518.0, -873.2, 517.6, -874.1, 517.2, -875.0, 516.8, -875.9, 516.4, -876.9, 516.0, -877.8, 515.6, -878.7, 515.2, -879.6, 514.8, -880.5, 514.4, -881.4, 514.0, -882.3, 513.6, -883.3, 513.2, -884.2, 512.8, -885.1, 512.4, -886.0, 512.0, -886.9], [515.2, -913.8, 515.6, -912.9, 516.0, -912.0, 516.4, -911.1, 516.7, -910.2, 517.1, -909.3, 517.5, -908.4, 517.8, -907.5, 518.2, -906.6, 518.6, -905.6, 519.0, -904.7, 519.3, -903.8, 519.7, -902.9, 520.1, -902.0, 520.4, -901.1, 520.8, -900.2, 521.2, -899.3, 521.6, -898.4, 521.9, -897.5, 522.3, -896.6, 522.7, -895.7, 523.0, -894.8, 510.8, -889.7, 510.4, -890.6, 510.0, -891.5, 509.6, -892.4, 509.2, -893.3, 508.8, -894.2, 508.5, -895.1, 508.1, -896.0, 507.7, -896.9, 507.3, -897.8, 506.9, -898.7, 506.5, -899.6, 506.1, -900.5, 505.7, -901.4, 505.3, -902.3, 504.9, -903.2, 504.5, -904.1, 504.1, -905.0, 503.7, -905.9, 503.4, -906.8, 503.0, -907.7, 502.6, -908.6], [495.6, -950.9, 496.0, -950.0, 496.4, -949.1, 496.7, -948.2, 497.1, -947.3, 497.5, -946.4, 497.9, -945.6, 498.3, -944.7, 498.6, -943.8, 499.0, -942.9, 499.4, -942.0, 499.8, -941.1, 500.2, -940.2, 500.6, -939.3, 500.9, -938.4, 501.3, -937.5, 501.7, -936.7, 502.1, -935.8, 502.5, -934.9, 502.9, -934.0, 503.2, -933.1, 503.6, -932.2, 504.0, -931.3, 494.5, -927.2, 494.1, -928.1, 493.7, -929.0, 493.3, -929.9, 492.9, -930.8, 492.5, -931.6, 492.1, -932.5, 491.7, -933.4, 491.4, -934.3, 491.0, -935.2, 490.6, -936.1, 490.2, -937.0, 489.8, -937.9, 489.4, -938.8, 489.0, -939.6, 488.6, -940.5, 488.2, -941.4, 487.9, -942.3, 487.5, -943.2, 487.1, -944.1, 486.7, -945.0, 486.3, -945.9, 485.9, -946.7], [489.2, -965.7, 489.6, -964.8, 490.0, -963.9, 490.3, -963.1, 490.7, -962.2, 491.1, -961.3, 491.5, -960.5, 491.8, -959.6, 492.2, -958.7, 492.6, -957.8, 493.0, -957.0, 493.3, -956.1, 493.7, -955.2, 494.1, -954.4, 494.5, -953.5, 494.8, -952.6, 495.2, -951.8, 495.6, -950.9, 485.9, -946.7, 485.5, -947.6, 485.2, -948.5, 484.8, -949.3, 484.4, -950.2, 484.0, -951.1, 483.7, -951.9, 483.3, -952.8, 482.9, -953.7, 482.5, -954.5, 482.1, -955.4, 481.8, -956.3, 481.4, -957.1, 481.0, -958.0, 480.7, -958.9, 480.3, -959.8, 479.9, -960.6, 479.5, -961.5], [487.7, -969.3, 488.0, -968.4, 488.4, -967.5, 488.8, -966.6, 489.2, -965.7, 479.5, -961.5, 479.1, -962.4, 478.8, -963.3, 478.4, -964.2, 478.0, -965.1], [289.0, -1352.0, 288.8, -1352.9, 288.6, -1353.8, 288.4, -1354.8, 288.2, -1355.7, 288.0, -1356.7, 287.7, -1357.6, 287.5, -1358.5, 287.3, -1359.5, 287.1, -1360.4, 286.9, -1361.3, 286.7, -1362.3, 286.4, -1363.2, 286.2, -1364.1, 299.2, -1367.1, 299.5, -1366.2, 299.7, -1365.3, 299.9, -1364.4, 300.2, -1363.4, 300.4, -1362.5, 300.6, -1361.6, 300.9, -1360.6, 301.1, -1359.7, 301.3, -1358.8, 301.6, -1357.8, 301.8, -1356.9, 302.1, -1356.0, 302.4, -1355.1], [385.8, -1205.2, 386.8, -1204.9, 387.7, -1204.7, 388.7, -1204.4, 389.6, -1204.2, 390.5, -1203.9, 391.5, -1203.7, 392.4, -1203.4, 393.4, -1203.2, 394.3, -1202.9, 395.3, -1202.7, 396.2, -1202.4, 397.1, -1202.2, 398.1, -1201.9, 399.0, -1201.7, 400.0, -1201.4, 400.9, -1201.1, 401.9, -1200.9, 402.8, -1200.6, 403.7, -1200.4, 392.8, -1159.7, 392.2, -1161.1, 391.6, -1162.6, 390.9, -1164.0, 390.3, -1165.4, 389.7, -1166.9, 389.1, -1168.3, 388.4, -1169.7, 387.8, -1171.2, 387.2, -1172.6, 386.6, -1174.0, 385.9, -1175.5, 385.3, -1176.9, 384.7, -1178.3, 384.0, -1179.8, 383.4, -1181.2, 382.8, -1182.6, 382.2, -1184.1, 381.5, -1185.5, 380.9, -1186.9], [303.1, -1759.2, 303.0, -1758.2, 303.0, -1757.2, 302.9, -1756.3, 302.8, -1755.3, 302.8, -1754.3, 302.7, -1753.3, 302.6, -1752.4, 302.6, -1751.4, 302.5, -1750.4, 302.4, -1749.4, 302.4, -1748.4, 302.3, -1747.5, 302.3, -1746.5, 302.2, -1745.5, 302.1, -1744.5, 302.1, -1743.6, 302.0, -1742.6, 301.9, -1741.6, 301.9, -1740.6, 301.8, -1739.7, 301.7, -1738.7, 301.7, -1737.7, 301.6, -1736.7, 301.5, -1735.7, 301.5, -1734.8, 301.4, -1733.8, 301.3, -1732.8, 301.3, -1731.8, 301.2, -1730.9, 301.1, -1729.9, 301.1, -1728.9, 301.0, -1727.9, 301.0, -1726.9, 300.9, -1726.0, 300.8, -1725.0, 300.8, -1724.0, 300.7, -1723.0, 300.6, -1722.1, 300.6, -1721.1, 300.5, -1720.1, 300.4, -1719.1, 300.4, -1718.2, 285.2, -1719.2, 285.3, -1720.1, 285.4, -1721.1, 285.5, -1722.1, 285.6, -1723.1, 285.8, -1724.0, 285.9, -1725.0, 286.0, -1726.0, 286.1, -1727.0, 286.2, -1727.9, 286.3, -1728.9, 286.4, -1729.9, 286.5, -1730.8, 286.7, -1731.8, 286.8, -1732.8, 286.9, -1733.8, 287.0, -1734.7, 287.1, -1735.7, 287.2, -1736.7, 287.3, -1737.7, 287.4, -1738.6, 287.5, -1739.6, 287.7, -1740.6, 287.8, -1741.6, 287.9, -1742.5, 288.1, -1743.5, 288.2, -1744.5, 288.3, -1745.5, 288.5, -1746.4, 288.6, -1747.4, 288.7, -1748.4, 288.9, -1749.3, 289.0, -1750.3, 289.1, -1751.3, 289.3, -1752.3, 289.4, -1753.2, 289.5, -1754.2, 289.7, -1755.2, 289.8, -1756.2, 289.9, -1757.1, 290.1, -1758.1, 290.2, -1759.1, 290.4, -1760.0], [426.2, -1108.5, 427.1, -1108.9, 428.1, -1109.3, 429.0, -1109.7, 429.9, -1110.1, 430.8, -1110.5, 431.7, -1110.9, 432.6, -1111.3, 433.6, -1111.7, 434.5, -1112.1, 435.4, -1112.5, 436.3, -1112.9, 437.2, -1113.3, 438.2, -1113.7, 439.1, -1114.1, 440.0, -1114.5, 440.9, -1114.8, 441.8, -1115.2, 442.7, -1115.6, 443.7, -1116.0, 444.6, -1116.4, 445.5, -1116.8, 446.4, -1117.2, 447.3, -1117.6, 448.3, -1118.0, 449.2, -1118.4, 450.1, -1118.8, 451.0, -1119.2, 451.9, -1119.6, 452.9, -1120.0, 453.8, -1120.4, 454.7, -1120.8, 455.6, -1121.2, 456.5, -1121.6, 457.4, -1122.0, 458.4, -1122.4, 459.3, -1122.8, 460.2, -1123.1, 466.2, -1109.1, 465.3, -1108.7, 464.4, -1108.3, 463.5, -1107.9, 462.6, -1107.5, 461.7, -1107.1, 460.7, -1106.7, 459.8, -1106.3, 458.9, -1105.9, 458.0, -1105.5, 457.1, -1105.1, 456.1, -1104.7, 455.2, -1104.3, 454.3, -1104.0, 453.4, -1103.6, 452.5, -1103.2, 451.6, -1102.8, 450.6, -1102.4, 449.7, -1102.0, 448.8, -1101.6, 447.9, -1101.2, 447.0, -1100.8, 446.0, -1100.4, 445.1, -1100.0, 444.2, -1099.6, 443.3, -1099.2, 442.4, -1098.8, 441.4, -1098.4, 440.5, -1098.0, 439.6, -1097.6, 438.7, -1097.2, 437.8, -1096.8, 436.9, -1096.4, 435.9, -1096.1, 435.0, -1095.7, 434.1, -1095.3, 433.2, -1094.9, 432.3, -1094.5], [467.2, -1112.9, 468.1, -1113.4, 468.9, -1114.0, 469.7, -1114.6, 470.5, -1115.1, 471.3, -1115.7, 472.1, -1116.3, 472.9, -1116.8, 473.7, -1117.4, 474.6, -1118.0, 475.4, -1118.5, 476.2, -1119.1, 484.9, -1106.5, 484.1, -1106.0, 483.3, -1105.4, 482.5, -1104.8, 481.7, -1104.3, 480.9, -1103.7, 480.1, -1103.1, 479.2, -1102.6, 478.4, -1102.0, 477.6, -1101.4, 476.8, -1100.9, 476.0, -1100.3], [358.6, -1130.7, 357.6, -1130.9, 356.7, -1131.1, 355.7, -1131.2, 354.8, -1131.4, 353.8, -1131.6, 352.8, -1131.8, 351.9, -1131.9, 350.9, -1132.1, 350.0, -1132.3, 349.0, -1132.5, 348.1, -1132.6, 347.1, -1132.8, 346.2, -1133.0, 347.8, -1142.1, 348.8, -1142.0, 349.7, -1141.8, 350.7, -1141.6, 351.6, -1141.4, 352.6, -1141.3, 353.6, -1141.1, 354.5, -1140.9, 355.5, -1140.7, 356.4, -1140.6, 357.4, -1140.4, 358.3, -1140.2, 359.3, -1140.0, 360.2, -1139.9]]

# A second, small grid for surfaces laid over bare ground. Test after the
# random draws so clearing a doorstep doesn't reshuffle the whole town.
var _hard := {}

func _keep_clear(p: Vector2, axis: Vector2, length: float, width: float) -> void:
	var a := axis.normalized() * (length*0.5 + 0.30)
	var b := axis.normalized().orthogonal() * (width*0.5 + 0.30)
	var ring := PackedVector2Array([p-a-b,p+a-b,p+a+b,p-a+b])
	_grid_put(_hard,ring,ring)

func _hard_surfaces() -> void:
	if MapData.town != "" or not _hard.is_empty():
		return
	const Street = preload("res://scripts/casas_calles.gd")
	for h in MapData.houses:
		if h.id in ["sie_casilla","sie_corral","sie_nave_d"]:
			for piece in h.pieces:
				var ring := PackedVector2Array()
				for i in range(0,piece.ring.size(),2):
					ring.append(Vector2(piece.ring[i],piece.ring[i+1]))
				_grid_put(_hard,ring,ring)
		if not Street.CIERRES.has(h.id):
			continue
		# The same local frame and extents as casas.gd's _losa.
		for span in Street.CIERRES[h.id]:
			if span[2]!="losa":
				continue
			var u := Vector2(h.u[0],h.u[1])
			var za := float(span[3].get("za",-1.0))
			var zb := float(span[3].get("zb",2.0))
			var mid: Vector2 = Vector2(h.o[0],h.o[1])+u*((span[0]+span[1])*0.5)-u.orthogonal()*((za+zb)*0.5)
			_keep_clear(mid,u,span[1]-span[0],zb-za)
	# Freestanding slab next to the ruined casilla.
	_keep_clear(Vector2(-426.6,507.55),Vector2(2.7,1.8),3.7,3.8)
	# Six transformer bases, including the two with a rotated plinth.
	var park = load("res://scripts/curtidores_calles.gd")
	for entry in park.CASETAS:
		var s := absf(entry[1])
		var centre: Vector2 = park.pn(entry[0],s,signf(entry[1])*9.55)
		_keep_clear(centre,centre-park.pn(entry[0],s),3.1,3.8)
	# Water and the 80 cm coping on each side (_pool in fincas_sierras).
	for pool in [[-215.6,709.4,0.54,0.84,10.0,4.6],[-703.0,774.4,0.27,-0.963,10.4,5.2],
			[-735.6,753.6,0.24,-0.971,9.4,5.0],[-721.0,761.0,0.31,-0.951,7.6,3.7],
			[-763.2,731.6,0.3,-0.954,10.0,4.6],[-818.6,792.2,0.965,0.262,13.0,7.6]]:
		_keep_clear(Vector2(pool[0],pool[1]),Vector2(pool[2],pool[3]),pool[4]+1.6,pool[5]+1.6)
	# Keep the dirt launch and its run-up clear, without rerolling vegetation.
	for site in preload("res://scripts/rampas_pueblo.gd").SITES:
		if site[0] == "tierra":
			var f := Vector2(sin(site[2]),cos(site[2]))
			_keep_clear(site[1]-f*3.0,f,14.4,3.8)
	# Access to the sheds and the run-out into the dirt lane.
	_keep_clear(Vector2(-691,-712),Vector2(.23,-.973),38,12)
	_keep_clear(Vector2(-678,-732),Vector2(.55,-.835),26,14)
	_keep_clear(Vector2(-619,-762),Vector2(.58,.814),32,13)
	# Curtidores: leave the rest of the fenced lot wild, including the roadside.
	var dock = preload("res://scripts/muelle_curtidores.gd")
	_keep_clear(dock.point_at(1.2,17),dock.AXIS,42.0,12.0)
	_keep_clear(dock.point_at(1.5,46),dock.AXIS,23.0,9.0)
	const Yards := preload("res://scripts/cubiertas_curtidores.gd")
	_keep_clear(Yards.at(72,0),Yards.E,139.0,14.4)
	_keep_clear(Yards.at(50.5,18),Yards.E,8.2,25.0)
	_keep_clear(Yards.at(139,28),Yards.S,52.0,19.5)
	const River := preload("res://scripts/perfil_descenso.gd")
	for path in River.TRACKS:
		for i in path.size()-1:
			var axis: Vector2 = path[i+1]-path[i]
			_keep_clear(path[i]+axis*.5,axis,axis.length(),4.3)
	_keep_clear(River.LIP-River.AXIS*3.8,River.AXIS,9.0,8.0)
	_keep_clear(Vector2(82.8,-1121),Vector2(.025,1),44,11.0) # wheel tracks to the silos
	# Camino Hondo. Keep the two trees on the field side of the bend.
	_keep_clear(Vector2(398.5,-393),Vector2.RIGHT,47,38)
	_keep_clear(Vector2(390,-378),Vector2(1,.32),35,8)
	_keep_clear(Vector2(406,-362),Vector2.DOWN,29,18)
	_keep_clear(Vector2(409.5,-338),Vector2.DOWN,23,5)
	_keep_clear(Vector2(366,-383.4),Vector2.RIGHT,20,4)
	# Compacted loading yard, then the open bay and existing dirt track.
	_keep_clear(Vector2(572,-497),Vector2.RIGHT,45,13)
	_keep_clear(Vector2(604,-491),Vector2(2,1),30,11)
	# Bridge abutments and the seat in the open lot on Dulcinea.
	_keep_clear(Vector2(733.7,1146.6),Vector2(3.44,-19.79),20.1,0.6)
	_keep_clear(Vector2(-196.0,720.0),Vector2(0.7,5.0),3.6,1.0)
	_keep_clear(Vector2(-238.2,-819.0),Vector2(1.0,-0.25),8.0,2.4)

func on_hard_surface(p: Vector2) -> bool:
	var rings = _hard.get(_gk(p.x,p.y))
	if rings != null:
		for ring in rings:
			if Geometry2D.is_point_in_polygon(p,ring):
				return true
	return false

func _index() -> void:
	_hard_surfaces()
	if not MapData._floors_loaded:               # (the floors laid by hand, data/aceras_suelos.json: _ground_ok keeps off them)
		MapData._floors_load()
	# Nearby grass queries use the block grid, never a scan of all the posts.
	for bounds in _post_bounds:
		var ring := PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y),
			bounds.end, Vector2(bounds.position.x, bounds.end.y)])
		_grid_put(_blocks, ring, ring)
	for ring in MapData.outlines:
		var r: PackedVector2Array = ring
		if r.size() >= 3:
			_grid_put(_blocks, r, r)
	# Zone roads extend beyond the town's segment grid. Use the same
	# centreline and width as the asphalt, including a verge for leaning tufts.
	if MapData.town == "":
		for zone in load("res://scripts/zonas.gd").ZONES:
			var a: Vector2 = zone.road_from
			var b: Vector2 = zone.road_to
			var along := (b - a).normalized()
			var side := along.orthogonal() * (float(zone.road_hw) + 0.9)
			var strip := PackedVector2Array([a-along-side,a-along+side,b+along+side,b+along-side])
			_grid_put(_blocks,strip,strip)
		# Open landscaped ground, independent of solid building outlines.
		for plot in world.street_plots:
			if plot.has("cleared"):
				_grid_put(_blocks,plot.cleared,plot.cleared)
	for pr in PAVED_RINGS:
		var rr := PackedVector2Array()
		for i in range(0, pr.size(), 2):
			rr.append(Vector2(pr[i], pr[i + 1]))
		_grid_put(_blocks, rr, rr)
	for y in PAVED_YARDS:
		var r := PackedVector2Array([Vector2(y[0], y[1]), Vector2(y[2], y[1]), Vector2(y[2], y[3]), Vector2(y[0], y[3])])
		_grid_put(_blocks, r, r)
	for gd in MapData.garages:                    # the garages' bays, a metre round (the user, 9 Dec 2026: «Matojos: aparecen
		var m := Vector2(gd["m"][0], gd["m"][1])  # ... en el interior de talleres»: their buildings are not among the blocks)
		var o := Vector2(gd["n"][0], gd["n"][1])
		var rt := Vector2(o.y, -o.x)
		var hw: float = float(gd["w"]) / 2.0 + 1.0
		var dd: float = float(gd["d"]) + 1.0
		var front := m + o * (MapData.GARAGE_APRON + 1.0)
		var r := PackedVector2Array([front + rt * hw, front - rt * hw, m - rt * hw - o * dd, m + rt * hw - o * dd])
		_grid_put(_blocks, r, r)
		# (and all the paving before its door, garage.gd _forecourt: 25 Dec 2026, they came up through its slab)
		var far: Vector2 = o * (float(Garage.FORECOURT.get(gd["id"], 11.0)) + 0.5)
		var lf: Vector2 = m - rt * (float(gd["left"]) + 1.5)
		var rf: Vector2 = m + rt * (float(gd["right"]) + 1.5)
		var paved := PackedVector2Array([lf + far, rf + far, rf, lf])
		_grid_put(_blocks, paved, paved)
	for a in MapData.areas:
		var ap: Array = a["p"]
		var r := PackedVector2Array()
		for i in range(0, ap.size(), 2):
			r.append(Vector2(ap[i], ap[i + 1]))
		if r.size() >= 3:
			_grid_put(_areas, r, [r, int(a["k"])])

# Vegetation needs the final footprint, including decorations not yet drawn.
# Ship only the local rectangles. The transforms still come from this world.
const ROOM_BOUNDS := "interiores.rect"
var _room_rects := {}
var restored_plants := false

func _index_places() -> void:
	var args := OS.get_cmdline_user_args()
	var baking := args.has("--hornear-interiores")
	var staged := args.has("--interiores-cerca") or preload("res://scripts/precarga_pc.gd").enabled
	if not baking and staged and MapData.town == "" and not args.has("--sin-envio") and Envio.sello() != "":
		var path := Envio.DIR + ROOM_BOUNDS
		if FileAccess.file_exists(path):
			var source := FileAccess.open(path, FileAccess.READ)
			if source != null and source.get_length() > 0 and source.get_length() < 65536:
				var record = source.get_var()
				if record is Dictionary and record.get("stamp") == Envio.sello() and record.get("rooms") is Dictionary:
					_room_rects = record["rooms"]
	for c in world.get_children():
		if c is Node3D and _hand_built(c):
			# The street signs and lamps share a parent across several districts.
			# A single bounding box would clear 1.8 km² between unrelated posts.
			if c == world.get("senales_urbanas"):
				for post in c.get_children():
					if post is RigidBody3D:
						var p: Vector3 = post.global_position
						_post_bounds.append(Rect2(Vector2(p.x, p.z), Vector2.ZERO).grow(1.2))
				_indexed[c.get_instance_id()] = true
				continue
			if c.has_meta("weeds_by_ring"):
				# Slanted country plots: their outlines and cleared lanes already keep the
				# weeds off. The box round them would also bare the open field outside.
				_indexed[c.get_instance_id()] = true
				continue
			var r = _place_rect(c)
			if r != null:            # (one with nothing built in it yet, the Sala Cavernas's inside: late_places, once it has)
				if baking and c.has_method("_draw_interior"):
					_room_rects[c.get_script().resource_path.get_file().get_basename()] = r[1]
				_indexed[c.get_instance_id()] = true
				if c.get_script() == HighPavements:
					_places.append_array(_high_rects(r))
					continue
				_places.append(r)
	if baking:
		var output := FileAccess.open("user://interiores_envio.rect", FileAccess.WRITE)
		if output != null:
			output.store_var({"stamp": Envio.sello(), "rooms": _room_rects})
			output.close()
	if (baking or staged) and args.has("--timing"):
		print("dry plants: %d indoor bounds" % _room_rects.size())

## The high pavements are one node for the whole town: a box round each lot of them that lie together, not one round
## all. (26 Dec 2026: with the stretch of the east end the one box took in 1350 x 790 m, and the weeds of half the town
## and forty trees of the old Madrid-Cadiz road went with it.)
const HighPavements = preload("res://scripts/aceras_altas.gd")
const HIGH_APART := 250.0

func _high_rects(whole: Array) -> Array:
	var lots: Array[Rect2] = []
	for st in MapData.aceras:
		var box := Rect2(float(st["pts"][0][0]), float(st["pts"][0][1]), 0.0, 0.0)
		for q in st["pts"]:
			box = box.expand(Vector2(q[0], q[1]))
		box = box.grow(8.0)                      # (its points are the edge of the asphalt: the pavement's width out from it)
		var i := 0
		while i < lots.size():
			if lots[i].grow(HIGH_APART).intersects(box):
				box = box.merge(lots[i])
				lots.remove_at(i)
				i = 0
			else:
				i += 1
		lots.append(box)
	var out: Array = []
	for lot in lots:
		out.append([whole[0], lot.intersection(whole[1])])
	return out

## [inverse transform, local Rect2 grown a metre] of a place built by hand, from its meshes (null: none yet)
func _place_rect(place: Node3D):
	var inv := place.global_transform.affine_inverse()
	if place.has_method("_draw_interior") and not place.get("_ops").is_empty():
		var key: String = place.get_script().resource_path.get_file().get_basename()
		var rect = _room_rects.get(key)
		if rect is Rect2 and rect.is_finite() and rect.has_area():
			return [inv, rect]
		# Older packages can still produce the exact footprint.
		place.call("_draw_interior", 0)
	var box := AABB()
	var first := true
	for mi in place.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var b: AABB = (inv * m.global_transform) * m.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if first:
		return null
	return [inv, Rect2(box.position.x, box.position.z, box.size.x, box.size.z).grow(1.0)]

## The places built by hand that came after the weeds were worked out -- the insides of the house, the shops and the
## Sala Cavernas, sets built away from the town once the world is up -- for hierba_cerca.gd, so that no weed grows on
## their floors (the user, 7 Dec 2026: «Hay matojos dentro de la casa y de algunos negocios», «Matojos en Cavernas»).
## The V.I.P.'s and the Recress's sets are not built by hand (vipshop.gd, recress_sala.gd: the game's): a square of
## SET_HALF m round their INSIDE. Each: [inverse transform, local Rect2, Rect2 in the world round it].
const SET_HALF := 30.0
var _late_seen := {}        # instance id -> its rects (places with nothing built in them yet are looked at again)
var _cands: Array = []      # the nodes that may be such places: built by hand, or a set of the game's with an INSIDE far off
var _cand_script := {}      # script -> whether its nodes are such
var _cands_n := -1          # (worked out again when the world or the game has more or fewer children)
## Each child that comes into the world or goes out of it (hierba_cerca.gd looks for new places when this changes). Only
## what came is looked at, not the whole list again (Optimización, 8 Dec 2026: on a phone the lots' pieces stream in and
## out of the world as you drive, and the whole list made again each time was 20-30 ms); the gone ones are passed over
## where they are looked at (late_places).
var changes := 0
## Only a place that may be one counts (Optimización, 8 Dec 2026): a lot's piece streamed in or out costs nothing.
func _child_in(c: Node) -> void:
	if c.get_parent() != world and c.get_parent() != world.get_parent():       # (only the world's and the game's own children)
		return
	if _cands_n < 0 or _consider(c):             # (the list not made yet: made when it is next asked for)
		changes += 1

func _child_out(c: Node) -> void:
	var i := _cands.find(c)
	if i >= 0:
		_cands.remove_at(i)
		changes += 1

func _candidates() -> Array:
	if _cands_n >= 0:                            # (the game's own sets, the V.I.P.'s and the Recress's, are there from its start)
		return _cands
	_cands_n = 0
	_cands = []
	var nodes: Array = world.get_children()
	if world.get_parent() != null:
		nodes += world.get_parent().get_children()
	for c in nodes:
		_consider(c)
	return _cands

func _consider(c: Node) -> bool:
	# A landscaped park beyond 900 m is still outdoors. _index_places
	# keeps weeds out as usual, but the room pass must leave its trees alone.
	if c.has_meta("landscaped_outdoors"):
		return false
	var sc = c.get_script()
	if sc == null or not (c is Node3D):
		return false
	var kind = _cand_script.get(sc)
	if kind == null:                             # (worked out once a script: the townsfolk share theirs)
		var at = (sc as Script).get_script_constant_map().get("INSIDE")
		kind = _hand_built(c) or (at is Vector2 and (at as Vector2).length() > 900.0)      # (a set away from the town, not a spot in one)
		_cand_script[sc] = kind
	if kind and not _cands.has(c):
		_cands.append(c)
		return true
	return false

## `around`: the camera, out among the sets: those within 150 m are measured again (built on since, perhaps)
func late_places(around := Vector2.INF) -> Array:
	var out: Array = []
	for c in _candidates():
		if not is_instance_valid(c) or not c.is_inside_tree():
			continue
		var id: int = c.get_instance_id()
		var gp := Vector2((c as Node3D).global_position.x, (c as Node3D).global_position.z)
		var far: bool = gp.length() > 900.0
		if _indexed.has(id) and not far:            # (a set away from the town may get more of itself later: the Cavernas's inside once restored)
			continue
		var r = _late_seen.get(id)
		if r == null or (far and around != Vector2.INF and gp.distance_to(around) < 150.0):
			if _hand_built(c):
				r = _place_rect(c)
			else:
				var at: Vector2 = (c.get_script() as Script).get_script_constant_map()["INSIDE"]
				r = [Transform3D.IDENTITY, Rect2(at - Vector2(SET_HALF, SET_HALF), Vector2(SET_HALF, SET_HALF) * 2.0)]
			if r == null:
				continue
			_late_seen[id] = r
		var lr: Rect2 = r[1]
		var tr: Transform3D = (r[0] as Transform3D).affine_inverse()
		var wr := Rect2()
		var k := 0
		for q in [lr.position, lr.position + Vector2(lr.size.x, 0.0), lr.end, lr.position + Vector2(0.0, lr.size.y)]:
			var g3: Vector3 = tr * Vector3(q.x, 0.0, q.y)
			wr = Rect2(Vector2(g3.x, g3.z), Vector2.ZERO) if k == 0 else wr.expand(Vector2(g3.x, g3.z))
			k += 1
		out.append([r[0], lr, wr])
	return out

## a place built by hand: its script is obra.gd's (or the Petril's, which obra.gd came from) or descends from it
func _hand_built(n: Node) -> bool:
	var s: Script = n.get_script()
	while s != null:
		var p := s.resource_path
		if p.ends_with("/obra.gd") or p.ends_with("/petril.gd"):
			return true
		s = s.get_base_script()
	return false

## 0 where nothing may grow, else how thick they may grow there (1 on bare ground, less on fields)
func _ground_ok(p: Vector2) -> float:
	var list = MapData._seg_grid.get(Vector2i(MapData._cell(p.x), MapData._cell(p.y)))
	if list != null:
		for s in list:
			var need: float = 0.4 if int(s.road["k"]) == 1 else (0.8 if int(s.road["k"]) == 2 else 3.5)      # (asphalt has its pavement)
			if MapData.seg_point(s, p).distance_to(p) - s.hw < need:
				return 0.0
	var k := _gk(p.x, p.y)
	var blocks = _blocks.get(k)
	if blocks != null:
		for r in blocks:
			if Geometry2D.is_point_in_polygon(p, r):
				return 0.0
	var thick := 1.0
	var areas = _areas.get(k)
	if areas != null:
		for e in areas:
			if Geometry2D.is_point_in_polygon(p, e[0]):
				var kind: int = e[1]
				if kind <= 2 or kind == 5:               # lawn, park, vineyard, water
					return 0.0
				thick = 0.6                              # bare fields, furrows
	for pl in _places:
		var l: Vector3 = (pl[0] as Transform3D) * Vector3(p.x, 0.0, p.y)
		if (pl[1] as Rect2).has_point(Vector2(l.x, l.z)):
			return 0.0
	# (the user, 9 Dec 2026: «Matojos: aparecen en algunas aceras»): not on a house's own pavement and kerb -- its slabs,
	# which stand out of the block's outline --, a floor laid by hand over the ground nor a deck
	# (nor on the pavements carried out to the street, data/aceras_esquinas.json: they are no house's slab)
	if MapData._slab_clear(p) < 1.0:
		return 0.0
	if MapData.on_corner(p):
		return 0.0
	if MapData.floors.has(Vector2i(floori(p.x / MapData.FLOOR_CELL), floori(p.y / MapData.FLOOR_CELL))) or MapData.on_deck(p):
		return 0.0
	return thick

## The trees off the sets far from the town (the user, 10 Dec 2026, after olive crowns showed through the Mercamona's
## first set: «repasa que los interiores no tengan más arbustos/matojos/árboles»): the map's and those grown here stand
## wherever they were worked out, so one inside a set's outline -- or within 3 m of it, for the crown -- is taken away,
## as paseo.gd does with those on its paths (world.gd fell_tree: props.gd only stands up again those it felled itself).
## Each set once, by its outline in the world.
var _treed := {}                # Rect2 (a set's outline in the world) -> true: cleared
func _clear_set_trees(late: Array) -> int:
	var ti: Array = world.tree_info
	if ti.is_empty() or not (ti[0] as Dictionary).has("tm") or not (ti[ti.size() - 1] as Dictionary).has("tm"):
		return 0                                 # (their meshes not made yet)
	var todo := []
	for e in late:
		var wr: Rect2 = e[2]
		if wr.get_center().length() < 900.0 or _treed.has(wr):        # (a place in the town sees to its own trees)
			continue
		_treed[wr] = true
		todo.append(e)
	if todo.is_empty():
		return 0
	var n := 0
	for i in range(ti.size()):
		var t: Dictionary = ti[i]
		if t["down"] or t.get("outdoor_verge",false):
			continue
		var p: Vector2 = t["p"]
		for e in todo:
			if not (e[2] as Rect2).grow(4.5).has_point(p):
				continue
			var l: Vector3 = (e[0] as Transform3D) * Vector3(p.x, 0.0, p.y)
			if (e[1] as Rect2).grow(3.0).has_point(Vector2(l.x, l.z)):
				world.fell_tree(i)
				n += 1
				break
	return n

# ---------------- placing them ----------------
## A slice of the work at a time, as a step of the world's build (world.gd): true while there is more to do. The first
## slice only reads the map; the rays are cast from the next one on, when the world's bodies are in the physics.
var _phase := 0
var _cells: Array = []      # the squares of GRID in or near the town, in order
var _ci := 0
var _noise: FastNoiseLite
var _rng: RandomNumberGenerator
var _q: PhysicsRayQueryParameters3D
var _kept: Array = []
var _tried := 0
var _close := {}                # Vector2i -> true where the plants grow too (within REACH), false where only trees
var _tnoise: FastNoiseLite      # where trees grow at all, and which: olives and almonds, or pines
var _taken := {}                # Vector2i(cell of 8 m) -> [Vector2...]: the trees standing (the map's and these)
var _alcorques: Array = []      # [Vector2 pos, float heading] for the square tree pits on the Madrid-Cádiz pavements
const TREE_GAP := 7.0
var _t0 := 0

func _plant_trees() -> void:
	world.add_trees(trees)
	# Hand-planted groves are appended last in plot order. Fit the same
	# instance transforms on both a cache hit and a fresh planting.
	if MapData.town=="":
		var first: int = world.tree_info.size()
		for i in range(world.street_plots.size()-1,-1,-1):
			var plot: Dictionary = world.street_plots[i]
			if plot.has("grove"):
				first -= plot.grove.size()
				if plot.has("fit_trees"):
					plot.fit_trees.call(world,first,plot.grove)

func step() -> bool:
	var stop := Time.get_ticks_usec() + 12000
	if _phase == 0:
		_t0 = Time.get_ticks_msec()
		_index_places()
		var t1 := Time.get_ticks_msec()
		var cached := _load()
		var t2 := Time.get_ticks_msec()
		if not cached.is_empty():
			restored_plants = true
			_show(cached["bufs"])
			_near_layer()
			var t3 := Time.get_ticks_msec()
			trees = cached["trees"]
			_plant_trees()
			_phase = 2
			ready_done = true
			if OS.get_cmdline_user_args().has("--timing"):
				print("dry plants: %d and %d trees from the cache in %d ms (the places' outlines %d, reading %d, showing %d, the trees %d)" % [count, trees.size(), Time.get_ticks_msec() - _t0,
					t1 - _t0, t2 - t1, t3 - t2, Time.get_ticks_msec() - t3])
			return false
		_index()
		var near := {}
		for k in _blocks:
			for dx in range(-TREE_REACH, TREE_REACH + 1):
				for dz in range(-TREE_REACH, TREE_REACH + 1):
					var nk: Vector2i = k + Vector2i(dx, dz)
					var close: bool = absi(dx) <= REACH and absi(dz) <= REACH
					near[nk] = near.get(nk, false) or close
		_cells = near.keys()
		_close = near
		_cells.sort()
		_noise = FastNoiseLite.new()
		_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		_noise.seed = 21
		_noise.frequency = 1.0 / 45.0
		_rng = RandomNumberGenerator.new()
		_rng.seed = 2111
		_q = PhysicsRayQueryParameters3D.new()
		_q.collide_with_areas = false
		_tnoise = FastNoiseLite.new()
		_tnoise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		_tnoise.seed = 2411
		_tnoise.frequency = 1.0 / 140.0
		for t in world.tree_info:
			_take(t["p"])
		_phase = 1
		return true
	if _phase == 1:
		var space := get_world_3d().direct_space_state
		while _ci < _cells.size():
			var cell: Vector2i = _cells[_ci]
			_ci += 1
			for n in range(25 if _close[cell] else 0):
				var p := Vector2((cell.x * GRID) + (n % 5 + _rng.randf()) * STEP, (cell.y * GRID) + (n / 5 + _rng.randf()) * STEP)
				var roll := _rng.randf()
				var base := clampf((_noise.get_noise_2d(p.x, p.y) + 0.15) * 1.1, 0.02, 0.7)      # (in loose patches)
				if roll >= base + 0.45:
					continue
				_tried += 1
				var thick := _ground_ok(p)
				if thick <= 0.0:
					continue
				var near := 0.0
				var room: float = MapData.room_at(p)
				if room < 0.3:
					continue                              # (not right against a wall)
				if room < 2.5:
					near = 0.3                            # at the foot of a wall
				if MapData.road_edge_dist(p) < 6.0:
					near += 0.15                          # the roadside, past the pavement
				if roll >= (base + near) * thick:
					continue
				var h: float = MapData.height(p)          # a ray down: it must meet the bare terrain
				_q.from = Vector3(p.x, h + 40.0, p.y)
				_q.to = Vector3(p.x, h - 1.0, p.y)
				var hit := space.intersect_ray(_q)
				if not hit.is_empty() and absf(float(hit["position"].y) - h) < 0.05 and float(hit["normal"].y) > 0.85:
					_kept.append(p)
			_try_tree(cell, space)
			if Time.get_ticks_usec() > stop:
				return true
		_track_walls(space)
		_avenue_trees(space)
		for ht in (HAND_TREES if MapData.town == "" else []):      # (set by hand in Madridejos: none in a town to travel to)
			trees.append((ht as Array).duplicate())
			_take(Vector2(float(ht[0]), float(ht[1])))
		for i in range(0, OLIVAR_TC.size(), 4):
			trees.append([OLIVAR_TC[i], OLIVAR_TC[i + 1], 1, OLIVAR_TC[i + 2], OLIVAR_TC[i + 3], true])     # (an olive, with its fruit if the world takes it)
			_take(Vector2(OLIVAR_TC[i], OLIVAR_TC[i + 1]))
		if MapData.town == "":
			for plot in world.street_plots:
				for ht in plot.get("grove",[]):
					trees.append(ht.duplicate())
					_take(Vector2(ht[0],ht[1]))
		var bufs := _plant(_kept, _rng)
		_add_alcorques(bufs)
		_show(bufs)
		_near_layer()
		_plant_trees()
		_save(bufs)
		_phase = 2
		ready_done = true
		if OS.get_cmdline_user_args().has("--timing"):
			print("dry plants: %d at %d spots (%d candidates), %d trees (%d avenue), in %d ms" % [count, _kept.size(), _tried, trees.size(), avenue_trees, Time.get_ticks_msec() - _t0])
	return false

## Weeds at the foot of the walls along the dirt tracks (k 1), where casas.gd lays no slabs (the user, 2 Dec 2026:
## "que sean de tierra y con alguna mala hierba"): every TRACK_STEP along each track, on each side, a try at a spot
## between its edge and a wall less than 2.5 m away, on the same terms as any other spot (bare ground, a ray down).
const TRACK_STEP := 3.0

func _track_walls(space: PhysicsDirectSpaceState3D) -> void:
	for r in MapData.roads:
		if int(r["k"]) != 1:
			continue
		var pts: PackedInt32Array = r["p"]
		var hw: float = float(r["w"]) * 0.5
		for i in range(pts.size() - 1):
			var a: Vector2 = MapData.nodes[pts[i]]
			var b: Vector2 = MapData.nodes[pts[i + 1]]
			var L := a.distance_to(b)
			if L < 0.5:
				continue
			var u := (b - a) / L
			var nrm := Vector2(-u.y, u.x)
			var s := _rng.randf() * TRACK_STEP
			while s < L:
				for side in [-1.0, 1.0]:
					var off := hw + _rng.randf_range(0.5, 2.2)
					var p: Vector2 = a + u * (s + _rng.randf_range(-0.8, 0.8)) + nrm * (side * off)
					if not _close.get(_gk(p.x, p.y), false) or _rng.randf() >= 0.55:
						continue
					var room: float = MapData.room_at(p)
					if room < 0.3 or room > 2.5 or _ground_ok(p) <= 0.0:
						continue
					_tried += 1
					var h: float = MapData.height(p)
					_q.from = Vector3(p.x, h + 40.0, p.y)
					_q.to = Vector3(p.x, h - 1.0, p.y)
					var hit := space.intersect_ray(_q)
					if not hit.is_empty() and absf(float(hit["position"].y) - h) < 0.05 and float(hit["normal"].y) > 0.85:
						_kept.append(p)
				s += TRACK_STEP

## a tree in this square of GRID, maybe: one try at a spot, where the noise lets trees grow (in stands, with open
## earth between), on open bare earth only (not a field), off the streets and walls, its crown clear of every street,
## block and place, nothing standing where it would be (a fence, a lamp, a sign), and no tree already within TREE_GAP
func _try_tree(cell: Vector2i, space: PhysicsDirectSpaceState3D) -> void:
	var p := Vector2((cell.x + _rng.randf()) * GRID, (cell.y + _rng.randf()) * GRID)
	var roll := _rng.randf()
	var kind_roll := _rng.randf()
	var size := _rng.randf_range(0.8, 1.2)
	var turn := _rng.randf() * TAU
	var tn := _tnoise.get_noise_2d(p.x, p.y)
	var chance := clampf((tn + 0.3) * 0.75, 0.04, 0.5)
	if roll >= chance:
		return
	var thick := _ground_ok(p)
	if thick <= 0.0 or (thick < 1.0 and roll >= chance * 0.3) or MapData.room_at(p) < 4.5 or MapData.road_edge_dist(p) < 4.5:
		return                                   # (on a field only now and then: one by its edge)
	for a in range(6):
		if _ground_ok(p + Vector2.from_angle(TAU * a / 6.0) * 2.6) <= 0.0:
			return
	var k := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for q in _taken.get(k + Vector2i(dx, dz), []):
				if (q as Vector2).distance_to(p) < TREE_GAP:
					return
	var h: float = MapData.height(p)
	_q.from = Vector3(p.x, h + 40.0, p.y)
	_q.to = Vector3(p.x, h - 1.0, p.y)
	var hit := space.intersect_ray(_q)
	if hit.is_empty() or absf(float(hit["position"].y) - h) > 0.05 or float(hit["normal"].y) < 0.9:
		return
	var sq := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	for at in [[1.1, 0.9], [3.2, 2.0]]:          # the trunk, then the crown: nothing there
		ball.radius = at[1]
		sq.shape = ball
		sq.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, h + at[0], p.y))
		if not space.intersect_shape(sq, 1).is_empty():
			return
	var kind := 3 if tn > 0.3 and kind_roll < 0.8 and thick >= 1.0 else (1 if kind_roll < 0.7 else 0)       # pines where the stands are thickest; olives most
	trees.append([p.x, p.y, kind, size, turn])
	_take(p)

func _take(p: Vector2) -> void:
	var k := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
	if not _taken.has(k):
		_taken[k] = []
	_taken[k].append(p)

func _in_block(p: Vector2) -> bool:
	var blocks = _blocks.get(_gk(p.x, p.y))
	if blocks != null:
		for r in blocks:
			if Geometry2D.is_point_in_polygon(p, r):
				return true
	return false

func _in_place_pad(p: Vector2, pad: float) -> bool:
	for bounds in _post_bounds:
		if bounds.grow(pad).has_point(p):
			return true
	for pl in _places:
		var l: Vector3 = (pl[0] as Transform3D) * Vector3(p.x, 0.0, p.y)
		if (pl[1] as Rect2).grow(pad).has_point(Vector2(l.x, l.z)):
			return true
	return false

## Shade trees planted in square alcorques along the lateral pavements of the Carretera Antigua de Madrid a Cádiz,
## wherever there are no constructions behind that side (matching Google Maps / PNOA orthophotos).
func _avenue_trees(space: PhysicsDirectSpaceState3D) -> void:
	var arng := RandomNumberGenerator.new()
	arng.seed = 24112
	var ent = world.get("entrada")
	var sq := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	for r in MapData.roads:
		if int(r["k"]) != 0 or String(r["n"]) != MADRID_CADIZ:
			continue
		var pts: PackedInt32Array = r["p"]
		var hw: float = float(r["w"]) * 0.5
		var carry := AVE_STEP * 0.5
		for i in range(pts.size() - 1):
			var a: Vector2 = MapData.nodes[pts[i]]
			var b: Vector2 = MapData.nodes[pts[i + 1]]
			var d := b - a
			var length := d.length()
			if length < 0.5:
				continue
			var u := d / length
			var perp := Vector2(-u.y, u.x)
			var along := carry
			while along <= length:
				var j_along := clampf(along + arng.randf_range(-0.6, 0.6), 0.5, maxf(0.5, length - 0.5))
				var mid := a + u * j_along
				for sgn: float in [-1.0, 1.0]:
					var skip_roll := arng.randf()
					var size := arng.randf_range(0.72, 0.96)
					var turn := arng.randf() * TAU
					if skip_roll < 0.06:                   # small natural gaps along the avenue
						continue
					var out: Vector2 = perp * sgn
					var at: Vector2 = mid + out * (hw + AVE_OFF)
					if world.StreetFaces.VistaAlegre.replaces(at) or world.StreetFaces.Entradas.AccesoSur.sin_arboles(at):
						continue
					if ent != null and out.x < 0.0 and at.y >= -1685.0 and at.y <= -1620.0:
						continue                           # keep the north entrance welcome wall & sign sightline open
					var list = MapData._seg_grid.get(Vector2i(MapData._cell(at.x), MapData._cell(at.y)))
					var road_ok := true
					if list != null:
						for s in list:
							var ed: float = MapData.seg_point(s, at).distance_to(at) - s.hw
							if String(s.road["n"]) == MADRID_CADIZ:
								if ed < 1.15:
									road_ok = false
									break
							else:
								var need: float = 4.2 if int(s.road["k"]) == 0 else 2.2
								if ed < need:
									road_ok = false
									break
					if not road_ok:
						continue
					if _in_block(at) or _in_block(at + out * 2.5) or _in_block(at + out * 6.0):
						continue
					if MapData.room_at(at) < 7.5 or MapData.room_at(at + out * 4.0) < 8.0:
						continue                           # constructions stand behind this side of the road
					var area_ok := true
					var areas = _areas.get(_gk(at.x, at.y))
					if areas != null:
						for e in areas:
							if Geometry2D.is_point_in_polygon(at, e[0]):
								var ak: int = e[1]
								if ak <= 2 or ak == 5:     # lawn, park, vineyard, water
									area_ok = false
									break
					if not area_ok:
						continue
					if _in_place_pad(at, 4.5) or _in_place_pad(at + out * 5.0, 4.5):
						continue
					var k := Vector2i(floori(at.x / 8.0), floori(at.y / 8.0))
					var spaced := true
					for dx in range(-2, 3):
						for dz in range(-2, 3):
							for q in _taken.get(k + Vector2i(dx, dz), []):
								if (q as Vector2).distance_to(at) < AVE_GAP:
									spaced = false
									break
							if not spaced:
								break
						if not spaced:
							break
					if not spaced:
						continue
					var h: float = MapData.height(at)
					_q.from = Vector3(at.x, h + 40.0, at.y)
					_q.to = Vector3(at.x, h - 1.0, at.y)
					var hit := space.intersect_ray(_q)
					if hit.is_empty() or absf(float(hit["position"].y) - h) > 0.08 or float(hit["normal"].y) < 0.85:
						continue
					var clear := true
					for sp in [[1.1, 0.65], [3.5, 1.55]]:
						ball.radius = sp[1]
						sq.shape = ball
						sq.transform = Transform3D(Basis.IDENTITY, Vector3(at.x, h + sp[0], at.y))
						if not space.intersect_shape(sq, 1).is_empty():
							clear = false
							break
					if not clear:
						continue
					trees.append([at.x, at.y, 0, size, turn])
					_alcorques.append([at, u])
					_take(at)
					avenue_trees += 1
				along += AVE_STEP
			carry = along - length

func _add_alcorques(bufs: Dictionary) -> void:
	for entry in _alcorques:
		var at: Vector2 = entry[0]
		var u: Vector2 = entry[1]
		var up: Vector3 = MapData.normal(at)
		var fwd := Vector3(u.x, 0.0, u.y)
		var right := up.cross(fwd).normalized()
		fwd = right.cross(up).normalized()
		var b := Basis(right, up, fwd)
		var y: float = MapData.height(at) + ROAD_Y + 0.12
		var key := Vector3i(floori(at.x / CELL), floori(at.y / CELL), 3)
		if not bufs.has(key):
			bufs[key] = []
		var o := Vector3(at.x - (key.x + 0.5) * CELL, y, at.y - (key.y + 0.5) * CELL)
		(bufs[key] as Array).append_array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, 1.0, 1.0, 1.0, 1.0])
	for key in bufs:
		if key.z == 3 and bufs[key] is Array:
			bufs[key] = PackedFloat32Array(bufs[key])

## the plants of each spot: one there, and maybe a few more round it where the ground is free too (they grow in clumps)
## Green shrubs put in by hand where the photos have them and the dice would not (the user, 1 Dec 2026, of the farm on the
## Camino Viejo de Tembleque: "algo de árboles y matojos de los que hay en las fotos"): [x, z, scale], drawn as the "mata"
const HAND_MATAS := [
	[15.97, -1730.3, 1.07], [15.95, -1728.2, 1.10], [15.93, -1725.2, 1.23], [15.92, -1723.1, 0.94], [15.89, -1720.1, 1.13], [15.87, -1716.9, 0.93],
	[15.86, -1714.8, 1.18], [15.84, -1712.6, 0.92], [15.82, -1709.5, 0.90], [15.80, -1707.4, 0.89], [15.78, -1703.5, 0.94], [15.76, -1701.4, 1.13],
	[15.74, -1698.5, 1.07], [15.72, -1695.1, 0.88], [15.70, -1692.8, 0.94], [15.68, -1689.7, 1.01], [15.66, -1687.6, 0.89], [15.65, -1685.4, 0.92],
	[15.62, -1682.0, 0.97], [15.61, -1679.4, 0.90], [15.59, -1677.0, 0.93], [15.58, -1675.1, 0.94], [15.55, -1672.0, 1.17], [15.53, -1668.6, 1.15],
	[15.52, -1666.8, 0.82], [18.88, -1772.6, 0.89], [18.60, -1768.7, 1.21], [18.43, -1766.4, 1.02], [18.26, -1764.0, 1.07], [18.17, -1762.7, 1.00],
	[17.95, -1759.6, 0.91], [17.75, -1756.8, 0.99], [17.64, -1755.3, 1.17], [17.43, -1752.3, 1.00], [17.21, -1749.3, 1.06], [17.09, -1747.6, 0.92],
	[16.84, -1744.1, 0.98], [16.63, -1741.1, 0.94],
	# Monjas 22's weedy yard (the user, 2 Dec 2026: «malas hierbas»; casas.gd _mon_22n): along its walls and over it, and one
	# in front of the hidden saffron in the nook between the sheds' fronts
	[-442.6, -32.7, 0.7], [-441.4, -32.2, 0.55], [-440.9, -31.9, 1.35], [-441.5, -32.7, 1.1], [-438.6, -31.0, 0.8], [-436.6, -30.1, 0.6], [-433.9, -29.2, 0.75],
	[-432.7, -28.3, 0.5], [-444.5, -29.6, 0.6], [-441.5, -28.6, 0.45], [-435.7, -27.8, 0.5], [-443.4, -31.0, 0.65],
	# the gardens of the Calle de las Viñas and their corner on the Camino de las Sierras (the user, 5 Dec 2026: «pondría algún
	# árbol y arbusto (donde los hubiese)», Street View 2024): an oleander, a shrub, roses, the bushes at the corner trees' feet
	[-435.9, 222.4, 2.2], [-436.9, 222.2, 2.0], [-436.8, 223.2, 1.8], [-408.9, 238.1, 1.5], [-401.3, 241.5, 0.8], [-402.3, 240.9, 0.8], [-403.2, 240.5, 0.7], [-388.2, 263.6, 1.1], [-386.0, 259.8, 1.2], [-382.7, 254.0, 1.2], [-387.2, 261.7, 0.6], [-396.3, 279.2, 1.4],
	# the green hedge behind the mesh of the field on the Camino de las Sierras south of the nave (Street View 2024)
	[-500.02, 440.96, 2.30], [-499.68, 439.92, 2.55], [-498.85, 439.22, 2.80], [-498.51, 438.18, 2.42], [-497.67, 437.47, 2.67], [-497.34, 436.43, 2.30], [-496.50, 435.73, 2.55], [-496.17, 434.69, 2.80], [-495.33, 433.99, 2.42], [-494.99, 432.95, 2.67], [-494.16, 432.25, 2.30], [-493.82, 431.21, 2.55], [-492.99, 430.50, 2.80], [-492.65, 429.46, 2.42], [-491.81, 428.76, 2.67], [-491.48, 427.72, 2.30], [-490.64, 427.02, 2.55], [-490.30, 425.98, 2.80], [-489.47, 425.28, 2.42], [-489.13, 424.24, 2.67], [-488.30, 423.53, 2.30], [-487.96, 422.49, 2.55], [-487.12, 421.79, 2.80], [-486.79, 420.75, 2.42], [-485.95, 420.05, 2.67], [-485.62, 419.01, 2.30], [-484.78, 418.31, 2.55], [-484.44, 417.27, 2.80], [-483.61, 416.56, 2.42], [-480.09, 411.34, 2.67], [-479.75, 410.30, 2.30], [-478.92, 409.59, 2.55], [-478.58, 408.56, 2.80], [-477.75, 407.85, 2.42], [-477.41, 406.81, 2.67], [-476.57, 406.11, 2.30], [-476.24, 405.07, 2.55], [-475.40, 404.37, 2.80], [-475.07, 403.33, 2.42], [-474.23, 402.62, 2.67], [-473.89, 401.59, 2.30], [-473.06, 400.88, 2.55], [-472.72, 399.84, 2.80], [-471.89, 399.14, 2.42], [-471.55, 398.10, 2.67], [-470.71, 397.40, 2.30], [-470.38, 396.36, 2.55], [-469.54, 395.66, 2.80], [-469.20, 394.62, 2.42], [-468.37, 393.91, 2.67], [-468.03, 392.87, 2.30], [-467.20, 392.17, 2.55], [-466.86, 391.13, 2.80],
]
## Trees put in by hand: [x, z, kind, size, turn] (kinds as in world.gd: 1 the olive). A small olive in Monjas 22's yard
## (the user, 2 Dec 2026: «un pequeño árbol»; casas.gd _mon_22n)
const HAND_TREES := [[-438.0, -29.0, 1, 0.6, 0.8],
	[-434.9, 224.1, 3, 0.45, 0.3], [-438.3, 222.8, 2, 1.25, 1.1], [-388.7, 263.6, 0, 0.8, 0.5], [-386.5, 259.7, 0, 0.8, 2.0], [-383.3, 254.0, 0, 0.85, 4.1], [-396.1, 277.7, 0, 0.8, 1.3],
	[-505.32, 448.48, 2, 0.80, 0.0], [-502.64, 444.50, 2, 0.90, 0.0], [-501.05, 442.13, 2, 0.95, 0.0], [-499.07, 439.19, 2, 1.10, 0.0], [-497.84, 437.36, 2, 1.00, 0.0], [-496.05, 434.71, 2, 1.20, 0.0], [-493.15, 430.39, 2, 1.15, 0.0], [-490.14, 425.91, 2, 1.20, 0.0], [-487.18, 421.51, 2, 1.15, 0.0], [-484.28, 417.20, 2, 1.20, 0.0], [-479.70, 410.40, 2, 1.05, 0.0], [-476.18, 405.17, 2, 1.15, 0.0], [-473.06, 400.52, 2, 1.10, 0.0], [-469.76, 395.63, 2, 1.20, 0.0], [-468.14, 393.22, 2, 0.85, 0.0], [-460.94, 381.38, 0, 0.9, 0.7], [-458.29, 375.71, 0, 0.95, 2.9], [-452.02, 362.26, 0, 0.95, 4.4], [-575.38, 323.39, 0, 1.30, 0.4], [-572.43, 327.77, 0, 1.10, 2.2], [-577.08, 317.62, 0, 1.00, 4.0], [-561.48, 309.20, 2, 1.15, 0.0], [-563.45, 309.12, 2, 1.20, 0.0], [-565.33, 309.07, 2, 1.25, 0.0], [-566.85, 302.72, 0, 0.80, 1.1], [-534.56, 321.53, 0, 0.85, 0.0], [-537.69, 327.79, 0, 0.90, 1.3], [-540.82, 334.06, 0, 0.85, 2.6], [-543.95, 340.32, 0, 0.90, 3.9], [-547.08, 346.58, 0, 0.85, 5.2], [-527.46, 323.41, 0, 0.80, 0.9], [-526.56, 328.32, 0, 0.70, 3.3], [-527.90, 342.19, 0, 0.55, 0.0], [-522.53, 344.87, 0, 0.60, 0.7], [-517.17, 347.55, 0, 0.65, 1.4], [-511.80, 350.23, 0, 0.55, 2.1], [-506.44, 352.91, 0, 0.60, 2.8], [-501.07, 355.59, 0, 0.65, 3.5], [-495.71, 358.27, 0, 0.55, 4.2], [-527.67, 348.45, 0, 0.60, 0.0], [-522.31, 351.13, 0, 0.65, 0.7], [-516.94, 353.81, 0, 0.55, 1.4], [-511.58, 356.49, 0, 0.60, 2.1], [-506.21, 359.17, 0, 0.65, 2.8], [-500.85, 361.85, 0, 0.55, 3.5], [-495.48, 364.53, 0, 0.60, 4.2], [-440.57, 346.14, 3, 0.80, 0.3], [-434.83, 337.35, 3, 0.90, 1.7], [-429.64, 329.39, 3, 0.85, 3.1], [-425.27, 322.69, 3, 0.80, 4.4], [-427.12, 326.26, 0, 0.55, 0.8],
	[-504.79, 476.31, 0, 1.3, 0.4], [-503.0, 484.0, 0, 1.5, 2.1], [-500.6, 494.6, 0, 1.25, 3.7], [-489.0, 478.0, 0, 1.0, 1.2], [-491.0, 491.0, 0, 0.85, 5.0],
	[-498.0, 472.0, 0, 0.6, 2.6], [-496.0, 514.0, 0, 0.8, 0.9], [-484.0, 524.0, 0, 0.9, 4.1], [-525.0, 511.65, 0, 1.2, 1.9], [-533.0, 535.0, 0, 1.6, 3.3],
	[-530.0, 545.0, 0, 1.4, 0.2], [-540.0, 552.0, 0, 1.3, 2.8],
	[-503.1, 582.0, 0, 1.0, 1.1], [-501.0, 597.5, 0, 1.1, 2.3], [-496.5, 601.0, 3, 1.2, 0.6], [-491.5, 603.0, 0, 0.9, 4.4], [-485.5, 599.5, 2, 1.0, 0.0], [-409.8, 584.0, 0, 1.3, 3.0]]      # (the stone pines on the Camino de las Sierras' verge by block 37889, 5 Dec 2026: kind 3) (the yards west of the Camino de las Sierras' naves, 5 Dec 2026) (the cypresses of the field and the nave's round trees on the Camino de las Sierras, 5 Dec 2026: kind 2) (the Viñas, 5 Dec 2026: a fan palm as a bare trunk under a small crown -- kind 3 --, a cedar, the corner's round trees)
## (the batch C sheet, 6 Dec 2026, above: the big trees of the stream's banks by the bridge of the Camino de las Sierras,
## the one by the track to the huts, those south of the bridge; IGN orthophoto and Street View, November 2024)
## The olive grove behind the roofless huts (OpenStreetMap has it as farmland; the user, 6 Dec 2026, of the batch C sheet:
## «Me faltan árboles»): each tree where the IGN orthophoto shows its crown, read off the photo as a dark blob
## (scratchpad of Texturas, area 73 of map.json): x, z, size, turn, one after another
const OLIVAR_TC := [-445.7, 398.8, 0.93, 3.2, -438.5, 400.8, 0.53, 2.9, -432.9, 402.4, 0.57, 3.1, -449.7, 404.8, 0.75, 1.3, -426.5, 404.8, 0.65, 1.6, -443.7, 406.0, 0.71, 0.2, -419.7, 407.2, 0.52, 2.7, -436.5, 408.8, 0.53, 2.7, -412.1, 409.2, 0.72, 5.9, -453.7, 410.8, 0.96, 1.3, -430.1, 410.8, 0.87, 5.4, -406.5, 411.6, 0.79, 5.0, -462.4, 412.8, 0.54, 6.0, -446.9, 412.8, 0.47, 1.4, -423.7, 413.2, 0.98, 1.7, -399.3, 413.2, 0.56, 0.3, -440.5, 414.8, 0.79, 1.5, -416.1, 414.8, 0.64, 3.9, -457.2, 415.6, 0.88, 4.9, -392.9, 415.6, 0.63, 6.1, -433.3, 417.2, 0.88, 0.9, -410.5, 417.2, 0.85, 4.8, -386.9, 417.6, 0.66, 4.5, -451.3, 418.0, 0.9, 5.4, -427.3, 418.8, 0.63, 2.6, -403.7, 419.6, 0.61, 2.5, -380.1, 420.0, 0.46, 4.5, -444.1, 420.4, 0.82, 2.6, -420.5, 420.4, 0.57, 3.1, -396.1, 421.6, 0.48, 5.8, -460.9, 422.0, 0.88, 3.4, -373.0, 422.0, 0.68, 2.4, -436.9, 422.8, 0.81, 2.6, -413.7, 422.8, 0.74, 4.7, -390.5, 424.0, 0.46, 5.9, -454.4, 424.4, 0.69, 3.4, -430.9, 424.8, 0.92, 0.6, -407.3, 425.6, 0.88, 0.3, -448.1, 426.0, 0.88, 4.5, -384.1, 426.0, 0.92, 4.4, -424.5, 427.2, 0.84, 2.6, -400.5, 427.6, 0.7, 3.7, -465.2, 428.0, 0.82, 3.7, -376.9, 428.0, 0.84, 1.0, -441.3, 428.8, 0.89, 1.3, -417.3, 429.2, 0.52, 1.5, -393.3, 429.2, 0.65, 6.1, -458.4, 430.0, 0.89, 0.8, -369.8, 430.4, 0.59, 4.7, -434.5, 430.8, 0.65, 2.6, -410.5, 431.2, 0.78, 1.7, -387.3, 432.0, 0.49, 3.0, -451.3, 432.4, 0.49, 5.6, -428.1, 432.4, 0.74, 1.1, -404.1, 432.8, 0.95, 2.3, -381.4, 433.6, 0.96, 0.4, -468.4, 434.0, 0.81, 0.4, -444.5, 434.4, 0.8, 3.1, -421.3, 435.2, 0.53, 4.0, -397.7, 435.6, 0.5, 3.9, -462.1, 436.0, 0.66, 3.3, -437.7, 436.0, 0.94, 2.8, -374.2, 436.0, 0.62, 0.0, -414.5, 437.2, 0.69, 3.6, -391.3, 437.6, 0.73, 2.3, -367.4, 438.0, 0.96, 3.0, -455.6, 438.4, 0.86, 2.1, -431.7, 438.4, 0.62, 2.8, -407.3, 439.2, 0.84, 3.0, -472.4, 439.6, 0.91, 5.4, -384.1, 440.0, 0.73, 5.9, -448.9, 440.4, 0.96, 1.2, -424.5, 440.4, 0.72, 4.1, -400.9, 441.2, 0.51, 4.3, -466.0, 442.0, 0.89, 4.7, -377.8, 442.0, 0.61, 4.9, -441.7, 442.4, 0.55, 3.8, -418.1, 443.2, 0.73, 1.4, -394.5, 443.6, 0.54, 3.1, -458.9, 444.0, 0.88, 2.3, -371.0, 444.0, 0.79, 5.4, -434.9, 444.8, 0.86, 5.6, -411.3, 444.8, 0.77, 1.3, -476.0, 445.6, 0.99, 5.2, -452.9, 446.4, 0.77, 4.9, -428.1, 446.4, 0.45, 2.5, -388.1, 446.4, 0.65, 2.5, -404.9, 447.2, 0.64, 1.3, -469.6, 448.0, 0.86, 2.7, -380.9, 448.0, 0.72, 4.7, -446.1, 448.8, 0.92, 0.7, -421.7, 448.8, 0.81, 0.4, -463.2, 449.6, 0.96, 1.5, -398.5, 449.6, 0.74, 1.8, -375.0, 450.4, 0.49, 1.0, -439.3, 450.8, 0.94, 3.2, -414.9, 450.8, 0.58, 6.1, -479.6, 451.6, 0.94, 4.4, -391.3, 451.6, 0.48, 2.6, -368.2, 452.4, 0.62, 1.0, -456.4, 452.8, 0.91, 1.8, -408.9, 452.8, 0.79, 2.5, -432.9, 453.2, 0.82, 3.8, -472.8, 454.0, 0.95, 0.2, -385.3, 454.0, 0.82, 6.3, -449.3, 454.8, 0.98, 5.3, -425.7, 454.8, 0.82, 1.1, -402.1, 455.6, 0.68, 4.8, -466.4, 456.0, 0.91, 1.9, -442.5, 456.0, 0.91, 1.9, -378.9, 456.0, 0.65, 3.9, -418.9, 456.4, 0.99, 3.7, -395.3, 457.2, 0.97, 0.0, -483.6, 457.6, 0.86, 0.7, -371.8, 458.0, 0.81, 4.9, -459.6, 458.4, 0.76, 4.7, -436.1, 458.8, 0.78, 2.4, -476.8, 459.6, 0.86, 0.1, -413.3, 459.6, 0.96, 4.0, -388.5, 459.6, 0.55, 2.0, -452.9, 460.0, 0.72, 6.3, -430.1, 460.8, 0.68, 1.6, -406.1, 461.6, 0.91, 6.0, -470.8, 462.0, 0.9, 2.7, -382.1, 462.0, 0.94, 0.9, -446.9, 462.4, 0.75, 1.7, -422.9, 463.2, 0.79, 3.2, -399.3, 463.6, 0.97, 1.6, -375.8, 464.0, 0.68, 3.8, -463.6, 464.4, 0.97, 4.7, -440.1, 464.4, 0.74, 1.5, -416.1, 465.2, 0.87, 0.6, -392.1, 465.6, 0.88, 4.0, -456.9, 466.0, 0.82, 3.5, -433.3, 467.2, 0.81, 4.6, -386.1, 467.6, 0.75, 6.1, -409.7, 468.0, 0.89, 0.7, -450.9, 468.4, 0.87, 1.5, -426.9, 468.8, 0.86, 0.1, -402.9, 469.2, 0.89, 3.2, -379.4, 469.6, 0.79, 5.6, -443.3, 470.8, 0.62, 3.3, -419.7, 470.8, 0.69, 2.4, -396.5, 471.2, 0.81, 5.1, -437.3, 472.4, 0.64, 3.2, -413.3, 473.2, 0.7, 3.7, -389.7, 473.2, 0.77, 2.2, -454.1, 474.4, 0.92, 4.5, -430.1, 474.4, 0.63, 4.9, -405.7, 475.2, 0.64, 2.0, -382.9, 475.2, 0.81, 0.1, -447.7, 476.4, 0.95, 1.1, -423.7, 476.8, 0.86, 5.2, -400.1, 477.2, 0.99, 3.7, -376.6, 477.6, 0.7, 2.9, -440.9, 478.4, 0.89, 0.4, -417.3, 479.2, 0.74, 3.0, -366.2, 479.2, 0.53, 5.0, -393.3, 479.6, 0.83, 5.9, -434.9, 480.8, 0.85, 3.3, -361.8, 480.8, 0.48, 1.0, -410.5, 481.2, 0.61, 4.6, -386.5, 481.6, 0.66, 4.0, -427.7, 482.8, 0.91, 3.1, -403.7, 483.2, 0.88, 1.8, -380.6, 484.0, 0.89, 0.6, -421.3, 484.8, 0.57, 2.1, -368.2, 485.2, 0.52, 4.4, -396.9, 485.6, 0.79, 0.9, -363.8, 486.8, 0.52, 3.3, -414.1, 487.2, 0.5, 2.5, -390.5, 487.6, 0.82, 0.7, -431.3, 488.4, 0.84, 1.2, -407.7, 489.6, 0.92, 0.5, -384.1, 489.6, 0.81, 3.9, -369.8, 490.0, 0.51, 4.2, -424.9, 490.8, 0.64, 3.2, -401.3, 490.8, 0.89, 2.7, -418.1, 492.8, 0.73, 0.6, -394.5, 493.6, 0.84, 0.4, -411.3, 495.2, 0.8, 5.4, -387.3, 495.6, 0.9, 3.1, -404.9, 496.8, 0.52, 3.5, -372.6, 498.8, 0.52, 5.1, -398.1, 499.2, 0.86, 4.5, -367.4, 500.4, 0.92, 4.4, -390.9, 501.2, 0.84, 5.8, -408.5, 503.2, 0.91, 1.7, -384.9, 503.2, 0.83, 0.9, -401.7, 504.8, 0.93, 0.6, -374.6, 506.0, 0.52, 5.1, -395.3, 507.2, 0.83, 3.0, -388.5, 509.6, 0.74, 2.4, -405.3, 511.2, 0.67, 0.0, -376.6, 512.4, 0.67, 5.1, -398.9, 513.2, 0.82, 3.7, -371.4, 514.4, 0.9, 5.9, -392.5, 515.6, 0.74, 5.7, -408.9, 517.2, 0.79, 6.1, -378.1, 518.0, 0.46, 1.7, -402.5, 518.8, 0.83, 0.1, -373.0, 520.4, 0.81, 3.1, -395.7, 521.6, 0.72, 5.6, -406.5, 524.8, 0.76, 3.3, -375.0, 525.6, 0.47, 4.9, -399.7, 527.2, 0.9, 4.7, -392.9, 529.6, 0.87, 3.4, -381.8, 529.6, 0.76, 4.5, -410.1, 530.8, 0.87, 6.3, -376.2, 532.0, 0.54, 1.8, -403.7, 532.8, 0.88, 0.8, -396.9, 535.6, 0.78, 3.2, -378.1, 536.8, 0.93, 4.3, -406.5, 538.8, 0.92, 1.0, -400.5, 541.2, 0.74, 1.3, -384.6, 541.2, 0.9, 6.0, -379.8, 542.4, 0.98, 1.1, -386.9, 546.4, 0.92, 2.7]
## Green ground (the same sheet: «suelo más verdáceo o con hierbajos»): [how thick, outline x, z, ...]: the stream's bed
## east of the bridge and on south-east along the track, its bed north-west of it, and the waste ground of the huts
## (thinner and greyer)
const HIERBAJOS := [
	[0.95, [-512.3, 500.6, -506.2, 512.8, -498.2, 524.8, -484.6, 538.2, -468.0, 548.6, -450.0, 556.6, -391.7, 577.7, -388.3, 568.3, -446.1, 547.4, -463.6, 539.6, -478.9, 530.1, -490.1, 518.8, -497.7, 507.5, -503.7, 495.4, -512.0, 484.1, -520.0, 489.9]],
	[0.75, [-500, 466, -494, 458, -462, 477, -420, 507, -426, 540, -450, 548, -480, 534, -498, 515, -505, 498, -504, 478]],
	[0.78, [-548.0, 562.0, -500.0, 566.0, -482.0, 574.0, -479.0, 588.0, -486.0, 604.0, -506.0, 614.0, -517.0, 618.0, -548.0, 606.0], false],
	[0.78, [-493.0, 650.0, -470.0, 648.0, -453.0, 652.0, -455.0, 657.0, -467.5, 695.5, -478.0, 693.0, -492.0, 676.0], false],
	[0.78, [-470.0, 647.0, -428.0, 651.0, -429.0, 657.0, -438.0, 658.5, -453.0, 654.5, -468.0, 650.0], false],
	[0.78, [-542.0, 698.0, -505.0, 692.0, -497.0, 700.0, -499.0, 735.0, -540.0, 735.0], false],
	[0.78, [-492.0, 712.0, -470.0, 710.0, -462.0, 735.0, -495.0, 735.0], false],
]
func _plant(kept: Array, rng: RandomNumberGenerator) -> Dictionary:
	var bufs := {}              # Vector3i(square x, square z, kind) -> the MultiMesh buffer: 12 floats of transform, 4 of colour
	var straw := [Color(1.0, 0.97, 0.9), Color(0.9, 0.84, 0.72), Color(0.82, 0.77, 0.7), Color(1.0, 0.9, 0.74)]
	var greens := [Color(1.0, 1.0, 1.0), Color(0.86, 0.92, 0.84), Color(1.05, 1.0, 0.9), Color(0.78, 0.8, 0.76)]
	for p in kept:
		var n := 1 + int(pow(rng.randf(), 1.3) * 8.0)
		for j in range(n):
			var at: Vector2 = p
			if j > 0:
				at = p + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.5, 2.2)
				if _ground_ok(at) <= 0.0:
					continue
			var r := rng.randf()
			var bush := r < 0.18
			var mata := j == 0 and r > 0.9 and MapData.room_at(at) > 2.0       # (one to a clump, in the open)
			var sc := rng.randf_range(0.55, 1.05) if bush else rng.randf_range(0.3, 0.62)
			if mata:
				sc = rng.randf_range(0.6, 1.15)
			var y: float = MapData.height(at) + ROAD_Y - 0.02
			var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc * rng.randf_range(0.85, 1.2), sc, sc * rng.randf_range(0.85, 1.2)))
			var c: Color = (greens[rng.randi() % greens.size()] if mata else straw[rng.randi() % straw.size()]) * rng.randf_range(0.88, 1.05)
			if on_hard_surface(at):
				continue
			var key := Vector3i(floori(at.x / CELL), floori(at.y / CELL), 2 if mata else (1 if bush else 0))
			if not bufs.has(key):
				bufs[key] = []                    # (an Array while it grows: a packed one in a Dictionary is copied on every append)
			var o := Vector3(at.x - (key.x + 0.5) * CELL, y, at.y - (key.y + 0.5) * CELL)
			(bufs[key] as Array).append_array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, 1.0])
	var hand_rng := RandomNumberGenerator.new()        # (their own dice: the shrubs left to chance stay where they were)
	hand_rng.seed = 217
	for hm in (HAND_MATAS if MapData.town == "" else []):
		var at := Vector2(float(hm[0]), float(hm[1]))
		var sc: float = hm[2]
		var y: float = MapData.height(at) + ROAD_Y - 0.02
		var b := Basis(Vector3.UP, hand_rng.randf() * TAU).scaled(Vector3(sc * hand_rng.randf_range(0.85, 1.2), sc, sc * hand_rng.randf_range(0.85, 1.2)))
		var c: Color = greens[hand_rng.randi() % greens.size()] * hand_rng.randf_range(0.88, 1.05)
		var key := Vector3i(floori(at.x / CELL), floori(at.y / CELL), 2)
		if not bufs.has(key):
			bufs[key] = []
		var o := Vector3(at.x - (key.x + 0.5) * CELL, y, at.y - (key.y + 0.5) * CELL)
		(bufs[key] as Array).append_array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, 1.0])
	_hierbajos(bufs)
	for key in bufs:
		bufs[key] = PackedFloat32Array(bufs[key])
	return bufs

## The green of HIERBAJOS: over each outline, on a jittered grid of 1.1 m, a flat patch of green laid on the ground and
## tilted with it (kind 4, _verde_mesh), a green tuft among them every other spot and now and then a shrub. Where the
## dice say "thick" is the share of spots taken; the thin ones (the waste ground) are greyer. Roads and blocks are kept
## clear as for any plant (_ground_ok). Their own dice: the rest stay as they were.
func _hierbajos(bufs: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 611
	var greens := [Color(0.25, 0.36, 0.07), Color(0.2, 0.31, 0.06), Color(0.3, 0.38, 0.1), Color(0.24, 0.3, 0.08), Color(0.33, 0.36, 0.12)]      # (linear, as the material takes them)
	var greys := [Color(0.34, 0.36, 0.16), Color(0.29, 0.32, 0.13), Color(0.38, 0.37, 0.2), Color(0.27, 0.33, 0.11)]
	var tufts := [Color(0.72, 0.95, 0.5), Color(0.8, 0.98, 0.58), Color(0.9, 0.95, 0.62)]
	# Append after the original patches so their seeded distribution stays intact.
	var zones := HIERBAJOS.duplicate()
	if MapData.town == "" and world != null:
		for plot in world.street_plots:
			if plot.has("verge_density"):
				zones.append([plot.verge_density,plot.cleared,true,plot.site])
	for hz in zones:
		var thick: float = hz[0]
		var patches: bool = hz.size() < 3 or bool(hz[2])
		var ring := PackedVector2Array()
		var verge: bool = hz.size() > 3
		if verge:
			ring = hz[1]
		else:
			var flat: Array = hz[1]
			for i in range(0, flat.size(), 2):
				ring.append(Vector2(flat[i], flat[i + 1]))
		var box := Rect2(ring[0], Vector2.ZERO)
		for q in ring:
			box = box.expand(q)
		var step := 1.1
		var x := box.position.x
		while x < box.end.x:
			var z := box.position.y
			while z < box.end.y:
				var at := Vector2(x + rng.randf_range(-0.45, 0.45), z + rng.randf_range(-0.45, 0.45))
				var roll := rng.randf()
				var r2 := rng.randf()
				var sc := rng.randf_range(1.3, 1.9)
				var turn := rng.randf() * TAU
				var lift := rng.randf_range(0.0, 0.025)
				z += step
				if roll > thick or not Geometry2D.is_point_in_polygon(at, ring):
					continue
				# The cleared polygon excludes automatic scrub. Replant only its
				# open soil, away from the pedestrian line, utility boxes and kerb.
				if verge:
					if MapData._slab_clear(at) < 1.0:
						continue
					if MapData.road_edge_dist(at)<2.95 or MapData.room_at(at)<1.17:
						continue
					if hz[3]=="ortega" and absf(at.x+0.76*at.y+427.0)<1.9:
						continue
				elif _ground_ok(at) <= 0.0:
					continue
				var h: float = MapData.height(at)
				var nx: float = MapData.height(at - Vector2(0.6, 0.0)) - MapData.height(at + Vector2(0.6, 0.0))
				var nz: float = MapData.height(at - Vector2(0.0, 0.6)) - MapData.height(at + Vector2(0.0, 0.6))
				var up := Vector3(nx / 1.2, 1.0, nz / 1.2).normalized()
				var tilt := Basis(Quaternion(Vector3.UP, up)) if up.y < 0.9999 else Basis.IDENTITY
				var b := tilt * Basis(Vector3.UP, turn).scaled(Vector3(sc, 1.0, sc * rng.randf_range(0.7, 1.0)))
				var c: Color = greens[rng.randi() % greens.size()] if thick > 0.8 or r2 < 0.5 else greys[rng.randi() % greys.size()]
				if patches:                               # (a third value false: weeds and shrubs only, no green patches -- the user, 6 Dec 2026, of the naves south of the stream)
					_put(bufs, 4, at, h + ROAD_Y + 0.07 + lift, b, c)
				if r2 < 0.5:                              # a green tuft
					var ts := rng.randf_range(0.3, 0.6)
					_put(bufs, 0, at + Vector2.from_angle(turn) * 0.3, h + ROAD_Y - 0.02, Basis(Vector3.UP, turn).scaled(Vector3(ts, ts, ts)), tufts[rng.randi() % tufts.size()])
				elif r2 > 0.94:                           # a shrub
					var ms := rng.randf_range(0.5, 1.0)
					_put(bufs, 2, at, h + ROAD_Y - 0.02, Basis(Vector3.UP, turn).scaled(Vector3(ms, ms, ms)), Color(0.9, 0.95, 0.85))
			x += step

func _put(bufs: Dictionary, kind: int, at: Vector2, y: float, b: Basis, c: Color) -> void:
	if on_hard_surface(at):
		return
	var key := Vector3i(floori(at.x / CELL), floori(at.y / CELL), kind)
	if not bufs.has(key):
		bufs[key] = []
	var o := Vector3(at.x - (key.x + 0.5) * CELL, y, at.y - (key.y + 0.5) * CELL)
	(bufs[key] as Array).append_array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, 1.0])

# Fade whole distant batches before their draw-distance cut. Nearby
# detail uses its own per-plant transition in hierba_cerca.gd.
static func plant_range(mi: MultiMeshInstance3D) -> void:
	Parts._range(mi,FAR)
	mi.visibility_range_end_margin = 24.0
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF

func _show(bufs: Dictionary) -> void:
	var ts0 := Time.get_ticks_msec()
	var meshes := [_tuft_mesh(), _bush_mesh(), _mata_mesh(), _alcorque_mesh(), _verde_mesh()]
	if OS.get_cmdline_user_args().has("--timing"):
		print("dry plants: their four meshes in %d ms, %d squares to show" % [Time.get_ticks_msec() - ts0, bufs.size()])
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	if MapData.town == "" and world.curtidores!=null:
		preload("res://scripts/muelle_curtidores.gd").verge(self,meshes,mat)
	count = 0
	avenue_trees = 0
	var timing := OS.get_cmdline_user_args().has("--timing")
	var args := OS.get_cmdline_user_args()
	_visual = args.has("--sectores-visuales") and not args.has("--todo") and MapData.town == ""
	_predict = _visual and not args.has("--sin-prediccion") and not args.has("--sin-hierba-previa")
	var eligible := (args.has("--matojos-cerca") or _visual) and not args.has("--preparar")
	_streaming = eligible and Parts.draw > 0.0 and int(Settings.data.get("draw", 1)) != 3
	# Starting with unlimited distance still needs the recipes when the
	# player later selects a finite range and revisits a released square.
	if _streaming or (eligible and _visual):
		_store_meshes = meshes
		_store_mat = mat
	var tw := [0, 0, 0, 0, 0]               # (--timing: usec in making the MultiMesh, its buffer, the node, add_child, the range)
	var n := 0
	for key in bufs:
		var buf: PackedFloat32Array = bufs[key]
		if _streaming and key.z < 3:               # pits and green ground stay as before
			_far[key] = [null, buf]
			count += buf.size() / 16
			continue
		var u0 := Time.get_ticks_usec()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = meshes[key.z]
		mm.instance_count = buf.size() / 16
		var u1 := Time.get_ticks_usec()
		mm.buffer = buf
		var u2 := Time.get_ticks_usec()
		if key.z == 3:
			avenue_trees += mm.instance_count
		else:
			count += mm.instance_count
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		if key.z < 3:
			_far[key] = [mi, buf]
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3((key.x + 0.5) * CELL, 0.0, (key.y + 0.5) * CELL)
		var u3 := Time.get_ticks_usec()
		add_child(mi)
		var u4 := Time.get_ticks_usec()
		if key.z >= 3:
			Parts._range(mi,220.0)
		else:
			plant_range(mi)
		if timing:
			var u5 := Time.get_ticks_usec()
			tw[0] += u1 - u0; tw[1] += u2 - u1; tw[2] += u3 - u2; tw[3] += u4 - u3; tw[4] += u5 - u4
			n += 1
			if n == bufs.size():
				print("dry plants: %d squares shown: making %d ms, buffers %d, nodes %d, add_child %d, range %d" % [n, tw[0] / 1000, tw[1] / 1000, tw[2] / 1000, tw[3] / 1000, tw[4] / 1000])
	if _streaming:
		_follow_cameras()
		if timing:
			print("dry plants: --matojos-cerca %d/%d squares resident at setup in %d ms" % [get_child_count(), bufs.size(), Time.get_ticks_msec() - ts0])

## Opt-in only. Keep the CPU buffers, including those outside the camera's square.
## Revisit the window every 16 m. A full cell ahead buys 1.28 s at 180 km/h.
## On a jump, anything within drawing distance is built before this frame is drawn.
const CHECK_STEP := CELL / 4.0
var _streaming := false
var _store_meshes := []
var _store_mat: StandardMaterial3D
var _resident := {}
var _waiting := []
var _views := []
var _last_draw := -1.0
var _visual := false
var _predict := false
var _hint := Vector2.INF
var _prefetched := 0

func snapshot() -> Dictionary:
	return {"enabled": _visual, "streaming": _streaming,
		"resident": _resident.size() if _streaming else _far.size(), "total": _far.size(),
		"waiting": _waiting.size(), "prefetched": _prefetched, "views": _views.size()}

func _materialize(key: Vector3i) -> void:
	var row: Array = _far[key]
	var buf: PackedFloat32Array = row[1]
	if row[0] != null or buf.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _store_meshes[key.z]
	mm.instance_count = buf.size() / 16
	mm.buffer = buf
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _store_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3((key.x + 0.5) * CELL, 0.0, (key.y + 0.5) * CELL)
	add_child(mi)
	plant_range(mi)
	row[0] = mi
	_resident[key] = true

func _follow_cameras() -> void:
	if not is_inside_tree():
		return
	var points := []
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		points.append(Vector2(cam.global_position.x, cam.global_position.z))
	var game = world.get_parent() if world != null else null
	var others = game.get("other_cams") if game != null else null
	if others is Array:
		for c in others:
			if is_instance_valid(c) and c.is_inside_tree():
				var p := Vector2(c.global_position.x, c.global_position.z)
				if not points.has(p):
					points.append(p)
	var hint := Vector2.INF
	if _predict and points.size() == 1 and world != null:
		var lots = world.get("lotes")
		if lots != null and lots.districts != null:
			var shot: Vector3 = lots.districts.destination
			var lead: Vector3 = lots.districts.prediction
			if shot.is_finite():
				hint = Vector2(shot.x, shot.z)
			elif lead.length_squared() > CHECK_STEP * CHECK_STEP:
				hint = points[0] + Vector2(lead.x, lead.z)
	_stream_at(points, hint)

func _stream_at(points: Array, hint := Vector2.INF) -> void:
	if Parts.draw <= 0.0:                           # switched to unlimited in the graphics menu
		for key in _far:
			_materialize(key)
		_streaming = false
		_waiting.clear()
		_resident.clear()
		_views.clear()
		_hint = Vector2.INF
		_last_draw = -1.0
		return
	if points.is_empty():
		return
	var refresh := _last_draw != Parts.draw or points.size() != _views.size()
	if hint.is_finite() != _hint.is_finite() or (hint.is_finite() and hint.distance_squared_to(_hint) >= CHECK_STEP * CHECK_STEP):
		refresh = true
	if not refresh:
		for i in points.size():
			if (points[i] as Vector2).distance_squared_to(_views[i]) >= CHECK_STEP * CHECK_STEP:
				refresh = true
				break
	if refresh:
		_views = points.duplicate()
		_hint = hint
		_last_draw = Parts.draw
		_waiting.clear()
		var needed := {}
		var now := FAR * Parts.draw + 24.0 + CHECK_STEP  # range margin and movement until next check
		var ahead := now + CELL
		for p: Vector2 in points:
			for x in range(floori((p.x - ahead) / CELL), floori((p.x + ahead) / CELL) + 1):
				for z in range(floori((p.y - ahead) / CELL), floori((p.y + ahead) / CELL) + 1):
					var cell := Vector2i(x, z)
					var mid := (Vector2(cell) + Vector2(0.5, 0.5)) * CELL
					var gap := (mid - p).abs()
					if not needed.get(cell, false):
						needed[cell] = maxf(gap.x, gap.y) <= now + CELL * 0.5
		# A predicted view only uses the four optional uploads per frame.
		# Keep all current views mandatory, even if the prediction changes.
		if hint.is_finite():
			for x in range(floori((hint.x - now) / CELL), floori((hint.x + now) / CELL) + 1):
				for z in range(floori((hint.y - now) / CELL), floori((hint.y + now) / CELL) + 1):
					var cell := Vector2i(x, z)
					if not needed.has(cell):
						needed[cell] = false
		for key in _resident.keys():
			if not needed.has(Vector2i(key.x, key.y)):
				var mi: MultiMeshInstance3D = _far[key][0]
				mi.visible = false
				mi.queue_free()
				_far[key][0] = null
				_resident.erase(key)
		for cell in needed:
			for kind in 3:
				var key := Vector3i(cell.x, cell.y, kind)
				if not _far.has(key) or _resident.has(key):
					continue
				if needed[cell]:
					_materialize(key)
				else:
					_waiting.append(key)
	for i in mini(_waiting.size(), 4):
		var key: Vector3i = _waiting.pop_back()
		_materialize(key)
		if _resident.has(key):
			_prefetched += 1

## The squares' plants off the floors of whatever the game builds after them -- a shop's set far off the map, a place
## put up later --: they were worked out (and kept) before those were there (the user, 9 Dec 2026, «Matojos: aparecen
## ... en el interior de talleres»: 20 in the Kebab's set). Looked at again when the world or the game has more children.
var _far := {}                  # Vector3i key -> [its MultiMeshInstance3D or null, its buffer]
var _pruned_at := -1
var _pruned_decks := -1
var _prune_t := 0.0
func _process(dt: float) -> void:
	if not _streaming and _visual and not _store_meshes.is_empty() and Parts.draw > 0.0 and int(Settings.data.get("draw", 1)) != 3:
		# Rebuild the live set once. The normal camera pass releases distant
		# nodes and keeps any already in range without creating duplicates.
		for key in _far:
			if _far[key][0] != null:
				_resident[key] = true
		_streaming = true
	if _streaming:
		_follow_cameras()
	_prune_t += dt
	if _prune_t < 1.5 or _far.is_empty() or (changes == _pruned_at and MapData.decks.size() == _pruned_decks):
		return
	_prune_t = 0.0
	_pruned_at = changes
	_pruned_decks = MapData.decks.size()
	prune_far()

func prune_far() -> int:
	var gone := 0
	var late := late_places()
	_clear_set_trees(late)
	var decked := {}                             # (and off the decks laid since: a terrace, a shop's floor, the game's own)
	MapData.on_deck(Vector2.ZERO)                # (its cells worked out, if the decks changed)
	for dc in MapData._deck_cells:
		decked[Vector2i(floori(dc.x * MapData.DECK_CELL / CELL), floori(dc.y * MapData.DECK_CELL / CELL))] = true
	if late.is_empty() and decked.is_empty():
		return 0
	for key in _far:
		var cell := Rect2(Vector2(key.x, key.y) * CELL, Vector2(CELL, CELL))
		var here: Array = late.filter(func(e): return (e[2] as Rect2).intersects(cell))
		var on_decks: bool = decked.has(Vector2i(key.x, key.y))
		if here.is_empty() and not on_decks:
			continue
		var buf: PackedFloat32Array = _far[key][1]
		var keep := PackedFloat32Array()
		var cx: float = (key.x + 0.5) * CELL
		var cz: float = (key.y + 0.5) * CELL
		for j in range(0, buf.size(), 16):
			var w := Vector3(cx + buf[j + 3], 0.0, cz + buf[j + 11])
			var inside: bool = on_decks and MapData.on_deck(Vector2(w.x, w.z))
			for e in here:
				var l: Vector3 = (e[0] as Transform3D) * w
				if (e[1] as Rect2).has_point(Vector2(l.x, l.z)):
					inside = true
					break
			if inside:
				gone += 1
			else:
				keep.append_array(buf.slice(j, j + 16))
		if keep.size() != buf.size():
			var mi: MultiMeshInstance3D = _far[key][0]
			if mi != null:
				var mm := mi.multimesh
				mm.instance_count = keep.size() / 16
				if keep.size() > 0:
					mm.buffer = keep
			_far[key][1] = keep
			count -= (buf.size() - keep.size()) / 16
	return gone

## the weeds round the camera (hierba_cerca.gd: the user, 6 Dec 2026, «Más en todo el campo»): not while the game is
## only being prepared (--preparar)
func _near_layer() -> void:
	if OS.get_cmdline_user_args().has("--preparar"):
		return
	load("res://scripts/hierba_cerca.gd").start(self)


# ---------------- kept from one time to the next ----------------
## Worked out once and kept (as world.gd keeps the ground's sheets): again only when the map, the places built by
## hand or VERSION change; the self-test uses the same (where they grow is no test's business, and it saves seconds a run).
const Garage = preload("res://scripts/garage.gd")
const CACHE := "user://matojos.cache"
const VERSION := 112        # (112: bajada del Olvido, 111: el vuelo de las Aspas, 110: paso bajo las placas, 109: vendimia en la bodega, 108: Camino Hondo, 107: la bascula de los silos, 106: descenso del Amarguillo, 105: cubiertas de Curtidores, 104: muelle de Curtidores, 103: saltos de tierra, 102: las fincas de Por dos palmos, 101: losas, casetas, balsas y caminos, 100: patio privado de Arroyuelo Alto, 99: las aceras altas, una caja por grupo y no una para todo el pueblo; 98: fuera de las aceras de esquina y de la entrada de los talleres; 97: fuera de las aceras nuevas, data/aceras_suelos.json; 96: el pasaje de la Rosa, 95: la salida a Villacañas, 94: el lado de poniente de la carretera antigua, 93: la Calle del Santo, 92: el Suspiro y los árboles del bulevar, 91: la trasera de la bodega de Villacañas, 90: las farolas del campo de la N-IV y tres árboles de la avenida, 89: la prolongación de Santa Ana, 88: las farolas de la N-IV en su sitio, 87: el resto de la N-IV y la esquina de Cipreses, 86: el acceso sur por la carretera antigua, 85: las explanadas de la N-IV junto al Mercamona, 84: Amarguillo, stretch 2, 83: el río Amarguillo, 82: los frentes de la N-IV en Pedro Salinas, 80: el cauce de la variante sur, 79: el Camino Hondo y los campos de la avenida de la Constitución, 78: el norte de la avenida de la Constitución, 77: las fincas del Camino de las Sierras, 76: entradas de talleres y aceras de solares, 75: Don Pedro y Los Ángeles, 73–74: entradas norte, 72: Villacañas 12 y 14, 71: cine de Amarguillo, 70: Cipreses 5-A y Buen Suceso, 69: patios de Ilusión, Socorro y Soledad, 68: cuatro calles recuperadas; 66–67: five vacant plots; 65: closed blocks at Arroyuelo Bajo and Clavel; 62–63: Consuegra trees, Monjas and Juan XXIII; 60–61: Vista Alegre grove and shoulders; 59: Oliva pollards; 58: individual street posts; 56–57: Ruiseñor, 55: street floors; 54: raised verges and field; 53: Reyes Católicos and Nueva; 51: Oasis courts; 48: Turleque verges and pines; 46: Cervantes neighbors; 45: Monjas and six infills; 44: Clavel, Cipreses y cierres; 43: Travesía de las Viñas, cierre del callejón; 41: Cipreses gates and builder's yard; 39: Arroyuelo Medio orchards; 37: Santo and Huertos enclosures; 36: Úrsula rear courts and Ugena park; 35: Ugena garden and street enclosures; 34: Plaza de la Magdalena; 33: Sueños playground and new street plots; 32: zone roads; 31: none on the houses' pavements, floors laid by hand, decks or in the garages' bays; 29: the hostal's gravel out to the road, the paving before tur_7801; 28: the gravel before the hostal of the Carretera Antigua, ate_10g; 27: one more forecourt; 26: the forecourts of the Carretera Antigua, PAVED_RINGS; 25: and on west to x -316 between the house's back and the office, Pretil 6 Dec; 24: that yard reaches the house's east wall, x -302; 23: Plásticos Gaspar's paved yard, PAVED_YARDS; 22: no green patches round those naves; 21: the trees and weeds round the naves south of the stream, 6 Dec 2026; 19, 20: the batch C's trees, olive grove and green ground by the bridge, 6 Dec 2026; 11, 12: the Viñas gardens, 13-17: the Camino de las Sierras, 5 Dec 2026, 18: its first dirt track by hand, 6 Dec; 2, 3: trees & shrubs; 4: Madrid-Cádiz roadside pavement trees + alcorques, 24 Nov 2026; 5: HAND_MATAS, 1 Dec; 6-9: no slabs along dirt tracks, casas.gd, and _track_walls, 2 Dec; 10: Monjas 22's yard, HAND_TREES)

func _key() -> String:
	var sig := 0.0
	for bounds in _post_bounds:
		sig += bounds.position.x * 0.37 + bounds.position.y * 0.11
	for pl in _places:
		var r: Rect2 = pl[1]
		sig += r.position.x * 0.37 + r.position.y * 0.11 + r.size.x + r.size.y * 3.0
	var slabs := FileAccess.get_md5("res://data/aceras_enlaces.json") if MapData.town == "" else ""
	slabs += "-" if MapData.corners().is_empty() else FileAccess.get_md5("res://data/aceras_esquinas_pisar.json")      # (_ground_ok: on_corner)
	slabs += FileAccess.get_md5(MapData.data_file("aceras_suelos.json"))      # (_ground_ok: none on a floor laid by hand)
	return "%d|%s|%d|%.1f" % [VERSION, FileAccess.get_md5(MapData.data_file("map.json")), _places.size(), sig] + slabs

const Envio = preload("res://scripts/envio.gd")      # (the package may bring it made: envio.gd)
func _load() -> Dictionary:
	var kept := _read()
	if kept.is_empty() and Envio.fetch("matojos.cache"):
		kept = _read()
	return kept

func _read() -> Dictionary:
	var path := Envio.user_path("matojos.cache")
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return {}
	var kept = f.get_var()
	if kept is Dictionary and kept.get("key", "") == _key() and kept.get("bufs") is Dictionary and kept.get("trees") is Array:
		return kept
	return {}

func _save(bufs: Dictionary) -> void:
	var f := FileAccess.open_compressed(Envio.user_path("matojos.cache"), FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f != null:
		f.store_var({"key": _key(), "bufs": bufs, "trees": trees})

# ---------------- what they look like ----------------
## a tuft of dead grass, a metre tall at scale 1: blades bent out from the foot, darker there, straw at the tips
static func _tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var foot := Color(0.33, 0.26, 0.16)
	var tip := Color(0.64, 0.54, 0.34)
	for i in range(15):
		var ang := TAU * i / 15.0 + rng.randf_range(-0.3, 0.3)
		var hgt := rng.randf_range(0.5, 1.0)
		var lean := rng.randf_range(0.2, 0.7)
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-d.z, 0.0, d.x) * rng.randf_range(0.06, 0.09)
		var b := d * 0.05
		var m := d * (0.05 + lean * hgt * 0.3) + Vector3(0.0, hgt * 0.55, 0.0)
		var t := d * (0.05 + lean * hgt) + Vector3(0.0, hgt, 0.0)
		var mc := foot.lerp(tip, 0.6)
		_tri(st, b - side, b + side, m + side * 0.7, foot, foot, mc)
		_tri(st, b - side, m + side * 0.7, m - side * 0.7, foot, mc, mc)
		_tri(st, m - side * 0.7, m + side * 0.7, t, mc, mc, tip)
	return st.commit()

## a dry bush, a metre tall at scale 1: grey-brown stems out of one foot, each with a twig or two off it
static func _bush_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var foot := Color(0.36, 0.3, 0.24)
	var tip := Color(0.62, 0.55, 0.43)
	for i in range(8):
		var ang := TAU * i / 8.0 + rng.randf_range(-0.35, 0.35)
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var top := d * rng.randf_range(0.25, 0.5) + Vector3(0.0, rng.randf_range(0.6, 1.0), 0.0)
		_stem(st, Vector3.ZERO, top, 0.035, foot, tip)
		for k in range(2):
			var from: Vector3 = top * rng.randf_range(0.4, 0.75)
			var out := (d.rotated(Vector3.UP, rng.randf_range(-1.2, 1.2)) * rng.randf_range(0.15, 0.3) + Vector3(0.0, rng.randf_range(0.1, 0.3), 0.0))
			_stem(st, from, from + out, 0.02, foot.lerp(tip, 0.5), tip)
	return st.commit()

## a shrub of the dry land (retama, romero, coscoja), a metre tall at scale 1: a lumpy low mound of grey-green, darker
## underneath, made of a few overlapping blobs so it is never a clean ball
static func _mata_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var under := Color(0.2, 0.24, 0.15)
	var top := Color(0.43, 0.5, 0.32)
	for b in range(4):
		var c := Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(0.3, 0.5), rng.randf_range(-0.3, 0.3)) if b > 0 else Vector3(0.0, 0.45, 0.0)
		var rad := Vector3(0.45, 0.42, 0.45) * (1.0 if b == 0 else rng.randf_range(0.55, 0.8))
		var rows := 4
		var cols := 7
		var pts := []
		for i in range(rows + 1):
			var ring := []
			var la := PI * (0.5 - float(i) / rows)
			for j in range(cols):
				var lo := TAU * j / cols + (0.4 if i % 2 == 1 else 0.0)
				var d := Vector3(cos(la) * cos(lo), sin(la), cos(la) * sin(lo))
				var v := c + d * rad * rng.randf_range(0.85, 1.12)
				v.y = maxf(v.y, 0.0)
				ring.append([v, d])
			pts.append(ring)
		for i in range(rows):
			for j in range(cols):
				var q := [pts[i][j], pts[i][(j + 1) % cols], pts[i + 1][(j + 1) % cols], pts[i + 1][j]]
				for tri in [[0, 1, 2], [0, 2, 3]]:
					for e in tri:
						var v: Vector3 = q[e][0]
						var d: Vector3 = q[e][1]
						st.set_color(under.lerp(top, clampf(v.y / 0.8, 0.0, 1.0)))
						st.set_normal((d + Vector3.UP).normalized())
						st.add_vertex(v)
	return st.commit()

## a stem from a to b: two thin strips crossed, so it shows from every side
static func _stem(st: SurfaceTool, a: Vector3, b: Vector3, w: float, ca: Color, cb: Color) -> void:
	var along := (b - a).normalized()
	var s1 := along.cross(Vector3.UP if absf(along.y) < 0.95 else Vector3.RIGHT).normalized() * w
	var s2 := along.cross(s1).normalized() * w
	for s in [s1, s2]:
		_tri(st, a - s, a + s, b + s * 0.4, ca, ca, cb)
		_tri(st, a - s, b + s * 0.4, b - s * 0.4, ca, cb, cb)

## a square pavement tree pit (alcorque): thin concrete kerb framing a recessed square of dark earth
static func _alcorque_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ro := 0.47            # outer half-size (0.94 m square)
	var ri := 0.37            # inner soil half-size (0.74 m square)
	var yt := 0.042           # kerb top above pavement
	var ys := 0.016           # recessed earth bed
	var yb := -0.14           # skirt into the pavement/verge so gentle slopes never show a gap
	var kerb_top := Color(0.75, 0.72, 0.67)
	var kerb_side := Color(0.58, 0.55, 0.51)
	var soil_mid := Color(0.37, 0.28, 0.19)
	var soil_edge := Color(0.28, 0.21, 0.14)
	# earth bed (4 triangles to center for subtle darker edge)
	var sc := Vector3(0.0, ys + 0.006, 0.0)
	var ic := [Vector3(-ri, ys, -ri), Vector3(ri, ys, -ri), Vector3(ri, ys, ri), Vector3(-ri, ys, ri)]
	var oc := [Vector3(-ro, yt, -ro), Vector3(ro, yt, -ro), Vector3(ro, yt, ro), Vector3(-ro, yt, ro)]
	var it := [Vector3(-ri, yt, -ri), Vector3(ri, yt, -ri), Vector3(ri, yt, ri), Vector3(-ri, yt, ri)]
	var ob := [Vector3(-ro, yb, -ro), Vector3(ro, yb, -ro), Vector3(ro, yb, ro), Vector3(-ro, yb, ro)]
	for i in range(4):
		var j := (i + 1) % 4
		# recessed soil quad
		_tri(st, sc, ic[i], ic[j], soil_mid, soil_edge, soil_edge)
		# kerb top bevel strip
		_tri(st, oc[i], oc[j], it[j], kerb_top, kerb_top, kerb_top)
		_tri(st, oc[i], it[j], it[i], kerb_top, kerb_top, kerb_top)
		# inner kerb drop into soil
		_tri(st, it[i], it[j], ic[j], kerb_side, kerb_side, soil_edge)
		_tri(st, it[i], ic[j], ic[i], kerb_side, soil_edge, soil_edge)
		# outer kerb wall + skirt
		_tri(st, oc[j], oc[i], ob[i], kerb_side, kerb_side, kerb_side)
		_tri(st, oc[j], ob[i], ob[j], kerb_side, kerb_side, kerb_side)
	return st.commit()

## a patch of green ground (HIERBAJOS), a metre across at scale 1: a flat blob of sixteen ragged points, a little
## lighter in its middle; the instance's colour gives its green
static func _verde_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rr := [0.5, 0.36, 0.47, 0.55, 0.33, 0.45, 0.52, 0.4, 0.5, 0.31, 0.46, 0.54, 0.38, 0.49, 0.35, 0.44]
	var mid := Color(1.04, 1.04, 1.0)
	var rim := Color(0.8, 0.82, 0.76)
	for i in range(rr.size()):
		var j := (i + 1) % rr.size()
		var a0 := TAU * i / rr.size()
		var a1 := TAU * j / rr.size()
		_tri(st, Vector3.ZERO, Vector3(cos(a1) * rr[j], 0.0, sin(a1) * rr[j]), Vector3(cos(a0) * rr[i], 0.0, sin(a0) * rr[i]), mid, rim, rim)
	return st.commit()

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	for e in [[a, ca], [b, cb], [c, cc]]:
		st.set_color(e[1])
		st.set_normal(Vector3.UP)              # (lit as the ground they stand on, whichever way a blade faces)
		st.add_vertex(e[0])
