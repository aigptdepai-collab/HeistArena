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
var mat_wall_marble: StandardMaterial3D
var mat_concrete: ShaderMaterial
var mat_security: ShaderMaterial
var lobby_sofa_scene: PackedScene

func _ready() -> void:
	_create_materials()
	_build_outer_shell()
	_build_imported_entrance_models()
	_build_wall_finishes()
	_build_ground_safety_bounds()
	_build_lobby()
	_build_vault()
	_build_security_room()
	_build_side_rooms()
	_build_central_floor_design()
	_build_bank_details()
	_build_premium_architecture()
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
	mat_light.emission_energy_multiplier = 2.0
	mat_screen = _material(Color(0.04, 0.34, 0.42), 0.25, 0.25)
	mat_screen.emission_enabled = true
	mat_screen.emission = Color(0.02, 0.5, 0.7)
	mat_screen.emission_energy_multiplier = 1.8
	# Real 1K PBR marble textures downloaded from ambientCG (CC0).
	mat_wall_marble = StandardMaterial3D.new()
	mat_wall_marble.albedo_texture = load("res://assets/materials/wall_marble/Marble012_1K-JPG_Color.jpg") as Texture2D
	mat_wall_marble.normal_enabled = true
	mat_wall_marble.normal_texture = load("res://assets/materials/wall_marble/Marble012_1K-JPG_NormalGL.jpg") as Texture2D
	mat_wall_marble.roughness = 0.28
	mat_wall_marble.roughness_texture = load("res://assets/materials/wall_marble/Marble012_1K-JPG_Roughness.jpg") as Texture2D
	mat_wall_marble.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	mat_wall_marble.metallic = 0.0
	mat_wall_marble.uv1_triplanar = true
	mat_wall_marble.uv1_scale = Vector3(1.4, 1.4, 1.4)
	mat_concrete = _surface_shader("""
shader_type spatial;
void fragment() {
	float grain = fract(sin(dot(floor(UV * 180.0), vec2(12.9898,78.233))) * 43758.5453);
	float stains = sin(UV.x * 34.0 + sin(UV.y * 17.0) * 2.0) * 0.035;
	ALBEDO = vec3(0.34, 0.36, 0.38) + vec3((grain - 0.5) * 0.10 + stains);
	ROUGHNESS = 0.88;
}
""")
	mat_security = _surface_shader("""
shader_type spatial;
void fragment() {
	float brushed = sin(UV.y * 420.0) * 0.025;
	float panel = 0.035 + brushed;
	ALBEDO = vec3(panel, panel * 1.15, panel * 1.35);
	METALLIC = 0.62;
	ROUGHNESS = 0.31;
}
""")

func _surface_shader(source: String) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = source
	var result := ShaderMaterial.new()
	result.shader = shader
	return result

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
	_add_box("Front left wall", Vector3(-11.0, 4.0, 14.35), Vector3(6.7, 7.0, 0.7), mat_wall_marble)
	_add_box("Front right wall", Vector3(11.0, 4.0, 14.35), Vector3(6.7, 7.0, 0.7), mat_wall_marble)

	# High glass facade panels and metallic frames.
	# Solid marble facade panels replace the oversized glazed double-door area.
	_add_box("Front marble cladding left of revolving entrance", Vector3(-5.0, 3.8, 14.28), Vector3(5.0, 5.6, 0.12), mat_wall_marble, false)
	_add_box("Front marble cladding right of revolving entrance", Vector3(5.0, 3.8, 14.28), Vector3(5.0, 5.6, 0.12), mat_wall_marble, false)
	_add_box("Revolving entrance gold header", Vector3(0.0, 6.7, 14.25), Vector3(4.8, 0.25, 0.35), mat_gold, false)
	_add_box("Revolving entrance left gold reveal", Vector3(-2.35, 3.7, 14.25), Vector3(0.16, 5.8, 0.35), mat_gold, false)
	_add_box("Revolving entrance right gold reveal", Vector3(2.35, 3.7, 14.25), Vector3(0.16, 5.8, 0.35), mat_gold, false)

	# Flat roof perimeter leaves a large central opening for the glass dome.
	_add_box("North roof perimeter", Vector3(0.0, 7.48, -12.85), Vector3(28.0, 0.35, 2.3), mat_dark)
	_add_box("South roof perimeter", Vector3(0.0, 7.48, 12.85), Vector3(28.0, 0.35, 2.3), mat_dark)
	_add_box("West roof perimeter", Vector3(-12.85, 7.48, 0.0), Vector3(2.3, 0.35, 23.4), mat_dark)
	_add_box("East roof perimeter", Vector3(12.85, 7.48, 0.0), Vector3(2.3, 0.35, 23.4), mat_dark)
	_add_box("Left gold wall trim", Vector3(-13.96, 0.85, 0.0), Vector3(0.08, 0.16, 27.8), mat_gold, false)
	_add_box("Right gold wall trim", Vector3(13.96, 0.85, 0.0), Vector3(0.08, 0.16, 27.8), mat_gold, false)


