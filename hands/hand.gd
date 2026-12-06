extends XRNode3D

var gesture:String


func _on_hand_pose_detector_pose_started(p_name: String) -> void:
	gesture = p_name
	$label.text = gesture
	print(p_name)
	if p_name == "Index Pinch":
		var cam = get_viewport().get_camera_3d()
		print("pinch matched, cam = ", cam)
		cam.pressing = true
		cam._press()
	
	if p_name == "Fist":
		for card in get_tree().get_nodes_in_group("card"):
			card.shoot()


func _on_hand_pose_detector_pose_ended(p_name: String) -> void:
	gesture = ""
	$label.text = "none"
	
	if p_name == "Index Pinch":
		var cam = get_viewport().get_camera_3d()
		cam.pressing = false
		cam._release()
	
