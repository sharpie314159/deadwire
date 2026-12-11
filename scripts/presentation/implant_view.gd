class_name ImplantView
extends RefCounted
## Shows installed cyberware on the first-person arms and the third-person body.

const PATH: String = "res://assets/models/implants/implant_%s.glb"
## Piece name to bone.
const BONES: Dictionary[StringName, StringName] = {
	&"OnChest": &"chest", &"OnHead": &"head", &"OnShinL": &"shin.L", &"OnShinR": &"shin.R"}


## One model per kind of piece worn; the hacks and daemons share a deck on the head.
static func shown(implant: CyberwareData) -> String:
	var id: String = String(implant.id)
	if implant.slot == &"cortex":
		id = "cortex_deck"
	return id if ResourceLoader.exists(PATH % id) else ""


static func dress_arm(arm: Node3D, arm_name: String, installed: Array[CyberwareData]) -> void:
	for implant: CyberwareData in installed:
		var id: String = shown(implant)
		if id.is_empty():
			continue
		var model: Node = (load(PATH % id) as PackedScene).instantiate()
		var piece: Node3D = model.find_child(arm_name, true, false) as Node3D
		if piece != null:
			piece.owner = null
			piece.get_parent().remove_child(piece)
			arm.add_child(piece)
		model.free()


## Hangs each body piece on its bone. Returns what was added, to take off again.
static func dress_body(skeleton: Skeleton3D, installed: Array[CyberwareData]) -> Array[Node]:
	var added: Array[Node] = []
	var done: Dictionary[String, bool] = {}
	for implant: CyberwareData in installed:
		var id: String = shown(implant)
		if id.is_empty() or done.has(id):
			continue
		done[id] = true
		var model: Node = (load(PATH % id) as PackedScene).instantiate()
		for piece_name: StringName in BONES:
			var piece: Node3D = model.find_child(String(piece_name), true, false) as Node3D
			var bone: int = skeleton.find_bone(BONES[piece_name])
			if piece == null or bone < 0:
				continue
			var holder: BoneAttachment3D = BoneAttachment3D.new()
			skeleton.add_child(holder)
			holder.bone_idx = bone
			piece.owner = null
			piece.get_parent().remove_child(piece)
			holder.add_child(piece)
			# The piece was modelled around the body at rest.
			piece.transform = skeleton.get_bone_global_rest(bone).affine_inverse() * piece.transform
			ChromePaint.apply_worn(piece)
			added.append(holder)
		model.free()
	return added