func _build_entrance_door() -> void:
	# Two full-height glass leaves in the existing central entrance opening.
	# Each leaf is grouped under a hinge pivot so it can be animated later.
	var leaf_width := 2.22
	var leaf_height := 5.25
	var leaf_center_y := 3.55
	var door_z := 14.08

	for side in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.name = "Entrance left door hinge" if side < 0.0 else "Entrance right door hinge"
		hinge.position = Vector3(side * 2.22, 0.0, door_z)
		add_child(hinge)

		var door_body := StaticBody3D.new()
		door_body.name = "Glass entrance door leaf"
		hinge.add_child(door_body)

		var glass := MeshInstance3D.new()
		glass.name = "Thick clear entrance glass"
		var glass_mesh := BoxMesh.new()
		glass_mesh.size = Vector3(leaf_width - 0.08, leaf_height - 0.12, 0.13)
		glass.mesh = glass_mesh
		glass.material_override = mat_glass
		glass.position = Vector3(-side * leaf_width * 0.5, leaf_center_y, 0.0)
		door_body.add_child(glass)

		var collision := CollisionShape3D.new()
		collision.name = "Door leaf collision"
		var collision_box := BoxShape3D.new()
		collision_box.size = Vector3(leaf_width - 0.08, leaf_height - 0.12, 0.16)
		collision.shape = collision_box
		collision.position = glass.position
		door_body.add_child(collision)

		# Slim brass perimeter rails give the glass a premium framed finish.
		var frame_x := -side * leaf_width * 0.5
		for edge_x in [-1.0, 1.0]:
			var upright := MeshInstance3D.new()
			upright.name = "Brass vertical door stile"
			var upright_mesh := BoxMesh.new()
			upright_mesh.size = Vector3(0.075, leaf_height, 0.10)
			upright.mesh = upright_mesh
			upright.material_override = mat_gold
			upright.position = Vector3(frame_x + edge_x * (leaf_width * 0.5 - 0.04), leaf_center_y, 0.0)
			hinge.add_child(upright)

		for edge_y in [-1.0, 1.0]:
			var rail := MeshInstance3D.new()
			rail.name = "Brass horizontal door rail"
			var rail_mesh := BoxMesh.new()
			rail_mesh.size = Vector3(leaf_width, 0.075, 0.10)
			rail.mesh = rail_mesh
			rail.material_override = mat_gold
			rail.position = Vector3(frame_x, leaf_center_y + edge_y * (leaf_height * 0.5), 0.0)
			hinge.add_child(rail)

		# Tall paired pull handles sit close to the meeting edges.
		var handle := MeshInstance3D.new()
		handle.name = "Polished brass vertical pull handle"
		var handle_mesh := CylinderMesh.new()
		handle_mesh.top_radius = 0.045
		handle_mesh.bottom_radius = 0.045
		handle_mesh.height = 1.35
		handle_mesh.radial_segments = 20
		handle.mesh = handle_mesh
		handle.material_override = mat_gold
		handle.position = Vector3(frame_x - side * (leaf_width * 0.5 - 0.22), leaf_center_y, -0.13)
		handle.rotation.z = 0.0
		hinge.add_child(handle)

		for mount_y in [leaf_center_y - 0.52, leaf_center_y + 0.52]:
			var mount := MeshInstance3D.new()
			mount.name = "Door handle brass mount"
			var mount_mesh := SphereMesh.new()
			mount_mesh.radius = 0.085
			mount.mesh = mount_mesh
			mount.material_override = mat_gold
			mount.position = Vector3(handle.position.x, mount_y, -0.13)
			hinge.add_child(mount)

	# A dark stone threshold and fine brass floor strip finish the doorway.
	_add_box("Entrance polished stone threshold", Vector3(0.0, 0.57, 14.12), Vector3(4.55, 0.12, 0.48), mat_marble, false)
	_add_box("Entrance brass threshold inlay", Vector3(0.0, 0.64, 13.91), Vector3(4.45, 0.025, 0.045), mat_gold, false)


func _build_imported_entrance_models() -> void:
	# Use only the revolving glass door, centered in the entrance.
	# The oversized French double-door model is intentionally removed.
	var revolving_scene := load("res://assets/models/doors/revolving-door.glb") as PackedScene
	if revolving_scene == null:
		push_warning("Revolving door asset failed to load: assets/models/doors/revolving-door.glb")
		return

	var revolving := revolving_scene.instantiate() as Node3D
	if revolving == null:
		push_warning("Revolving door root is not a Node3D.")
		return

	revolving.name = "Single centered luxury revolving glass entrance"
	revolving.position = Vector3(0.0, 0.62, 14.02)
	revolving.scale = Vector3(1.35, 1.35, 1.35)
	revolving.rotation.y = PI
	add_child(revolving)

	# Marble facade panels and gold reveals frame the single compact entrance.
	_add_box("Revolving entrance marble side return left", Vector3(-2.62, 3.8, 14.16), Vector3(0.22, 5.6, 0.42), mat_wall_marble, false)
	_add_box("Revolving entrance marble side return right", Vector3(2.62, 3.8, 14.16), Vector3(0.22, 5.6, 0.42), mat_wall_marble, false)
	_add_box("Revolving entrance gold floor sill", Vector3(0.0, 0.59, 14.02), Vector3(4.7, 0.12, 0.55), mat_gold, false)

func _build_lobby() -> void:
	# Four classical marble columns: round shafts, layered plinths, fluted details and capitals.
	for x in [-10.0, 10.0]:
		for z in [-5.0, 7.0]:
			_build_classical_column(Vector3(x, 0.0, z))

	# Reception island and its illuminated front panel.
	_add_box("Reception counter base", Vector3(0.0, 1.15, 6.2), Vector3(8.0, 1.25, 1.45), mat_dark)
	_add_box("Reception counter top", Vector3(0.0, 1.85, 6.2), Vector3(8.35, 0.18, 1.65), mat_marble)
	_add_box("Reception gold front strip", Vector3(0.0, 1.2, 5.45), Vector3(7.7, 0.12, 0.08), mat_gold, false)
	_add_box("Reception back wall", Vector3(0.0, 3.0, 8.6), Vector3(10.0, 4.8, 0.35), mat_wall)
	_add_box("Reception brand panel", Vector3(0.0, 3.8, 8.38), Vector3(4.2, 1.3, 0.12), mat_dark, false)
	_add_box("Reception illuminated logo panel", Vector3(0.0, 3.8, 8.29), Vector3(2.8, 0.12, 0.04), mat_gold, false)

	# Six imported leather sofas arranged in two balanced seating rows.
	# Their long axis runs along Z, leaving the central marble medallion and walkways clear.
	for z in [-3.4, 0.0, 3.4]:
		_add_lobby_sofa(Vector3(-5.2, FLOOR_TOP, z), PI * 0.5)
		_add_lobby_sofa(Vector3(5.2, FLOOR_TOP, z), -PI * 0.5)

	# The central ceiling is now a glass-and-brass architectural dome.
	# Its integrated lighting is added in _build_lighting().


