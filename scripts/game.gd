extends Node3D

const SOLDIERS_PER_SIDE := 16
const WORLD_SCALE := 1.0
const PLAYER_SPEED := 8.0

var player: CharacterBody3D
var player_camera: Camera3D
var ui_layer: CanvasLayer
var move_flags := {"forward": false, "back": false, "left": false, "right": false}
var battle_units: Array[CharacterBody3D] = []
var red_score := 0
var blue_score := 0
var status_label: Label

func _ready() -> void:
	_setup_environment()
	_load_generated_world()
	_create_player()
	_create_armies()
	_create_mobile_ui()
	_update_status()

func _setup_environment() -> void:
	var env := WorldEnvironment.new()
	var world_env := Environment.new()
	world_env.background_mode = Environment.BG_SKY
	world_env.sky = Sky.new()
	world_env.sky.sky_material = ProceduralSkyMaterial.new()
	world_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	world_env.ambient_light_energy = 0.8
	world_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = world_env
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	add_child(sun

)

func _load_generated_world() -> void:
	var dir := DirAccess.open("res://generated_world")
	if dir == null:
		_add_generation_notice()
		_create_fallback_ground()
		return
	dir.list_dir_begin()
	var filename := dir.get_next()
	var loaded := 0
	var failed := 0
	while filename != "":
		if filename.to_lower().ends_with(".glb"):
			var gltf := GLTFDocument.new()
			var state := GLTFState.new()
			var source_path := "res://generated_world/" + filename
			var import_error := gltf.append_from_file(source_path, state)
			if import_error == OK:
				var world_chunk := gltf.generate_scene(state)
				if world_chunk != null:
					world_chunk.name = filename.get_basename()
					add_child(world_chunk)
					loaded += 1
				else:
					push_error("GLB scene generation failed: " + source_path)
					failed += 1
			else:
				push_error("GLB import failed (%s): %s" % [error_string(import_error), source_path])
				failed += 1
		filename = dir.get_next()
	dir.list_dir_end()
	print("Generated GLB chunks loaded: %d; failed: %d" % [loaded, failed])
	if loaded == 0:
		push_warning("No generated GLB world chunks were imported.")
		_create_fallback_ground()

func _add_generation_notice() -> void:
	push_warning("Generated world folder is missing. Run the GitHub Actions world generation workflow.")

func _create_fallback_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "FallbackGround"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1200, 1, 1200)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position.y = -0.5
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.24, 0.38, 0.20)
	visual.material_override = material
	ground.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	collision.position.y = -0.5
	ground.add_child(collision)
	add_child(ground)

func _create_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 2, 0)
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.45
	body_mesh.height = 1.9
	var visual := MeshInstance3D.new()
	visual.mesh = body_mesh
	var armor := StandardMaterial3D.new()
	armor.albedo_color = Color(0.9, 0.72, 0.18)
	visual.material_override = armor
	player.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.45
	shape.height = 1.9
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	var pivot := Node3D.new()
	pivot.position = Vector3(0, 1.5, 0)
	player.add_child(pivot)
	player_camera = Camera3D.new()
	player_camera.position = Vector3(0, 5, 10)
	player_camera.rotation_degrees = Vector3(-22, 0, 0)
	player_camera.current = true
	pivot.add_child(player_camera)

func _create_armies() -> void:
	for i in range(SOLDIERS_PER_SIDE):
		var red := _create_soldier(Color(0.72, 0.12, 0.10), "Red")
		red.position = Vector3(-95 + (i % 4) * 7, 1, -35 + int(i / 4) * 8)
		battle_units.append(red)
	for i in range(SOLDIERS_PER_SIDE):
		var blue := _create_soldier(Color(0.12, 0.28, 0.78), "Blue")
		blue.position = Vector3(95 - (i % 4) * 7, 1, 35 - int(i / 4) * 8)
		battle_units.append(blue)

