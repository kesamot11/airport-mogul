extends Building

func _ready() -> void:
	_build_mesh()

func _build_mesh() -> void:
	var pad_mat := StandardMaterial3D.new()
	pad_mat.albedo_color = Color(0.245, 0.245, 0.275)
	pad_mat.roughness = 0.90
	var apron_mat := StandardMaterial3D.new()
	apron_mat.albedo_color = Color(0.36, 0.36, 0.38)
	apron_mat.roughness = 0.92
	var marker_mat := StandardMaterial3D.new()
	marker_mat.albedo_color = Color(0.96, 0.84, 0.18)
	marker_mat.roughness = 0.55
	var bridge_mat := StandardMaterial3D.new()
	bridge_mat.albedo_color = Color(0.78, 0.80, 0.82)
	bridge_mat.metallic = 0.3
	bridge_mat.roughness = 0.45
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.32, 0.55, 0.75)
	glass_mat.metallic = 0.6
	glass_mat.roughness = 0.12
	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.18, 0.18, 0.22)
	dark_mat.roughness = 0.5

	var w := footprint.x * Grid.TILE
	var d := footprint.y * Grid.TILE

	# Apron underlay
	var ap := MeshInstance3D.new()
	var apm := BoxMesh.new()
	apm.size = Vector3(w + 1.0, 0.04, d + 1.0)
	ap.mesh = apm
	ap.material_override = apron_mat
	ap.position = Vector3(0, 0.02, 0)
	add_child(ap)

	# Tarmac pad
	var pad := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(w, 0.06, d)
	pad.mesh = pm
	pad.material_override = pad_mat
	pad.position = Vector3(0, 0.05, 0)
	add_child(pad)

	# Yellow marshalling line
	var line := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.18, 0.07, d - 0.3)
	line.mesh = lm
	line.material_override = marker_mat
	line.position = Vector3(0, 0.085, 0)
	add_child(line)

	# Stop bar (perpendicular yellow strip)
	var stop := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(w * 0.6, 0.07, 0.22)
	stop.mesh = sm
	stop.material_override = marker_mat
	stop.position = Vector3(0, 0.085, -d * 0.35)
	add_child(stop)

	# Jet bridge: leg, span, terminal box (north side)
	var leg := MeshInstance3D.new()
	var lgm := CylinderMesh.new()
	lgm.height = 1.5
	lgm.top_radius = 0.12
	lgm.bottom_radius = 0.18
	leg.mesh = lgm
	leg.material_override = bridge_mat
	leg.position = Vector3(-w * 0.35, 0.75, -d * 0.5 + 0.5)
	add_child(leg)

	var span := MeshInstance3D.new()
	var spm := BoxMesh.new()
	spm.size = Vector3(0.6, 0.6, 1.6)
	span.mesh = spm
	span.material_override = bridge_mat
	span.position = Vector3(-w * 0.35, 1.7, -d * 0.5 + 0.4)
	add_child(span)

	# Bridge windows
	for i in range(3):
		var win := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(0.05, 0.18, 0.32)
		win.mesh = wm
		win.material_override = glass_mat
		win.position = Vector3(-w * 0.35 + 0.32, 1.78, -d * 0.5 + 0.0 + i * 0.45)
		add_child(win)

	# Terminal connection box
	var term := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(1.6, 1.8, 0.7)
	term.mesh = tm
	term.material_override = bridge_mat
	term.position = Vector3(-w * 0.35, 1.4, -d * 0.5 - 0.4)
	add_child(term)

	# Service utility box on tarmac
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.5, 0.55, 0.4)
	box.mesh = bm
	box.material_override = dark_mat
	box.position = Vector3(w * 0.35, 0.34, d * 0.32)
	add_child(box)
