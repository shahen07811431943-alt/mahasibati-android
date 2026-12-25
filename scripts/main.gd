extends Node3D

const MAP_SIZE := 180.0
const UNIT_COUNT := 40
var rng := RandomNumberGenerator.new()
var units: Array[Dictionary] = []
var player: CharacterBody3D
var player_health := 100
var battle_time := 0.0
var status_label: Label
var camera: Camera3D

func _ready() -> void:
    rng.seed = 20261225
    _build_environment()
    _build_village()
    _build_armies()
    _build_player()
    _build_camera()
    _build_ui()

func _process(delta: float) -> void:
    battle_time += delta
    _update_armies(delta)
    _update_camera(delta)
    if is_instance_valid(status_label):
        status_label.text = "Village Battle | الجنود: %d | صحة اللاعب: %d | زمن المعركة: %d" % [units.size(), player_health, int(battle_time)]

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("#87b9d6")
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("#c7d8e6")
    environment.ambient_light_energy = 0.8
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 1.4
    sun.shadow_enabled = true
    add_child(sun)

    _box(Vector3(0, -1, 0), Vector3(MAP_SIZE, 2, MAP_SIZE), Color("#5d884b"), "Ground")
    for i in range(18):
        var x := rng.randf_range(-MAP_SIZE / 2.0, MAP_SIZE / 2.0)
        var z := rng.randf_range(-MAP_SIZE / 2.0, MAP_SIZE / 2.0)
        _tree(Vector3(x, 0, z))

func _build_village() -> void:
    _castle(Vector3(-55, 0, -48), Color("#a63d3d"), "Red Castle")
    _castle(Vector3(55, 0, 48), Color("#3d61a6"), "Blue Castle")

    for i in range(4):
        var angle := TAU * float(i) / 4.0
        _palace(Vector3(cos(angle) * 25.0, 0, sin(angle) * 25.0))
    for i in range(80):
        var angle := TAU * float(i) / 80.0
        var radius := 38.0 + float(i % 5) * 3.0
        _house(Vector3(cos(angle) * radius, 0, sin(angle) * radius))
    for i in range(12):
        var angle := TAU * float(i) / 12.0
        _tower(Vector3(cos(angle) * 78.0, 0, sin(angle) * 78.0))

    _box(Vector3(0, 0.05, 0), Vector3(14, 0.2, 14), Color("#9b753e"), "Central Square")

func _build_armies() -> void:
    for i in range(UNIT_COUNT):
        var red := i < UNIT_COUNT / 2
        var side := -1.0 if red else 1.0
        var unit_position := Vector3(side * rng.randf_range(35.0, 58.0), 1.2, rng.randf_range(-20.0, 20.0))
        var soldier := _unit(unit_position, Color("#b83232") if red else Color("#3261b8"))
        units.append({"node": soldier, "red": red, "health": 100, "cooldown": rng.randf_range(0.0, 1.5)})

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.5, 12)
    add_child(player)

    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.height = 3.0
    capsule.radius = 0.7
    mesh.mesh = capsule
    mesh.material_override = _material(Color("#f0c44d"))
    player.add_child(mesh)

func _build_camera() -> void:
    camera = Camera3D.new()
    add_child(camera)
    camera.position = player.position + Vector3(0, 24, 28)
    camera.look_at_from_position(camera.position, player.position)
    camera.current = true

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    status_label = Label.new()
    status_label.position = Vector2(24, 20)
    status_label.add_theme_font_size_override("font_size", 22)
    layer.add_child(status_label)

    var help := Label.new()
    help.position = Vector2(24, 55)
    help.text = "WASD للتحرك | زر الفأرة للهجوم | الهدف: هزيمة الجيش المقابل"
    help.add_theme_font_size_override("font_size", 16)
    layer.add_child(help)

func _update_armies(delta: float) -> void:
    # Iterate over a snapshot because attacks can remove entries from units.
    var snapshot: Array[Dictionary] = units.duplicate()
    for unit in snapshot:
        var unit_node: Node3D = unit.get("node")
        if not is_instance_valid(unit_node):
            _remove_unit(unit_node)
            continue

        var cooldown := float(unit.get("cooldown", 0.0)) - delta
        unit["cooldown"] = cooldown
        _update_unit_record(unit_node, unit)

        var target := _nearest_enemy(unit)
        if not is_instance_valid(target):
            continue

        var distance: float = unit_node.position.distance_to(target.position)
        if distance > 3.0:
            unit_node.position = unit_node.position.move_toward(target.position, delta * 2.0)
        elif cooldown <= 0.0:
            _damage_target(target, 10)
            unit["cooldown"] = 1.0
            _update_unit_record(unit_node, unit)