func _add_lobby_sofa(at: Vector3, facing_y: float) -> void:
	if lobby_sofa_scene == null:
		lobby_sofa_scene = load("res://assets/models/furniture/sofa_03_4k.gltf") as PackedScene
	if lobby_sofa_scene == null:
		push_warning("Lobby sofa GLTF failed to load. Check sofa_03_4k.gltf and its texture files.")
		return

	var sofa := lobby_sofa_scene.instantiate() as Node3D
	if sofa == null:
		push_warning("Lobby sofa root is not a Node3D.")
		return
	sofa.name = "Imported Victorian leather lobby sofa"
	sofa.position = at
	sofa.rotation.y = facing_y
	add_child(sofa)

	# A simple hidden collider follows the real sofa footprint for player blocking.
	var body := StaticBody3D.new()
	body.name = "Lobby sofa collision"
	body.position = at
	body.rotation.y = facing_y
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.72, 1.12, 0.94)
	collision.shape = shape
	collision.position.y = 0.56
	body.add_child(collision)
	add_child(body)


func _add_column_cylinder(node_name: String, at: Vector3, radius: float, height: float, material: Material, sides: int = 32) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = sides
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = material
	mesh_instance.position = at
	add_child(mesh_instance)


func _build_classical_column(center: Vector3) -> void:
	# The shaft carries the only collision shape; decorative layers stay non-physical.
	var shaft_body := StaticBody3D.new()
	shaft_body.name = "Round marble column shaft"
	shaft_body.position = center + Vector3(0.0, 3.95, 0.0)
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.49
	shaft_mesh.bottom_radius = 0.54
	shaft_mesh.height = 5.35
	shaft_mesh.radial_segments = 48
	var shaft_instance := MeshInstance3D.new()
	shaft_instance.mesh = shaft_mesh
	shaft_instance.material_override = mat_marble
	shaft_body.add_child(shaft_instance)
	var shaft_collision := CollisionShape3D.new()
	var shaft_shape := CylinderShape3D.new()
	shaft_shape.radius = 0.54
	shaft_shape.height = 5.35
	shaft_collision.shape = shaft_shape
	shaft_body.add_child(shaft_collision)
	add_child(shaft_body)

	# Broad stepped base and a matching classical capital.
	_add_column_cylinder("Column lower square-like round plinth", center + Vector3(0.0, 0.70, 0.0), 0.88, 0.24, mat_marble)
	_add_column_cylinder("Column gold base reveal", center + Vector3(0.0, 0.84, 0.0), 0.82, 0.07, mat_gold)
	_add_column_cylinder("Column upper base moulding", center + Vector3(0.0, 1.00, 0.0), 0.70, 0.24, mat_marble)
	_add_column_cylinder("Column neck moulding", center + Vector3(0.0, 6.68, 0.0), 0.66, 0.20, mat_gold)
	_add_column_cylinder("Column capital lower step", center + Vector3(0.0, 6.84, 0.0), 0.76, 0.18, mat_marble)
	_add_column_cylinder("Column capital crown", center + Vector3(0.0, 7.02, 0.0), 0.86, 0.22, mat_marble)
	_add_column_cylinder("Column capital gold fillet", center + Vector3(0.0, 7.15, 0.0), 0.80, 0.055, mat_gold)

	# Fine vertical ribs catch the warm light and make the shaft read as carved stone.
	for rib_index in range(16):
		var angle := TAU * float(rib_index) / 16.0
		var rib := MeshInstance3D.new()
		rib.name = "Marble column fluting"
		var rib_mesh := CylinderMesh.new()
		rib_mesh.top_radius = 0.026
		rib_mesh.bottom_radius = 0.026
		rib_mesh.height = 5.05
		rib_mesh.radial_segments = 8
		rib.mesh = rib_mesh
		rib.material_override = mat_wall
		rib.position = center + Vector3(cos(angle) * 0.505, 3.95, sin(angle) * 0.505)
		add_child(rib)

	# Two fine brass collars finish the transition into the base and capital.
	for ring_y in [1.18, 6.55]:
		var ring := MeshInstance3D.new()
		ring.name = "Column brass collar"
		var torus := TorusMesh.new()
		torus.inner_radius = 0.51
		torus.outer_radius = 0.56
		torus.rings = 32
		torus.ring_segments = 8
		ring.mesh = torus
		ring.material_override = mat_gold
		ring.position = center + Vector3(0.0, ring_y, 0.0)
		add_child(ring)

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


# Large central architectural dome: 24 brass ribs, 7 concentric bands and glazed panels.
# Dimensions are deliberately fitted to the existing 28m lobby footprint.
const DOME_RADIUS: float = 12.2
const DOME_BASE_Y: float = 7.30
const DOME_RISE: float = 5.0
const DOME_OCULUS_RADIUS: float = 2.3
const DOME_RIBS: int = 24
const DOME_RINGS: int = 7

func _dome_point(rib_index: int, ring_t: float) -> Vector3:
	var angle := TAU * float(rib_index) / float(DOME_RIBS)
	var phi := ring_t * PI * 0.5
	var radius := DOME_OCULUS_RADIUS + (DOME_RADIUS - DOME_OCULUS_RADIUS) * cos(phi)
	var height := DOME_BASE_Y + DOME_RISE * sin(phi)
	return Vector3(radius * cos(angle), height, radius * sin(angle))

