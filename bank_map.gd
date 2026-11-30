extends Node3D

# First playable blockout for the Heist Arena luxury bank.
# The existing Floor node in node_3d.tscn is intentionally preserved.

const FLOOR_TOP: float = 0.5

var mat_marble: StandardMaterial3D
var mat_wall: StandardMaterial3D
var mat_dark: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_glass: StandardMaterial3D
var mat_metal: StandardMaterial3D
var mat_light: StandardMaterial3D
var mat_screen: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_outer_shell()
	_build_lobby()
	_build_vault()
	_build_security_room()
	_build_lighting()

func _create_materials() -> void:
	mat_marble = _material(Color(0.66, 0.68, 0.72), 0.22, 0.12)
	mat_wall = _material(Color(0.78, 0.76, 0.70), 0.82)
	mat_dark = _material(Color(0.055, 0.07, 0.09), 0.42, 0.35)
	mat_gold = _material(Color(0.72, 0.48, 0.17), 0.28, 0.72)
	mat_glass = _material(Color(0.30, 0.66, 0.78, 0.22), 0.12, 0.2)
	mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_metal = _material(Color(0.28, 0.32, 0.37), 0.3, 0.82)
	mat_light = _material(Color(0.95, 0.84, 0.62), 0.25, 0.0)
	mat_light.emission_enabled = true
	mat_light.emission = Color(1.0, 0.78, 0.48)
	mat_light.emission_energy_multiplier = 1.4
	mat_screen = _material(Color(0.04, 0.34, 0.42), 0.25, 0.25)
	mat_screen.emission_enabled = true
	mat_screen.emission = Color(0.02, 0.5, 0.7)
	mat_screen.emission_energy_multiplier = 1.8

func _material(color: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = rough
	result.metallic = metal
	return result

func _add_box(box_name: String, at: Vector3, dimensions: Vector3, material: Material, with_collision: bool = true) -> void:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = at
	add_child(body)

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	var box_mesh := BoxMesh.new()
	box_mesh.size = dimensions
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	if with_collision:
		var collision := CollisionShape3D.new()
		collision.name = "Collision"
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)

func _build_outer_shell() -> void:
	# Perimeter walls leave the front entrance open for the first playable pass.
	_add_box("Left exterior wall", Vector3(-14.35, 4.0, 0.0), Vector3(0.7, 7.0, 28.7), mat_wall)
	_add_box("Right exterior wall", Vector3(14.35, 4.0, 0.0), Vector3(0.7, 7.0, 28.7), mat_wall)
	_add_box("Rear exterior wall", Vector3(0.0, 4.0, -14.35), Vector3(28.7, 7.0, 0.7), mat_wall)
	_add_box("Front left wall", Vector3(-11.0, 4.0, 14.35), Vector3(6.7, 7.0, 0.7), mat_wall)
	_add_box("Front right wall", Vector3(11.0, 4.0, 14.35), Vector3(6.7, 7.0, 0.7), mat_wall)

	# High glass facade panels and metallic frames.
	_add_box("Front glass left", Vector3(-5.0, 3.8, 14.28), Vector3(5.0, 5.6, 0.12), mat_glass, false)
	_add_box("Front glass right", Vector3(5.0, 3.8, 14.28), Vector3(5.0, 5.6, 0.12), mat_glass, false)
	_add_box("Entrance top frame", Vector3(0.0, 6.7, 14.25), Vector3(4.8, 0.25, 0.35), mat_metal)
	_add_box("Entrance left frame", Vector3(-2.35, 3.7, 14.25), Vector3(0.16, 5.8, 0.35), mat_gold)
	_add_box("Entrance right frame", Vector3(2.35, 3.7, 14.25), Vector3(0.16, 5.8, 0.35), mat_gold)

	_add_box("Main ceiling", Vector3(0.0, 7.65, 0.0), Vector3(28.0, 0.35, 28.0), mat_dark)
	_add_box("Left gold wall trim", Vector3(-13.96, 0.85, 0.0), Vector3(0.08, 0.16, 27.8), mat_gold, false)
	_add_box("Right gold wall trim", Vector3(13.96, 0.85, 0.0), Vector3(0.08, 0.16, 27.8), mat_gold, false)