func _update_unit_record(unit_node: Node3D, updated: Dictionary) -> void:
    for index in range(units.size()):
        if units[index].get("node") == unit_node:
            units[index] = updated
            return

func _remove_unit(unit_node: Node3D) -> void:
    for index in range(units.size() - 1, -1, -1):
        if units[index].get("node") == unit_node:
            units.remove_at(index)
            return

func _nearest_enemy(unit: Dictionary) -> Node3D:
    var source_node: Node3D = unit.get("node")
    if not is_instance_valid(source_node):
        return null

    var source_red: bool = bool(unit.get("red", false))
    var best: Node3D = null
    var best_distance := INF
    for other in units.duplicate():
        if bool(other.get("red", false)) == source_red:
            continue
        var other_node: Node3D = other.get("node")
        if not is_instance_valid(other_node):
            continue
        var distance: float = source_node.position.distance_to(other_node.position)
        if distance < best_distance:
            best_distance = distance
            best = other_node
    return best

func _damage_target(target: Node3D, amount: int) -> void:
    if not is_instance_valid(target):
        return

    for index in range(units.size()):
        var unit: Dictionary = units[index]
        if unit.get("node") != target:
            continue

        unit["health"] = int(unit.get("health", 100)) - amount
        units[index] = unit
        if int(unit["health"]) <= 0:
            units.remove_at(index)
            target.queue_free()
        return

func _update_camera(delta: float) -> void:
    if not is_instance_valid(player) or not is_instance_valid(camera):
        return

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    player.position.x += input_vector.x * delta * 12.0
    player.position.z += input_vector.y * delta * 12.0
    player.position.x = clamp(player.position.x, -MAP_SIZE / 2.0, MAP_SIZE / 2.0)
    player.position.z = clamp(player.position.z, -MAP_SIZE / 2.0, MAP_SIZE / 2.0)
    camera.position = player.position + Vector3(0, 24, 28)
    camera.look_at_from_position(camera.position, player.position)

    if Input.is_action_just_pressed("attack"):
        for unit in units.duplicate():
            if not bool(unit.get("red", false)):
                var enemy: Node3D = unit.get("node")
                if is_instance_valid(enemy) and player.position.distance_to(enemy.position) < 8.0:
                    _damage_target(enemy, 35)
                    break

func _house(pos: Vector3) -> void:
    _box(pos + Vector3(0, 2, 0), Vector3(5, 4, 5), Color("#d39a63"), "House")
    _box(pos + Vector3(0, 4.5, 0), Vector3(5.5, 1, 5.5), Color("#783f2b"), "Roof")

func _palace(pos: Vector3) -> void:
    _box(pos + Vector3(0, 4, 0), Vector3(12, 8, 10), Color("#d5c0a0"), "Palace")
    _box(pos + Vector3(0, 8.5, 0), Vector3(13, 1, 11), Color("#5a2d2d"), "Palace Roof")

func _castle(pos: Vector3, color: Color, title: String) -> void:
    _box(pos + Vector3(0, 5, 0), Vector3(18, 10, 18), color, title)
    for x in [-7.0, 7.0]:
        for z in [-7.0, 7.0]:
            _tower(pos + Vector3(x, 0, z))

func _tower(pos: Vector3) -> void:
    _box(pos + Vector3(0, 5, 0), Vector3(4, 10, 4), Color("#817d76"), "Watch Tower")

func _tree(pos: Vector3) -> void:
    _box(pos + Vector3(0, 2, 0), Vector3(1, 4, 1), Color("#65452d"), "Tree Trunk")
    _box(pos + Vector3(0, 5, 0), Vector3(4, 4, 4), Color("#2e713d"), "Tree Crown")

func _unit(pos: Vector3, color: Color) -> Node3D:
    var unit := Node3D.new()
    unit.position = pos
    add_child(unit)

    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.height = 2.4
    capsule.radius = 0.45
    mesh.mesh = capsule
    mesh.material_override = _material(color)
    unit.add_child(mesh)
    return unit

func _box(pos: Vector3, size: Vector3, color: Color, node_name: String) -> Node3D:
    var node := MeshInstance3D.new()
    node.name = node_name
    node.position = pos
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.material_override = _material(color)
    add_child(node)
    return node

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    return material
