extends CharacterBody3D
class_name EclipsePlayer

signal health_changed(value: int)
signal status_changed(message: String)

const MOVE_SPEED := 5.0
const ATTACK_DAMAGE := 35
const KNIGHT_PATH := "res://assets/characters/royal_knight.glb"
const SWORD_PATH := "res://assets/weapons/realistic_longsword.glb"

var health := 100
var attack_timer := 0.0
var magic_timer := 0.0
var sword: Node3D
var visual_root: Node3D
var imported_knight := false

func _ready() -> void:
    _make_visual()
    _make_camera()
    _register_input()
    add_to_group("player")

func _register_input() -> void:
    var actions := {
        "move_forward": [KEY_W, KEY_UP],
        "move_back": [KEY_S, KEY_DOWN],
        "move_left": [KEY_A, KEY_LEFT],
        "move_right": [KEY_D, KEY_RIGHT],
        "attack": [KEY_SPACE],
        "magic": [KEY_Q],
        "interact": [KEY_E]
    }
    for action in actions:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for keycode in actions[action]:
            var key := InputEventKey.new()
            key.physical_keycode = keycode
            InputMap.action_add_event(action, key)

func _make_visual() -> void:
    visual_root = Node3D.new()
    visual_root.name = "VisualRoot"
    add_child(visual_root)

    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.95
    collider.shape = capsule
    collider.position.y = 0.98
    add_child(collider)

    if ResourceLoader.exists(KNIGHT_PATH):
        var knight_scene := load(KNIGHT_PATH) as PackedScene
        if knight_scene != null:
            var knight := knight_scene.instantiate() as Node3D
            if knight != null:
                knight.name = "RoyalKnight"
                knight.scale = Vector3.ONE
                visual_root.add_child(knight)
                imported_knight = true
                _add_realistic_weapon()
                return

    _build_fallback_knight()

func _add_realistic_weapon() -> void:
    sword = Node3D.new()
    sword.name = "LongswordPivot"
    sword.position = Vector3(0.78, 1.05, 0.0)
    visual_root.add_child(sword)

    if ResourceLoader.exists(SWORD_PATH):
        var sword_scene := load(SWORD_PATH) as PackedScene
        if sword_scene != null:
            var weapon := sword_scene.instantiate() as Node3D
            if weapon != null:
                weapon.scale = Vector3(0.78, 0.78, 0.78)
                weapon.position = Vector3(0.0, 0.12, 0.0)
                sword.add_child(weapon)
                return

    _add_simple_weapon()

func _build_fallback_knight() -> void:
    var armor := StandardMaterial3D.new()
    armor.albedo_color = Color(0.24, 0.27, 0.34)
    armor.metallic = 0.72
    armor.roughness = 0.3

    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.43
    torso_mesh.height = 1.35
    torso.mesh = torso_mesh
    torso.position.y = 1.05
    torso.material_override = armor
    visual_root.add_child(torso)

    var helmet := MeshInstance3D.new()
    var helmet_mesh := SphereMesh.new()
    helmet_mesh.radius = 0.3
    helmet_mesh.height = 0.58
    helmet.mesh = helmet_mesh
    helmet.position.y = 1.92
    helmet.material_override = armor
    visual_root.add_child(helmet)

    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color(0.62, 0.46, 0.19)
    gold.metallic = 0.8
    var crest := MeshInstance3D.new()
    var crest_mesh := BoxMesh.new()
    crest_mesh.size = Vector3(0.09, 0.38, 0.1)
    crest.mesh = crest_mesh
    crest.position = Vector3(0, 2.27, 0)
    crest.material_override = gold
    visual_root.add_child(crest)

    var legs := MeshInstance3D.new()
    var legs_mesh := BoxMesh.new()
    legs_mesh.size = Vector3(0.68, 0.72, 0.42)
    legs.mesh = legs_mesh
    legs.position.y = 0.38
    legs.material_override = armor
    visual_root.add_child(legs)

    _add_simple_weapon()

