extends Building

func _ready() -> void:
	_build_mesh()

func _build_mesh() -> void:
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.135, 0.14, 0.155)
	asphalt.roughness = 0.85
	asphalt.metallic = 0.0
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.94, 0.94, 0.94)
	paint.roughness = 0.55
	var apron := StandardMaterial3D.new()
	apron.albedo_color = Color(0.36, 0.36, 0.38)
	apron.roughness = 0.92
	var light_mat := StandardMaterial3D.new()
	light_mat.albedo_color = Color(1.0, 0.92, 0.55)
	light_mat.emission_enabled = true
	light_mat.emission = Color(1.0, 0.85, 0.45)
	light_mat.emission_energy_multiplier = 1.6

	var w := footprint.x * Grid.TILE
	var d := footprint.y * Grid.TILE

	# Apron / shoulder around the runway
	var sh := MeshInstance3D.new()
	var shm := BoxMesh.new()
	shm.size = Vector3(w + 1.2, 0.04, d + 1.2)
	sh.mesh = shm
	sh.material_override = apron
	sh.position = Vector3(0, 0.02, 0)
	add_child(sh)

	# Asphalt deck
	var deck := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(w, 0.06, d)
	deck.mesh = dm
	deck.material_override = asphalt
	deck.position = Vector3(0, 0.05, 0)
	add_child(deck)

	# Center dashed line
	for i in range(footprint.x):
		var dash := MeshInstance3D.new()
		var dashm := BoxMesh.new()
		dashm.size = Vector3(1.2, 0.07, 0.22)
		dash.mesh = dashm
		dash.material_override = paint
		var x_off = -w * 0.5 + Grid.TILE * 0.5 + i * Grid.TILE
		dash.position = Vector3(x_off, 0.085, 0)
		add_child(dash)

	# Edge stripes (long, on each long side)
	for sign in [-1.0, 1.0]:
		var edge := MeshInstance3D.new()
		var em := BoxMesh.new()
		em.size = Vector3(w - 0.6, 0.07, 0.18)
		edge.mesh = em
		edge.material_override = paint
		edge.position = Vector3(0, 0.085, sign * (d * 0.5 - 0.4))
		add_child(edge)

	# Threshold chevrons at each end
	for sign in [-1.0, 1.0]:
		var bar := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 0.08, d - 0.8)
		bar.mesh = bm
		bar.material_override = paint
		bar.position = Vector3(sign * (w * 0.5 - 0.4), 0.09, 0)
		add_child(bar)

	# Edge runway lights
	for sign in [-1.0, 1.0]:
		for i in range(int(footprint.x) * 2):
			var lt := MeshInstance3D.new()
			var lm := SphereMesh.new()
			lm.radius = 0.07
			lm.height = 0.14
			lt.mesh = lm
			lt.material_override = light_mat
			var x_off = -w * 0.5 + 0.6 + i * (w - 1.2) / float(footprint.x * 2 - 1)
			lt.position = Vector3(x_off, 0.18, sign * (d * 0.5 + 0.35))
			add_child(lt)