func _append_dome_strut(st: SurfaceTool, p0: Vector3, p1: Vector3, radius: float, sides: int = 8) -> void:
	var direction := p1 - p0
	var length := direction.length()
	if length < 0.001:
		return
	var axis := direction / length
	var reference := Vector3.UP if abs(axis.y) < 0.95 else Vector3.RIGHT
	var tangent := axis.cross(reference).normalized()
	var bitangent := axis.cross(tangent).normalized()
	for side in range(sides):
		var a0 := TAU * float(side) / float(sides)
		var a1 := TAU * float(side + 1) / float(sides)
		var n0 := (tangent * cos(a0) + bitangent * sin(a0)).normalized()
		var n1 := (tangent * cos(a1) + bitangent * sin(a1)).normalized()
		var v00 := p0 + n0 * radius
		var v10 := p0 + n1 * radius
		var v11 := p1 + n1 * radius
		var v01 := p1 + n0 * radius
		st.set_normal(n0); st.set_uv(Vector2(float(side) / sides, 0.0)); st.add_vertex(v00)
		st.set_normal(n1); st.set_uv(Vector2(float(side + 1) / sides, 0.0)); st.add_vertex(v10)
		st.set_normal(n1); st.set_uv(Vector2(float(side + 1) / sides, 1.0)); st.add_vertex(v11)
		st.set_normal(n0); st.set_uv(Vector2(float(side) / sides, 0.0)); st.add_vertex(v00)
		st.set_normal(n1); st.set_uv(Vector2(float(side + 1) / sides, 1.0)); st.add_vertex(v11)
		st.set_normal(n0); st.set_uv(Vector2(float(side) / sides, 1.0)); st.add_vertex(v01)

func _build_glass_dome() -> void:
	# Polished brass: restrained gold with a physically plausible metal response.
	var brass := StandardMaterial3D.new()
	brass.resource_name = "Dome polished architectural brass"
	brass.albedo_color = Color(0.78, 0.53, 0.20, 1.0)
	brass.metallic = 0.94
	brass.roughness = 0.19
	brass.cull_mode = BaseMaterial3D.CULL_DISABLED

	var brass_shadow := StandardMaterial3D.new()
	brass_shadow.resource_name = "Dome antique brass shadow trim"
	brass_shadow.albedo_color = Color(0.34, 0.20, 0.075, 1.0)
	brass_shadow.metallic = 0.88
	brass_shadow.roughness = 0.29
	brass_shadow.cull_mode = BaseMaterial3D.CULL_DISABLED

	# Use the project's existing PBR stone maps for the pale architectural cornice.
	var stone := StandardMaterial3D.new()
	stone.resource_name = "Dome ivory marble cornice PBR"
	stone.albedo_color = Color(0.92, 0.88, 0.78, 1.0)
	stone.roughness = 0.31
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	var stone_albedo := load("res://assets/materials/wall_marble/Marble012_1K-JPG_Color.jpg") as Texture2D
	var stone_normal := load("res://assets/materials/wall_marble/Marble012_1K-JPG_NormalGL.jpg") as Texture2D
	var stone_roughness := load("res://assets/materials/wall_marble/Marble012_1K-JPG_Roughness.jpg") as Texture2D
	if stone_albedo:
		stone.albedo_texture = stone_albedo
	if stone_normal:
		stone.normal_enabled = true
		stone.normal_texture = stone_normal
	if stone_roughness:
		stone.roughness_texture = stone_roughness
	stone.uv1_scale = Vector3(3.0, 3.0, 3.0)

	# Slightly tinted architectural glass. Alpha is kept moderate for mobile readability.
	var glass := StandardMaterial3D.new()
	glass.resource_name = "Dome architectural low iron glazing"
	glass.albedo_color = Color(0.77, 0.88, 0.93, 0.24)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.12
	glass.roughness = 0.055
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	glass.rim_enabled = true
	glass.rim = 0.42
	glass.rim_tint = 0.72

	var brass_tool := SurfaceTool.new()
	brass_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for rib in range(DOME_RIBS):
		for band in range(DOME_RINGS):
			var t0 := float(band) / float(DOME_RINGS)
			var t1 := float(band + 1) / float(DOME_RINGS)
			_append_dome_strut(brass_tool, _dome_point(rib, t0), _dome_point(rib, t1), 0.13, 10)
	# Primary circumferential bands and finer parallel pinstripes.
	for band in range(1, DOME_RINGS + 1):
		var t := float(band) / float(DOME_RINGS)
		var radius := 0.19 if band == DOME_RINGS else 0.115
		for rib in range(DOME_RIBS):
			_append_dome_strut(brass_tool, _dome_point(rib, t), _dome_point((rib + 1) % DOME_RIBS, t), radius, 10)
		for offset in [-0.018, 0.018]:
			var trim_t := clampf(t + offset, 0.02, 0.99)
			for rib in range(DOME_RIBS):
				_append_dome_strut(brass_tool, _dome_point(rib, trim_t), _dome_point((rib + 1) % DOME_RIBS, trim_t), 0.026, 6)
	brass_tool.set_material(brass)
	var brass_mesh := MeshInstance3D.new()
	brass_mesh.name = "Grand dome primary golden ribs and bands"
	brass_mesh.mesh = brass_tool.commit()
	add_child(brass_mesh)

	# Narrow antique-brass glazing bars add a second level of architectural detail.
	var trim_tool := SurfaceTool.new()
	trim_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for rib in range(DOME_RIBS):
		for band in range(DOME_RINGS):
			var t0 := float(band) / float(DOME_RINGS)
			var t1 := float(band + 1) / float(DOME_RINGS)
			_append_dome_strut(trim_tool, _dome_point(rib, t0), _dome_point(rib, t1), 0.035, 6)
	trim_tool.set_material(brass_shadow)
	var trim_mesh := MeshInstance3D.new()
	trim_mesh.name = "Dome fine antique brass glazing bars"
	trim_mesh.mesh = trim_tool.commit()
	add_child(trim_mesh)

	var glass_tool := SurfaceTool.new()
	glass_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for rib in range(DOME_RIBS):
		var next_rib := (rib + 1) % DOME_RIBS
		for band in range(DOME_RINGS):
			var t0 := float(band) / float(DOME_RINGS)
			var t1 := float(band + 1) / float(DOME_RINGS)
			var p00 := _dome_point(rib, t0)
			var p10 := _dome_point(next_rib, t0)
			var p11 := _dome_point(next_rib, t1)
			var p01 := _dome_point(rib, t1)
			var normal := ((p00 + p10 + p11 + p01) * 0.25 - Vector3(0.0, DOME_BASE_Y - 2.0, 0.0)).normalized()
			glass_tool.set_normal(normal); glass_tool.set_uv(Vector2(float(rib) / DOME_RIBS, t0)); glass_tool.add_vertex(p00)
			glass_tool.set_normal(normal); glass_tool.set_uv(Vector2(float(rib + 1) / DOME_RIBS, t1)); glass_tool.add_vertex(p11)
			glass_tool.set_normal(normal); glass_tool.set_uv(Vector2(float(rib + 1) / DOME_RIBS, t0)); glass_tool.add_vertex(p10)
			glass_tool.set_normal(normal); glass_tool.set_uv(Vector2(float(rib) / DOME_RIBS, t0)); glass_tool.add_vertex(p00)
			glass_tool.set_normal(normal); glass_tool.set_uv(Vector2(float(rib) / DOME_RIBS, t1)); glass_tool.add_vertex(p01)
			glass_tool.set_normal(normal); glass_tool.set_uv(Vector2(float(rib + 1) / DOME_RIBS, t1)); glass_tool.add_vertex(p11)
	glass_tool.set_material(glass)
	var glass_mesh := MeshInstance3D.new()
	glass_mesh.name = "Grand dome segmented low iron glass panels"
	glass_mesh.mesh = glass_tool.commit()
	add_child(glass_mesh)

	# Layered ivory marble and brass cornice around the spring line of the dome.
	for y_offset in [0.0, 0.22, 0.48]:
		var cornice := MeshInstance3D.new()
		cornice.name = "Dome ivory marble architectural cornice"
		var torus := TorusMesh.new()
		torus.inner_radius = DOME_RADIUS - 0.30 - y_offset * 0.08
		torus.outer_radius = DOME_RADIUS + 0.30 + y_offset * 0.08
		torus.rings = 128
		torus.ring_segments = 16
		cornice.mesh = torus
		cornice.material_override = stone if y_offset == 0.22 else brass
		cornice.position.y = DOME_BASE_Y - 0.12 + y_offset
		add_child(cornice)

	# Central oculus crown: concentric rings and a luminous warm reveal.
	for ring_index in range(3):
		var crown := MeshInstance3D.new()
		crown.name = "Dome oculus concentric gold crown"
		var crown_mesh := TorusMesh.new()
		crown_mesh.inner_radius = DOME_OCULUS_RADIUS + 0.12 + ring_index * 0.20
		crown_mesh.outer_radius = DOME_OCULUS_RADIUS + 0.19 + ring_index * 0.20
		crown_mesh.rings = 96
		crown_mesh.ring_segments = 12
		crown.mesh = crown_mesh
		crown.material_override = brass if ring_index != 1 else brass_shadow
		crown.position.y = DOME_BASE_Y + DOME_RISE - ring_index * 0.08
		add_child(crown)

	# Decorative rosettes at every third rib / ring intersection.
	for rib in range(0, DOME_RIBS, 3):
		for band in range(1, DOME_RINGS, 2):
			var joint := MeshInstance3D.new()
			joint.name = "Dome brass structural rosette"
			var joint_mesh := SphereMesh.new()
			joint_mesh.radius = 0.16
			joint_mesh.height = 0.12
			joint_mesh.radial_segments = 12
			joint_mesh.rings = 6
			joint.mesh = joint_mesh
			joint.material_override = brass
			joint.position = _dome_point(rib, float(band) / float(DOME_RINGS))
			add_child(joint)

