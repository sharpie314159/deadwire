extends GutTest
## Installed cyberware shows on the arms and the body.


func test_arm_and_body_pieces_attach() -> void:
	var installed: Array[CyberwareData] = [
		Armoury.implant(&"razor_rails"), Armoury.implant(&"spring_legs"),
		Armoury.implant(&"hack_decoy"), Armoury.implant(&"sniffer_daemon")]
	var arm: Node3D = Node3D.new()
	add_child_autofree(arm)
	ImplantView.dress_arm(arm, "ArmRight", installed)
	assert_eq(arm.get_child_count(), 1)

	var body: Node = (load(PlayerView.BODY_PATH) as PackedScene).instantiate()
	add_child_autofree(body)
	var skeleton: Skeleton3D = body.find_child("Skeleton3D", true, false) as Skeleton3D
	# Two shins and one deck, however many things share it.
	assert_eq(ImplantView.dress_body(skeleton, installed).size(), 3)


func test_every_visible_implant_has_a_model() -> void:
	var missing: PackedStringArray = []
	for file: String in ResourceLoader.list_directory("res://data/cyberware"):
		var implant: CyberwareData = load("res://data/cyberware/" + file) as CyberwareData
		if ImplantView.shown(implant).is_empty():
			missing.append(String(implant.id))
	assert_eq(", ".join(missing), "")
