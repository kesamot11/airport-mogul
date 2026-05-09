extends Building

func _ready() -> void:
	_build_mesh()

func _build_mesh() -> void:
	var concrete := StandardMaterial3D.new()
	concrete.albedo_color = Color(0.86, 0.87, 0.89)
	concrete.roughness = 0.78
	var dark_concrete := StandardMaterial3D.new()
	dark_concrete.albedo_color = Color(0.55, 0.56, 0.59)
	dark_concrete.roughness = 0.85
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.28, 0.50, 0.74)
	glass.metallic = 0.55
	glass.roughness = 0.10
	glass.metallic_specular = 0.85
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.32, 0.34, 0.38)
	metal.metallic = 0.5
	metal.roughness = 0.4
	var beacon := StandardMaterial3D.new()
	beacon.albedo_color = Color(1.0, 0.25, 0.18)
	beacon.emission_enabled = true
	beacon.emission = Color(1.0, 0.2, 0.15)
	beacon.emission_energy_multiplier = 2.5

	# Square base plinth
	var base := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.4, 0.4, 2.4)
	base.mesh = bm
	base.material_override = dark_concrete
	base.position = Vector3(0, 0.2, 0)
	add_child(base)

	# Pole / shaft
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.height = 5.4
	pm.top_radius = 0.5
	pm.bottom_radius = 0.7
	pole.mesh = pm
	pole.material_override = concrete
	pole.position = Vector3(0, 3.1, 0)
	add_child(pole)

	# Pole stripes (horizontal bands)
	for y in [1.0, 2.5, 4.0, 5.4]:
		var band := MeshInstance3D.new()
		var bm2 := CylinderMesh.new()
		bm2.height = 0.14
		bm2.top_radius = 0.55
		bm2.bottom_radius = 0.62
		band.mesh = bm2
		band.material_override = dark_concrete
		band.position = Vector3(0, y, 0)
		add_child(band)

	# Cabin floor slab
	var slab := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(2.6, 0.15, 2.6)
	slab.mesh = sm
	slab.material_override = dark_concrete
	slab.position = Vector3(0, 5.85, 0)
	add_child(slab)

	# Cabin walls (4 glass panes + 4 corner posts)
	var cabin := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(2.3, 1.1, 2.3)
	cabin.mesh = cm
	cabin.material_override = glass
	cabin.position = Vector3(0, 6.5, 0)
	add_child(cabin)

	# Cabin frame (vertical posts at corners)
	for x in [-1.15, 1.15]:
		for z in [-1.15, 1.15]:
			var post := MeshInstance3D.new()
			var pm2 := BoxMesh.new()
			pm2.size = Vector3(0.12, 1.1, 0.12)
			post.mesh = pm2
			post.material_override = metal
			post.position = Vector3(x, 6.5, z)
			add_child(post)

	# Roof slab
	var roof := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(2.7, 0.18, 2.7)
	roof.mesh = rm
	roof.material_override = dark_concrete
	roof.position = Vector3(0, 7.15, 0)
	add_child(roof)

	# Antenna mast
	var ant := MeshInstance3D.new()
	var am := CylinderMesh.new()
	am.height = 1.6
	am.top_radius = 0.04
	am.bottom_radius = 0.06
	ant.mesh = am
	ant.material_override = metal
	ant.position = Vector3(0, 8.04, 0)
	add_child(ant)

	# Red beacon at antenna base
	var bc := MeshInstance3D.new()
	var bcm := SphereMesh.new()
	bcm.radius = 0.10
	bcm.height = 0.20
	bc.mesh = bcm
	bc.material_override = beacon
	bc.position = Vector3(0, 7.32, 0)
	add_child(bc)