func _build_lighting() -> void:
	_build_glass_dome()
	_add_imported_central_chandelier()

	# Existing warm lobby fill lights.
	for x in [-8.0, 0.0, 8.0]:
		for z in [-8.0, 0.0, 8.0]:
			var lamp := OmniLight3D.new()
			lamp.name = "Warm bank ceiling light"
			lamp.position = Vector3(x, 6.9, z)
			lamp.light_color = Color(1.0, 0.82, 0.62)
			lamp.light_energy = 1.35
			lamp.omni_range = 11.0
			lamp.shadow_enabled = false
			add_child(lamp)

	# Four broad downlights wash the marble-and-brass dome cornice.
	for angle_index in range(4):
		var angle := TAU * float(angle_index) / 4.0
		var downlight := SpotLight3D.new()
		downlight.name = "Dome warm architectural wash"
		downlight.position = Vector3(8.7 * cos(angle), 7.15, 8.7 * sin(angle))
		downlight.rotation.x = -PI * 0.5
		downlight.light_color = Color(1.0, 0.78, 0.52)
		downlight.light_energy = 1.8
		downlight.spot_range = 15.0
		downlight.spot_angle = 62.0
		downlight.shadow_enabled = false
		add_child(downlight)


func _build_side_rooms() -> void:
	# Left wing: two compact office / records rooms, with clear door openings.
	_add_box("Left office outer partition", Vector3(-12.2, 2.8, -1.0), Vector3(0.25, 5.2, 8.0), mat_wall)
	_add_box("Left office inner partition", Vector3(-7.3, 2.8, -1.0), Vector3(0.25, 5.2, 8.0), mat_wall)
	_add_box("Left office rear wall", Vector3(-9.75, 2.8, -5.0), Vector3(5.0, 5.2, 0.25), mat_wall)
	_add_box("Left office front wall A", Vector3(-11.1, 2.8, 3.0), Vector3(2.3, 5.2, 0.25), mat_wall)
	_add_box("Left office front wall B", Vector3(-8.4, 2.8, 3.0), Vector3(2.2, 5.2, 0.25), mat_wall)
	_add_box("Left office glass panel", Vector3(-9.75, 2.9, -4.82), Vector3(3.8, 3.8, 0.08), mat_glass, false)
	_add_box("Left office desk", Vector3(-9.8, 1.0, -1.5), Vector3(2.8, 0.9, 1.1), mat_dark)
	_add_box("Left office desk top", Vector3(-9.8, 1.5, -1.5), Vector3(2.95, 0.12, 1.2), mat_marble, false)
	_add_box("Left office computer", Vector3(-9.8, 2.0, -1.9), Vector3(0.8, 0.55, 0.08), mat_screen, false)
	_add_box("Left office filing cabinet", Vector3(-11.4, 1.2, 1.0), Vector3(0.75, 1.5, 0.75), mat_metal)

	# Right wing: a public office area beyond the security room.
	_add_box("Right office outer partition", Vector3(12.2, 2.8, 8.0), Vector3(0.25, 5.2, 9.0), mat_wall)
	_add_box("Right office inner partition", Vector3(7.3, 2.8, 8.0), Vector3(0.25, 5.2, 9.0), mat_wall)
	_add_box("Right office rear wall", Vector3(9.75, 2.8, 3.5), Vector3(5.0, 5.2, 0.25), mat_wall)
	_add_box("Right office front wall A", Vector3(8.4, 2.8, 12.5), Vector3(2.2, 5.2, 0.25), mat_wall)
	_add_box("Right office front wall B", Vector3(11.1, 2.8, 12.5), Vector3(2.3, 5.2, 0.25), mat_wall)
	_add_box("Right office glass panel", Vector3(9.75, 2.9, 3.68), Vector3(3.8, 3.8, 0.08), mat_glass, false)
	_add_box("Right office meeting table", Vector3(9.8, 1.0, 7.5), Vector3(2.8, 0.35, 1.4), mat_dark)
	_add_box("Right office meeting table top", Vector3(9.8, 1.22, 7.5), Vector3(2.95, 0.12, 1.5), mat_marble, false)
	_add_box("Right office cabinet", Vector3(11.5, 1.2, 10.5), Vector3(0.8, 1.6, 0.8), mat_metal)

	# Short corridor dividers create alternate routes without sealing the lobby.
	_add_box("Left corridor divider rear", Vector3(-6.3, 2.2, -5.3), Vector3(0.22, 4.2, 2.8), mat_dark)
	_add_box("Right corridor divider front", Vector3(6.3, 2.2, 5.0), Vector3(0.22, 4.2, 2.4), mat_dark)


