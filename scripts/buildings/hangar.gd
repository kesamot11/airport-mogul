extends Building

func _ready() -> void:
	_build_mesh()

func _build_mesh() -> void:
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.72, 0.55, 0.42)
	wall_mat.metallic = 0.18
	wall_mat.roughness = 0.62
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.34, 0.27, 0.23)
	roof_mat.metallic = 0.3
	roof_mat.roughness = 0.55
	var door_mat := StandardMaterial3D.new()
	door_mat.albedo_color = Color(0.50, 0.50, 0.54)
	door_mat.metallic = 0.4
	door_mat.roughness = 0.5
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.28, 0.28, 0.32)
	trim_mat.metallic = 0.5
	trim_mat.roughness = 0.45
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.32, 0.5, 0.7)
	glass_mat.metallic = 0.6
	glass_mat.roughness = 0.15

	var w := footprint.x * Grid.TILE
	var d := footprint.y * Grid.TILE
	var h := 2.6

	# Pad
	var pad := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(w + 0.6, 0.05, d + 0.6)
	pad.mesh = pm
	pad.material_override = trim_mat
	pad.position = Vector3(0, 0.025, 0)
	add_child(pad)

	# Walls / box
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	box.mesh = bm
	box.material_override = wall_mat
	box.position = Vector3(0, h * 0.5 + 0.05, 0)
	add_child(box)

	# Curved roof (slightly wider arch)
	var roof := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(w + 0.4, 0.7, d + 0.4)
	roof.mesh = rm
	roof.material_override = roof_mat
	roof.position = Vector3(0, h + 0.4, 0)
	add_child(roof)

	# Roof ridge cap
	var ridge := MeshInstance3D.new()
	var rdm := BoxMesh.new()
	rdm.size = Vector3(w + 0.2, 0.18, 0.5)
	ridge.mesh = rdm
	ridge.material_override = trim_mat
	ridge.position = Vector3(0, h + 0.84, 0)
	add_child(ridge)

	# Big sliding door panels on south face
	for sign in [-1.0, 1.0]:
		var door := MeshInstance3D.new()
		var dmesh := BoxMesh.new()
		dmesh.size = Vector3(w * 0.40, h - 0.4, 0.1)
		door.mesh = dmesh
		door.material_override = door_mat
		door.position = Vector3(sign * w * 0.21, (h - 0.4) * 0.5 + 0.05, d * 0.5 + 0.06)
		add_child(door)

		# Door rail
		var rail := MeshInstance3D.new()
		var rm2 := BoxMesh.new()
		rm2.size = Vector3(w * 0.42, 0.1, 0.1)
		rail.mesh = rm2
		rail.material_override = trim_mat
		rail.position = Vector3(sign * w * 0.21, h - 0.35, d * 0.5 + 0.07)
		add_child(rail)

	# Window strip on side faces
	for sign in [-1.0, 1.0]:
		var wins := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(0.06, 0.4, d * 0.7)
		wins.mesh = wm
		wins.material_override = glass_mat
		wins.position = Vector3(sign * (w * 0.5 + 0.03), h * 0.65, 0)
		add_child(wins)

	# Side trim posts
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var post := MeshInstance3D.new()
			var psm := BoxMesh.new()
			psm.size = Vector3(0.18, h, 0.18)
			post.mesh = psm
			post.material_override = trim_mat
			post.position = Vector3(sx * (w * 0.5 - 0.05), h * 0.5 + 0.05, sz * (d * 0.5 - 0.05))
			add_child(post)