func _add_simple_weapon() -> void:
    sword = Node3D.new()
    sword.position = Vector3(0.58, 0.95, -0.08)
    visual_root.add_child(sword)
    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color(0.62, 0.46, 0.19)
    gold.metallic = 0.8
    var blade := MeshInstance3D.new()
    var blade_mesh := BoxMesh.new()
    blade_mesh.size = Vector3(0.09, 1.0, 0.045)
    blade.mesh = blade_mesh
    blade.position.y = 0.62
    var steel := StandardMaterial3D.new()
    steel.albedo_color = Color(0.72, 0.78, 0.86)
    steel.metallic = 0.95
    steel.roughness = 0.22
    blade.material_override = steel
    sword.add_child(blade)
    var guard := MeshInstance3D.new()
    var guard_mesh := BoxMesh.new()
    guard_mesh.size = Vector3(0.34, 0.07, 0.1)
    guard.mesh = guard_mesh
    guard.position.y = 0.15
    guard.material_override = gold
    sword.add_child(guard)

func _make_camera() -> void:
    var pivot := Node3D.new()
    pivot.position.y = 2.3
    add_child(pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.0, 6.5)
    camera.current = true
    pivot.add_child(camera)
    camera.look_at_from_position(camera.position, Vector3(0, -1.0, -6.0), Vector3.UP)

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    magic_timer = maxf(0.0, magic_timer - delta)
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0, input_dir.y)
    direction = global_transform.basis * direction
    direction.y = 0
    direction = direction.normalized()
    velocity.x = direction.x * MOVE_SPEED
    velocity.z = direction.z * MOVE_SPEED
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = 0.0
    if direction.length() > 0.1:
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 10.0 * delta)
    move_and_slide()

    if visual_root != null:
        var moving := Vector2(velocity.x, velocity.z).length() > 0.3
        var t := float(Time.get_ticks_msec()) * 0.001
        visual_root.position.y = sin(t * 10.0) * 0.025 if moving else sin(t * 1.8) * 0.008
        visual_root.rotation.z = lerpf(visual_root.rotation.z, -direction.x * 0.045 if moving else 0.0, delta * 6.0)

    if Input.is_action_just_pressed("attack"):
        attack()
    if Input.is_action_just_pressed("magic"):
        cast_magic()
    if Input.is_action_just_pressed("interact"):
        status_changed.emit("The ruins whisper of an ancient bloodline.")

func attack() -> void:
    if attack_timer > 0.0:
        return
    attack_timer = 0.65
    status_changed.emit("LONGSWORD STRIKE")
    if sword != null:
        var tween := create_tween()
        sword.rotation.z = 0.0
        tween.tween_property(sword, "rotation:z", -1.25, 0.12)
        tween.tween_property(sword, "rotation:z", 0.0, 0.2)
    for enemy in get_tree().get_nodes_in_group("enemies"):
        if is_instance_valid(enemy):
            var offset: Vector3 = enemy.global_position - global_position
            if offset.length() < 3.0 and (-global_transform.basis.z).dot(offset.normalized()) > 0.0:
                enemy.take_damage(ATTACK_DAMAGE)

func cast_magic() -> void:
    if magic_timer > 0.0:
        status_changed.emit("RARE MAGIC IS RECHARGING")
        return
    magic_timer = 18.0
    status_changed.emit("VOID PULSE — RARE MAGIC")
    for enemy in get_tree().get_nodes_in_group("enemies"):
        if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) < 6.5:
            enemy.take_damage(80)
    var flash := OmniLight3D.new()
    flash.light_color = Color(0.8, 0.025, 0.09)
    flash.light_energy = 5.0
    flash.omni_range = 7.0
    flash.position = Vector3(0, 1.0, 0)
    add_child(flash)
    var tween := create_tween()
    tween.tween_property(flash, "light_energy", 0.0, 0.5)
    tween.tween_callback(flash.queue_free)

func take_damage(amount: int) -> void:
    health = maxi(0, health - amount)
    health_changed.emit(health)
    if health == 0:
        status_changed.emit("YOU HAVE FALLEN — RESTART THE REALM")
        set_physics_process(false)