func _build_central_floor_design() -> void:
	# Flat layered medallion inspired by the bank's circular marble floor.
	var outer := MeshInstance3D.new()
	outer.name = "Central floor medallion outer"
	var outer_mesh := CylinderMesh.new()
	outer_mesh.top_radius = 3.4
	outer_mesh.bottom_radius = 3.4
	outer_mesh.height = 0.045
	outer.mesh = outer_mesh
	outer.material_override = mat_dark
	outer.position = Vector3(0.0, 0.535, 0.0)
	add_child(outer)

	var gold_ring := MeshInstance3D.new()
	gold_ring.name = "Central floor medallion gold"
	var gold_mesh := CylinderMesh.new()
	gold_mesh.top_radius = 2.85
	gold_mesh.bottom_radius = 2.85
	gold_mesh.height = 0.05
	gold_ring.mesh = gold_mesh
	gold_ring.material_override = mat_gold
	gold_ring.position = Vector3(0.0, 0.57, 0.0)
	add_child(gold_ring)

	var inner := MeshInstance3D.new()
	inner.name = "Central floor medallion marble"
	var inner_mesh := CylinderMesh.new()
	inner_mesh.top_radius = 2.55
	inner_mesh.bottom_radius = 2.55
	inner_mesh.height = 0.055
	inner.mesh = inner_mesh
	inner.material_override = mat_marble
	inner.position = Vector3(0.0, 0.605, 0.0)
	add_child(inner)

	var center := MeshInstance3D.new()
	center.name = "Central floor medallion center"
	var center_mesh := CylinderMesh.new()
	center_mesh.top_radius = 1.05
	center_mesh.bottom_radius = 1.05
	center_mesh.height = 0.06
	center.mesh = center_mesh
	center.material_override = mat_dark
	center.position = Vector3(0.0, 0.65, 0.0)
	add_child(center)


func _build_bank_details() -> void:
	# Decorative gold lines around the central feature.
	for side in [-1.0, 1.0]:
		_add_box("Medallion gold floor inlay", Vector3(side * 4.0, 0.535, 0.0), Vector3(0.08, 0.025, 7.0), mat_gold, false)
		_add_box("Medallion gold floor inlay", Vector3(0.0, 0.535, side * 4.0), Vector3(7.0, 0.025, 0.08), mat_gold, false)

	# Lobby planters and low decorative benches.
	for x in [-5.8, 5.8]:
		_add_box("Lobby planter base", Vector3(x, 0.78, -4.0), Vector3(1.3, 0.45, 1.3), mat_dark)
		_add_box("Lobby planter gold rim", Vector3(x, 1.03, -4.0), Vector3(1.4, 0.08, 1.4), mat_gold, false)
		_add_box("Lobby decorative bench", Vector3(x, 0.82, 4.2), Vector3(2.2, 0.3, 0.65), mat_dark)

	# A pair of teller windows behind the reception counter.
	for x in [-2.7, 2.7]:
		_add_box("Teller window frame", Vector3(x, 3.2, 8.35), Vector3(2.0, 1.35, 0.12), mat_gold, false)
		_add_box("Teller window glass", Vector3(x, 3.2, 8.27), Vector3(1.75, 1.1, 0.05), mat_glass, false)
		_add_box("Teller counter", Vector3(x, 1.7, 7.75), Vector3(2.0, 0.22, 0.7), mat_marble)

	# Ceiling trim gives the large room a more finished architectural frame.
	_add_box("Front ceiling gold trim", Vector3(0.0, 7.35, 13.2), Vector3(25.0, 0.12, 0.12), mat_gold, false)
	_add_box("Rear ceiling gold trim", Vector3(0.0, 7.35, -13.2), Vector3(25.0, 0.12, 0.12), mat_gold, false)