func _create_soldier(team_color: Color, team_name: String) -> CharacterBody3D:
	var unit := CharacterBody3D.new()
	unit.name = team_name + "Soldier"
	unit.set_meta("team", team_name)
	unit.set_meta("hp", 100.0)
	unit.set_meta("attack_timer", randf_range(0.0, 1.0))
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.38
	torso_mesh.height = 1.45
	torso.mesh = torso_mesh
	torso.position.y = 0.85
	var armor := StandardMaterial3D.new()
	armor.albedo_color = team_color
	torso.material_override = armor
	unit.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head.mesh = head_mesh
	head.position.y = 1.72
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.72, 0.54, 0.40)
	head.material_override = skin
	unit.add_child(head)
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collider.shape = capsule
	unit.add_child(collider)
	add_child(unit)
	return unit

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var direction := Vector3.ZERO
	if move_flags["forward"] or Input.is_action_pressed("ui_up"):
		direction.z -= 1
	if move_flags["back"] or Input.is_action_pressed("ui_down"):
		direction.z += 1
	if move_flags["left"] or Input.is_action_pressed("ui_left"):
		direction.x -= 1
	if move_flags["right"] or Input.is_action_pressed("ui_right"):
		direction.x += 1
	direction = direction.normalized()
	player.velocity.x = direction.x * PLAYER_SPEED
	player.velocity.z = direction.z * PLAYER_SPEED
	if not player.is_on_floor():
		player.velocity.y -= 24.0 * delta
	else:
		player.velocity.y = -0.2
	player.move_and_slide()
	_run_battle_ai(delta)
	_update_status()

func _run_battle_ai(delta: float) -> void:
	for unit in battle_units:
		if not is_instance_valid(unit):
			continue
		var team: String = unit.get_meta("team")
		var nearest: CharacterBody3D = null
		var nearest_distance := INF
		for enemy in battle_units:
			if not is_instance_valid(enemy) or enemy.get_meta("team") == team:
				continue
			var distance := unit.global_position.distance_to(enemy.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest = enemy
		if nearest == null:
			continue
		if nearest_distance > 2.0:
			var direction := (nearest.global_position - unit.global_position).normalized()
			unit.velocity.x = direction.x * 2.7
			unit.velocity.z = direction.z * 2.7
			unit.move_and_slide()
			unit.look_at(Vector3(nearest.global_position.x, unit.global_position.y, nearest.global_position.z))
		else:
			var cooldown: float = unit.get_meta("attack_timer")
			cooldown -= delta
			if cooldown <= 0.0:
				var hp: float = nearest.get_meta("hp")
				nearest.set_meta("hp", hp - 12.0)
				unit.set_meta("attack_timer", 0.8)
				if hp <= 12.0:
					nearest.queue_free()
			else:
				unit.set_meta("attack_timer", cooldown)

func _create_mobile_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(root)
	status_label = Label.new()
	status_label.position = Vector2(18, 16)
	status_label.add_theme_font_size_override("font_size", 22)
	root.add_child(status_label)
	var left_x := 32
	var bottom_y := 550
	_make_hold_button(root, "▲", Vector2(left_x + 72, bottom_y), "forward")
	_make_hold_button(root, "▼", Vector2(left_x + 72, bottom_y + 86), "back")
	_make_hold_button(root, "◀", Vector2(left_x, bottom_y + 43), "left")
	_make_hold_button(root, "▶", Vector2(left_x + 144, bottom_y + 43), "right")
	var attack := Button.new()
	attack.text = "هجوم"
	attack.position = Vector2(1080, 555)
	attack.size = Vector2(150, 90)
	attack.add_theme_font_size_override("font_size", 26)
	attack.pressed.connect(_player_attack)
	root.add_child(attack)
	var command := Button.new()
	command.text = "تقدم الجيش"
	command.position = Vector2(900, 555)
	command.size = Vector2(160, 90)
	command.add_theme_font_size_override("font_size", 22)
	command.pressed.connect(_command_armies)
	root.add_child(command)

func _make_hold_button(root: Control, label_text: String, pos: Vector2, key: String) -> void:
	var button := Button.new()
	button.text = label_text
	button.position = pos
	button.size = Vector2(68, 68)
	button.add_theme_font_size_override("font_size", 28)
	button.button_down.connect(func(): move_flags[key] = true)
	button.button_up.connect(func(): move_flags[key] = false)
	root.add_child(button)

func _player_attack() -> void:
	for unit in battle_units:
		if is_instance_valid(unit) and unit.get_meta("team") == "Blue":
			if player.global_position.distance_to(unit.global_position) < 5.0:
				unit.set_meta("hp", float(unit.get_meta("hp")) - 35.0)
				if float(unit.get_meta("hp")) <= 0:
					unit.queue_free()
				return

func _command_armies() -> void:
	for unit in battle_units:
		if is_instance_valid(unit):
			unit.set_meta("attack_timer", 0.1)

func _update_status() -> void:
	if status_label == null:
		return
	var red_alive := 0
	var blue_alive := 0
	for unit in battle_units:
		if is_instance_valid(unit):
			if unit.get_meta("team") == "Red":
				red_alive += 1
			else:
				blue_alive += 1
	status_label.text = "Village Battle | الأحمر: %d | الأزرق: %d" % [red_alive, blue_alive]
