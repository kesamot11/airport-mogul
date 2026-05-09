extends Building

func _ready() -> void:
	_build_mesh()

func _build_mesh() -> void:
	var pad_mat := StandardMaterial3D.new()
	pad_mat.albedo_color = Color(0.30, 0.30, 0.34)
	pad_mat.roughness = 0.92
	var tank_mat := StandardMaterial3D.new()
	tank_mat.albedo_color = Color(0.92, 0.46, 0.18)
	tank_mat.metallic = 0.25
	tank_mat.roughness = 0.42
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(0.22, 0.22, 0.26)
	trim.metallic = 0.5
	trim.roughness = 0.4
	var hose_mat := StandardMaterial3D.new()
	hose_mat.albedo_color = Color(0.10, 0.10, 0.12)
	hose_mat.roughness = 0.8
	var sign_mat := StandardMaterial3D.new()
	sign_mat.albedo_color = Color(0.95, 0.85, 0.20)
	sign_mat.emission_enabled = true
	sign_mat.emission = Color(0.95, 0.85, 0.20)
	sign_mat.emission_energy_multiplier = 0.8

	# Pad
	var pad := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(Grid.TILE - 0.1, 0.05, Grid.TILE - 0.1)
	pad.mesh = pm
	pad.material_override = pad_mat
	pad.position = Vector3(0, 0.025, 0)
	add_child(pad)

	# Cylindrical tank
	var tank := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.height = 1.5
	tm.top_radius = 0.55
	tm.bottom_radius = 0.55
	tank.mesh = tm
	tank.material_override = tank_mat
	tank.position = Vector3(-0.25, 0.8, 0)
	add_child(tank)

	# Tank cap / dome
	var cap := MeshInstance3D.new()
	var cpm := SphereMesh.new()
	cpm.radius = 0.55
	cpm.height = 0.5
	cap.mesh = cpm
	cap.material_override = tank_mat
	cap.position = Vector3(-0.25, 1.55, 0)
	add_child(cap)

	# Tank ring bands
	for y in [0.45, 0.95]:
		var ring := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.height = 0.06
		rm.top_radius = 0.57
		rm.bottom_radius = 0.57
		ring.mesh = rm
		ring.material_override = trim
		ring.position = Vector3(-0.25, y, 0)
		add_child(ring)

	# Pump / control box on the side
	var pump := MeshInstance3D.new()
	var pum := BoxMesh.new()
	pum.size = Vector3(0.4, 0.7, 0.45)
	pump.mesh = pum
	pump.material_override = trim
	pump.position = Vector3(0.45, 0.4, 0)
	add_child(pump)

	# Hazard sign on top of pump
	var sign := MeshInstance3D.new()
	var sgm := BoxMesh.new()
	sgm.size = Vector3(0.45, 0.18, 0.06)
	sign.mesh = sgm
	sign.material_override = sign_mat
	sign.position = Vector3(0.45, 0.85, 0.22)
	add_child(sign)

	# Hose loop
	var hose := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.height = 0.5
	hm.top_radius = 0.04
	hm.bottom_radius = 0.04
	hose.mesh = hm
	hose.material_override = hose_mat
	hose.position = Vector3(0.45, 0.55, 0.28)
	hose.rotation_degrees = Vector3(45, 0, 0)
	add_child(hose)