func _build_ground_safety_bounds() -> void:
	# Invisible collision-only barriers keep the player on the 60x60 ground.
	# BankMap is scaled 2x, so these sit just inside the floor's +/-30m edge.
	var bounds := [
		{"name": "Ground safety left", "position": Vector3(-14.8, 3.5, 0.0), "size": Vector3(0.2, 6.0, 29.6)},
		{"name": "Ground safety right", "position": Vector3(14.8, 3.5, 0.0), "size": Vector3(0.2, 6.0, 29.6)},
		{"name": "Ground safety front", "position": Vector3(0.0, 3.5, 14.8), "size": Vector3(29.6, 6.0, 0.2)},
		{"name": "Ground safety rear", "position": Vector3(0.0, 3.5, -14.8), "size": Vector3(29.6, 6.0, 0.2)}
	]
	for bound in bounds:
		var body := StaticBody3D.new()
		body.name = bound["name"]
		body.position = bound["position"]
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = bound["size"]
		collision.shape = shape
		body.add_child(collision)
		add_child(body)


func _build_premium_architecture() -> void:
	# Architectural wall panels and polished metal reveals.
	for side in [-1.0, 1.0]:
		var x: float = side * 13.94
		for z in [-10.0, -5.0, 0.0, 5.0, 10.0]:
			_add_box("Wall panel vertical gold reveal", Vector3(x, 3.4, z), Vector3(0.055, 4.8, 0.055), mat_gold, false)
		_add_box("Wall panel lower rail", Vector3(x, 1.25, 0.0), Vector3(0.06, 0.08, 27.0), mat_gold, false)
		_add_box("Wall panel upper rail", Vector3(x, 6.2, 0.0), Vector3(0.06, 0.08, 27.0), mat_gold, false)

	# The former flat coffers are replaced by the central glass dome.

	# Slim gold framing around the vault approach.
	for x in [-3.15, 3.15]:
		_add_box("Vault entrance gold upright", Vector3(x, 3.3, -7.08), Vector3(0.12, 6.0, 0.16), mat_gold, false)
	_add_box("Vault entrance gold header", Vector3(0.0, 6.25, -7.08), Vector3(6.4, 0.14, 0.16), mat_gold, false)

	# Real imported GLB wall sconces are placed by _build_wall_finishes().

	# Small details on reception and service desks.
	for x in [-3.0, 0.0, 3.0]:
		_add_box("Reception desk brass detail", Vector3(x, 1.25, 5.43), Vector3(0.06, 0.48, 0.035), mat_gold, false)


func _add_decor_panel(panel_name: String, at: Vector3, dimensions: Vector3, material: Material) -> void:
	# Decorative geometry has no physics body, keeping mobile collision costs low.
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = panel_name
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.position = at
	add_child(mesh_instance)


func _build_wall_finishes() -> void:
	# WEST WALL — one continuous full-height real PBR marble surface.
	# This replaces the five small inset panels so the stone pattern covers the whole wall.
	_add_decor_panel("Full west wall natural marble cladding", Vector3(-13.965, 4.0, 0.0), Vector3(0.045, 6.9, 28.0), mat_wall_marble)

	# Keep fine brass architectural framing over the continuous marble surface.
	for z in [-10.5, -5.0, 0.5, 6.0, 11.0]:
		for y in [1.88, 5.42]:
			_add_decor_panel("Classic wall brass horizontal moulding", Vector3(-13.91, y, z), Vector3(0.075, 0.075, 4.48), mat_gold)
		for side_z in [-2.18, 2.18]:
			_add_decor_panel("Classic wall brass vertical moulding", Vector3(-13.91, 3.65, z + side_z), Vector3(0.075, 3.62, 0.075), mat_gold)

	# Real imported GLB sconces, mounted slightly proud of the wall with brass hardware.
	for z in [-8.0, 2.0, 10.0]:
		_add_wall_sconce_model(Vector3(-13.94, 3.75, z), PI * 0.5)
	for z in [-8.0, 2.0, 10.0]:
		_add_wall_sconce_model(Vector3(13.94, 3.75, z), -PI * 0.5)

	# EAST WALL — dark security panels, thin amber LED guides and steel seams.
	for z in [-10.0, -5.0, 0.0, 5.0, 10.0]:
		_add_decor_panel("Security wall recessed dark panel", Vector3(13.955, 3.7, z), Vector3(0.035, 4.15, 4.55), mat_security)
		_add_decor_panel("Security wall upper LED", Vector3(13.91, 5.68, z), Vector3(0.07, 0.055, 4.35), mat_light)
		_add_decor_panel("Security wall lower metal rail", Vector3(13.91, 1.62, z), Vector3(0.07, 0.10, 4.35), mat_metal)
		for side_z in [-2.22, 2.22]:
			_add_decor_panel("Security wall vertical steel seam", Vector3(13.91, 3.7, z + side_z), Vector3(0.07, 4.1, 0.07), mat_metal)
		_add_decor_panel("Security wall status strip", Vector3(13.89, 3.45, z - 1.72), Vector3(0.06, 0.34, 0.10), mat_screen)

	# NORTH / REAR WALL — industrial concrete and steel around the vault approach.
	for x in [-10.0, -5.0, 5.0, 10.0]:
		_add_decor_panel("Industrial wall concrete panel", Vector3(x, 3.75, -13.955), Vector3(4.35, 4.35, 0.035), mat_concrete)
		_add_decor_panel("Industrial wall steel top rail", Vector3(x, 5.98, -13.91), Vector3(4.42, 0.12, 0.07), mat_metal)
		_add_decor_panel("Industrial wall steel bottom rail", Vector3(x, 1.52, -13.91), Vector3(4.42, 0.14, 0.07), mat_metal)
		for side_x in [-2.12, 2.12]:
			_add_decor_panel("Industrial wall vertical reinforcement", Vector3(x + side_x, 3.75, -13.91), Vector3(0.12, 4.45, 0.07), mat_metal)
		_add_decor_panel("Industrial wall amber warning plate", Vector3(x, 2.05, -13.88), Vector3(0.92, 0.24, 0.08), mat_gold)

	# SOUTH / ENTRANCE — continuous PBR marble facade around the revolving door.
	# Cover the full visible side wings and the narrow returns; no black or timber wall finish remains.
	for side in [-1.0, 1.0]:
		_add_decor_panel("Full-height PBR marble entrance wing", Vector3(side * 5.08, 4.0, 14.005), Vector3(5.12, 6.92, 0.075), mat_wall_marble)
		_add_decor_panel("PBR marble inner face of revolving-door return", Vector3(side * 2.635, 3.95, 14.12), Vector3(0.18, 6.85, 0.48), mat_wall_marble)
		_add_decor_panel("PBR marble side face of revolving-door return", Vector3(side * 2.76, 3.95, 13.91), Vector3(0.075, 6.85, 0.42), mat_wall_marble)
		_add_decor_panel("Entrance wing lower brass reveal", Vector3(side * 5.08, 0.82, 13.94), Vector3(4.85, 0.055, 0.035), mat_gold)
		_add_decor_panel("Entrance wing upper brass reveal", Vector3(side * 5.08, 6.95, 13.94), Vector3(4.85, 0.055, 0.035), mat_gold)

	# Close the exposed lintel gap above the revolving door with matching marble.
	_add_decor_panel("Full marble lintel above revolving entrance", Vector3(0.0, 7.12, 14.005), Vector3(5.15, 0.62, 0.075), mat_wall_marble)
	_add_decor_panel("Marble inner lintel return", Vector3(0.0, 7.12, 13.78), Vector3(5.15, 0.62, 0.075), mat_wall_marble)


