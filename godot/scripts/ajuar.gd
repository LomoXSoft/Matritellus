extends RefCounted
## Furniture supplied with the house. Separate from the shop pools and prices.
## Spanish, English, exact unrotated dimensions in metres. Front = -Z.
const INFO := {
	"heredada":["Cama de Eufrasia","Eufrasia's bed",Vector3(1.74,0.6,2.05)],
	"armario":["Armario de casa","Family wardrobe",Vector3(1.90,2.1,0.62)],
	"mesilla":["Mesilla con lámpara","Nightstand with lamp",Vector3(0.5,0.6,0.5)],
	"pie_cama":["Alfombra de cama","Bedside rug",Vector3(1.6,0,0.94)],
	"silla_casa":["Silla de madera","Wooden chair",Vector3(0.45,0.6,0.45)],
	"mesa_casa":["Mesa pequeña","Small table",Vector3(0.9,0.74,0.9)],
	"maceta":["Planta de casa","Houseplant",Vector3(0.45,0.8,0.45)],
	"nevera":["Frigorífico","Fridge",Vector3(0.68,1.85,0.66)],
	"comedor":["Mesa con mantel","Dining table",Vector3(1.5,0.76,0.9)],
	"platos":["Platero","Plate rack",Vector3(1.5,2,0.45)],
	"alfombrilla":["Alfombrilla de baño","Bath mat",Vector3(0.8,0,0.5)],
	"sofa_casa":["Sofá del salón","Living room sofa",Vector3(2.2,0.9,0.9)],
	"butaca_casa":["Butaca teja","Russet armchair",Vector3(0.9,0.9,0.8)],
	"alfombra_roja":["Alfombra roja","Red rug",Vector3(2.2,0,1.6)],
	"mesa_salon":["Mesa baja del salón","Low table",Vector3(1,0.4,0.55)],
	"tele_casa":["Mueble con televisión","TV and cabinet",Vector3(1.8,1.25,0.45)],
	"libreria":["Librería","Bookcase",Vector3(1.6,1.9,0.32)],
	"escritorio":["Escritorio con flexo","Desk with lamp",Vector3(1.6,0.76,0.8)],
	"alfombra_azul":["Alfombra azul","Blue rug",Vector3(2.6,0,1.9)],
	"mesa_estudio":["Mesa baja del estudio","Study table",Vector3(0.9,0.4,0.5)],
	"baul_casa":["Baúl del estudio","Study chest",Vector3(1.2,0.55,0.5)]
}

## Stable negative UIDs never use the shop counter. Each row describes the
## initial layout, in house coordinates, followed by any changes during works.
## A player's edited placement (including storage) always wins over a default.
const SETS := {
	-10:["heredada",[0,"sala",-0.7,4.975,0]],
	-11:["armario",[0,"sala",-2.69,3.3,1]],
	-12:["mesilla",[0,"sala",0.57,5.70,0]],
	-13:["pie_cama",[0,"sala",0.79,4.45,3]],
	-14:["silla_casa",[1,"sala",-2.55,1.9,1],[3,"sala",-2.55,5.2,1]],
	-15:["mesa_casa",[1,"sala",1.9,2,0],[2,""]],
	-16:["silla_casa",[1,"sala",1.9,1.3,2],[2,"sala",3.85,1.95,2]],
	-17:["silla_casa",[1,"sala",2.6,2,3],[2,"sala",4.75,1.95,2]],
	-18:["maceta",[1,"sala",2.6,5.5,0],[2,"sala",2.9,0.5,0]],
	-19:["nevera",[2,"sala",6.54,5.67,0],[5,"sala",6.54,0.73,2]],
	-20:["comedor",[2,"sala",4.3,2.6,0]],
	-21:["silla_casa",[2,"sala",3.85,3.25,0]],
	-22:["silla_casa",[2,"sala",4.75,3.25,0]],
	-23:["platos",[2,"sala",6.775,2.35,3],[4,""]],
	-24:["alfombrilla",[3,"bano",-4.4,3.15,0]],
	-25:["sofa_casa",[4,"salon",9.2,5.5,0]],
	-26:["butaca_casa",[4,"salon",10.8,3.6,1]],
	-27:["alfombra_roja",[4,"salon",9.3,3.8,0]],
	-28:["mesa_salon",[4,"salon",9.3,3.8,0]],
	-29:["tele_casa",[4,"salon",9.3,0.28,2]],
	-30:["libreria",[4,"salon",11.24,1.3,3]],
	-31:["maceta",[4,"salon",7.8,5.5,0]],
	-32:["escritorio",[5,"arriba",1.2,13.4,1]],
	-33:["silla_casa",[5,"arriba",2,13.4,3]],
	-34:["alfombra_azul",[5,"arriba",4.9,13.95,0]],
	-35:["butaca_casa",[5,"arriba",4,14.7,2]],
	-36:["butaca_casa",[5,"arriba",5.8,14.7,2]],
	-37:["mesa_estudio",[5,"arriba",4.9,13.7,0]],
	-38:["baul_casa",[5,"arriba",8.35,12,3]],
	-39:["maceta",[5,"arriba",8.15,16.3,0]],
	-40:["maceta",[5,"arriba",1.05,16.3,0]]
}

static func rug(sku: String) -> bool:
	return sku == "m_alfombra" or (INFO.has(sku) and INFO[sku][2].y==0)

static func furnish(items: Array,stage: int,rooms: Dictionary) -> void:
	var existing := {}
	for p in items:
		existing[int(p.uid)] = p
	var added := []
	for uid in SETS:
		var row: Array = SETS[uid]
		var piece: Dictionary = existing.get(uid,{})
		if not piece.is_empty() and not piece.get("original",false):
			continue
		var placement: Array = []
		for i in range(1,row.size()):
			if row[i][0]<=stage:
				placement = row[i]
		if placement.is_empty() and piece.is_empty():
			continue
		if piece.is_empty():
			piece = {"uid":uid,"sku":row[0],"original":true,"x":0,"z":0,"turn":0}
			added.push_front(piece)
		piece.room = placement[1] if placement else ""
		if piece.room!="":
			piece.turn = placement[4]
			var rect := bounds(piece,stage)
			var origin: Vector2 = rooms[piece.room].area.position
			piece.x = roundi((rect.position.x-origin.x)*2)
			piece.z = roundi((rect.position.y-origin.y)*2)
	items.append_array(added)

static func bounds(piece: Dictionary,stage: int) -> Rect2:
	var row: Array = SETS[int(piece.uid)]
	var dims: Vector3 = INFO[piece.sku][2]
	var size := Vector2(dims.x,dims.z) if int(piece.turn)%2==0 else Vector2(dims.z,dims.x)
	var at: Array = row[1]
	for i in range(2,row.size()):
		if row[i][0]<=stage:
			at = row[i]
	return Rect2(Vector2(at[2],at[3])-size*0.5,size)