func _build_lobby() -> void:
	# Four architectural columns around the central lobby.
	for x in [-10.0, 10.0]:
		for z in [-5.0, 7.0]:
			_add_box("Marble lobby column", Vector3(x, 3.9, z), Vector3(1.15, 6.8, 1.15), mat_marble)
			_add_box("Column gold capital", Vector3(x, 7.0, z), Vector3(1.35, 0.22, 1.35), mat_gold, false)
			_add_box("Column base", Vector3(x, 0.75, z), Vector3(1.35, 0.28, 1.35), mat_gold, false)

	# Reception island and its illuminated front panel.
	_add_box("Reception counter base", Vector3(0.0, 1.15, 6.2), Vector3(8.0, 1.25, 1.45), mat_dark)
	_add_box("Reception counter top", Vector3(0.0, 1.85, 6.2), Vector3(8.35, 0.18, 1.65), mat_marble)
	_add_box("Reception gold front strip", Vector3(0.0, 1.2, 5.45), Vector3(7.7, 0.12, 0.08), mat_gold, false)
	_add_box("Reception back wall", Vector3(0.0, 3.0, 8.6), Vector3(10.0, 4.8, 0.35), mat_wall)
	_add_box("Reception brand panel", Vector3(0.0, 3.8, 8.38), Vector3(4.2, 1.3, 0.12), mat_dark, false)
	_add_box("Reception illuminated logo panel", Vector3(0.0, 3.8, 8.29), Vector3(2.8, 0.12, 0.04), mat_gold, false)

	# Seating and side service desks.
	for x in [-7.0, 7.0]:
		_add_box("Lobby service desk", Vector3(x, 1.0, 1.5), Vector3(3.2, 1.0, 1.2), mat_dark)
		_add_box("Service desk top", Vector3(x, 1.55, 1.5), Vector3(3.35, 0.14, 1.3), mat_marble)
		_add_box("Lobby bench seat", Vector3(x, 0.9, -2.0), Vector3(3.0, 0.35, 0.8), mat_dark)
		_add_box("Lobby bench back", Vector3(x, 1.45, -2.35), Vector3(3.0, 0.9, 0.22), mat_dark)

	# Decorative ceiling light panels.
	for x in [-7.0, 0.0, 7.0]:
		for z in [-5.0, 2.0, 9.0]:
			_add_box("Ceiling light panel", Vector3(x, 7.43, z), Vector3(3.0, 0.08, 1.15), mat_light, false)

func _build_vault() -> void:
	# A restricted rear wing with a broad central vault entrance.
	_add_box("Vault partition left", Vector3(-8.5, 4.0, -7.5), Vector3(11.0, 7.0, 0.65), mat_dark)
	_add_box("Vault partition right", Vector3(8.5, 4.0, -7.5), Vector3(11.0, 7.0, 0.65), mat_dark)
	_add_box("Vault partition top", Vector3(0.0, 6.7, -7.5), Vector3(6.3, 1.0, 0.65), mat_dark)
	_add_box("Vault left side wall", Vector3(-5.2, 4.0, -10.8), Vector3(0.65, 7.0, 6.0), mat_dark)
	_add_box("Vault right side wall", Vector3(5.2, 4.0, -10.8), Vector3(0.65, 7.0, 6.0), mat_dark)
	_add_box("Vault rear wall", Vector3(0.0, 4.0, -13.7), Vector3(10.0, 7.0, 0.55), mat_dark)

	# Heavy steel vault door and circular locking wheel.
	_add_box("Vault door", Vector3(0.0, 3.1, -7.9), Vector3(5.5, 5.2, 0.48), mat_metal)
	_add_box("Vault door inner plate", Vector3(0.0, 3.1, -8.18), Vector3(4.7, 4.4, 0.08), mat_dark, false)
	var wheel := MeshInstance3D.new()
	wheel.name = "Vault locking wheel"
	var wheel_mesh := CylinderMesh.new()
	wheel_mesh.top_radius = 0.72
	wheel_mesh.bottom_radius = 0.72
	wheel_mesh.height = 0.18
	wheel.mesh = wheel_mesh
	wheel.material_override = mat_gold
	wheel.position = Vector3(0.0, 3.1, -8.32)
	wheel.rotation.x = PI * 0.5
	add_child(wheel)

	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var handle := MeshInstance3D.new()
		handle.name = "Vault wheel handle"
		var handle_mesh := BoxMesh.new()
		handle_mesh.size = Vector3(0.12, 0.12, 0.9)
		handle.mesh = handle_mesh
		handle.material_override = mat_gold
		handle.position = Vector3(sin(angle) * 0.78, 3.1 + cos(angle) * 0.78, -8.43)
		handle.rotation.z = -angle
		add_child(handle)

func _build_security_room() -> void:
	# Security office in the rear-right side of the lobby.
	_add_box("Security room left wall", Vector3(7.0, 3.0, -3.0), Vector3(0.25, 5.0, 7.0), mat_dark)
	_add_box("Security room rear wall", Vector3(10.0, 3.0, -6.4), Vector3(6.0, 5.0, 0.25), mat_dark)
	_add_box("Security room glass", Vector3(10.0, 3.0, -2.9), Vector3(5.8, 4.5, 0.12), mat_glass, false)
	_add_box("Security console", Vector3(10.0, 1.25, -4.7), Vector3(4.2, 0.65, 1.0), mat_dark)
	for i in range(3):
		_add_box("Security monitor", Vector3(8.7 + float(i) * 1.3, 2.55, -4.95), Vector3(1.05, 0.8, 0.12), mat_screen, false)

	# A visible ATM alcove on the left side.
	_add_box("ATM body", Vector3(-12.7, 1.5, 3.0), Vector3(1.0, 2.0, 0.65), mat_metal)
	_add_box("ATM screen", Vector3(-12.7, 2.0, 2.64), Vector3(0.65, 0.42, 0.06), mat_screen, false)
	_add_box("ATM keypad", Vector3(-12.7, 1.55, 2.62), Vector3(0.4, 0.12, 0.05), mat_gold, false)

func _build_lighting() -> void:
	for x in [-8.0, 0.0, 8.0]:
		for z in [-8.0, 0.0, 8.0]:
			var lamp := OmniLight3D.new()
			lamp.name = "Warm bank ceiling light"
			lamp.position = Vector3(x, 6.9, z)
			lamp.light_color = Color(1.0, 0.82, 0.62)
			lamp.light_energy = 1.1
			lamp.omni_range = 9.0
			lamp.shadow_enabled = false
			add_child(lamp)