var wall_sconce_scene: PackedScene

func _add_wall_sconce_model(at: Vector3, facing_y: float) -> void:
	# The wall plate and brass arm physically bridge the fixture to the marble surface.
	if wall_sconce_scene == null:
		wall_sconce_scene = load("res://assets/models/lighting/fantasy-wall-sconce-kit.glb") as PackedScene
	if wall_sconce_scene == null:
		push_warning("Wall sconce GLB could not be loaded. Check the imported asset path.")
		return

	var inward := 1.0 if facing_y > 0.0 else -1.0
	var mount := Node3D.new()
	mount.name = "Wall mounted brass sconce assembly"
	mount.position = at
	add_child(mount)

	# Backplate sits against the wall; the short arm projects into the room.
	var backplate := MeshInstance3D.new()
	backplate.name = "Sconce brass wall backplate"
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(0.10, 0.58, 0.38)
	backplate.mesh = plate_mesh
	backplate.material_override = mat_gold
	backplate.position = Vector3(inward * 0.015, 0.0, 0.0)
	mount.add_child(backplate)

	var arm := MeshInstance3D.new()
	arm.name = "Sconce brass support arm"
	var arm_mesh := CylinderMesh.new()
	arm_mesh.top_radius = 0.055
	arm_mesh.bottom_radius = 0.075
	arm_mesh.height = 0.34
	arm.mesh = arm_mesh
	arm.material_override = mat_gold
	arm.position = Vector3(inward * 0.20, -0.02, 0.0)
	arm.rotation.z = PI * 0.5
	mount.add_child(arm)

	var fixture := wall_sconce_scene.instantiate() as Node3D
	if fixture == null:
		push_warning("Wall sconce GLB did not instantiate as Node3D.")
		mount.queue_free()
		return
	fixture.name = "Imported detailed wall sconce fixture"
	fixture.position = Vector3(inward * 0.34, 0.0, 0.0)
	fixture.rotation.y = facing_y
	fixture.scale = Vector3(0.85, 0.85, 0.85)
	mount.add_child(fixture)

	# A warm, broader light pool now reaches the floor and nearby marble wall.
	var warm_light := OmniLight3D.new()
	warm_light.name = "Warm gold sconce illumination"
	warm_light.position = at + Vector3(inward * 0.78, -0.08, 0.0)
	warm_light.light_color = Color(1.0, 0.68, 0.34)
	warm_light.light_energy = 1.35
	warm_light.omni_range = 6.0
	warm_light.shadow_enabled = false
	add_child(warm_light)


func _add_imported_central_chandelier() -> void:
	# Real Poly Haven Chandelier_03 model with its original PBR materials and textures.
	var chandelier_scene := load("res://assets/models/lighting/chandelier_03/Chandelier_03_4k.gltf") as PackedScene
	if chandelier_scene == null:
		push_warning("Chandelier_03 GLTF failed to load. Check the model and texture files.")
		return

	var chandelier := chandelier_scene.instantiate() as Node3D
	if chandelier == null:
		push_warning("Chandelier_03 root is not a Node3D.")
		return

	chandelier.name = "Imported photorealistic central crystal chandelier"
	# The GLTF origin is at the ceiling mount; its geometry extends downward.
	# Scale is tuned for the bank lobby while preserving the original proportions.
	chandelier.position = Vector3(0.0, 7.20, 0.0)
	chandelier.scale = Vector3(2.2, 2.2, 2.2)
	add_child(chandelier)

	# One warm, non-shadowing light supplements the emissive bulbs and ceiling lighting.
	# Shadows are disabled to keep the mobile render cost controlled.
	var chandelier_light := OmniLight3D.new()
	chandelier_light.name = "Warm illumination from central chandelier"
	chandelier_light.position = Vector3(0.0, 5.55, 0.0)
	chandelier_light.light_color = Color(1.0, 0.78, 0.52)
	chandelier_light.light_energy = 3.0
	chandelier_light.omni_range = 12.0
	chandelier_light.shadow_enabled = false
	add_child(chandelier_light)
