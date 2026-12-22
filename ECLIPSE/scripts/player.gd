extends CharacterBody3D
class_name EclipsePlayer

signal health_changed(value: int)
signal status_changed(message: String)

const WALK_SPEED := 4.2
const RUN_SPEED := 6.4
const ATTACK_DAMAGE := 35
const KNIGHT_PATH := "res://assets/characters/royal_knight.glb"
const SWORD_PATH := "res://assets/weapons/realistic_longsword.glb"
const WALK_RUN_SOURCE := "res://assets/characters/knight_motion_source.glb"
const COMBAT_SOURCE := "res://assets/characters/hooded_inquisitor.glb"

var health := 100
var attack_timer := 0.0
var attack_action_time := 0.0
var magic_timer := 0.0
var sword: Node3D
var visual_root: Node3D
var imported_knight := false
var animation_player: AnimationPlayer
var idle_animation := ""
var walk_animation := ""
var run_animation := ""
var attack_animation := ""
var active_animation := ""
var attack_active := false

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
        "interact": [KEY_E],
        "sprint": [KEY_SHIFT]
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
                _setup_knight_animations(knight)
                _add_realistic_weapon()
                return

    _build_fallback_knight()

func _setup_knight_animations(knight: Node3D) -> void:
    animation_player = knight.find_child("AnimationPlayer", true, false) as AnimationPlayer
    if animation_player == null:
        animation_player = AnimationPlayer.new()
        animation_player.name = "AnimationPlayer"
        knight.add_child(animation_player)

    # Both CC0 sources use the same 24-joint Mixamo-style rig signature as the
    # plate knight. Copy their animation libraries onto the hero's skeleton.
    _copy_animation_source(WALK_RUN_SOURCE, "locomotion")
    _copy_animation_source(COMBAT_SOURCE, "combat")

    idle_animation = _find_animation(["idle"])
    walk_animation = _find_animation(["walk"])
    run_animation = _find_animation(["run"])
    attack_animation = _find_animation(["attack", "slash", "neck"])

    if not idle_animation.is_empty():
        _play_animation(idle_animation, 0.2)
    print("ECLIPSE hero clips: ", animation_player.get_animation_list(), " | idle=", idle_animation, " walk=", walk_animation, " run=", run_animation, " attack=", attack_animation)

func _copy_animation_source(path: String, library_name: String) -> void:
    if not ResourceLoader.exists(path):
        push_warning("Animation source missing: " + path)
        return
    var packed := load(path) as PackedScene
    if packed == null:
        return
    var source_root := packed.instantiate()
    var source_player := source_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
    if source_player == null:
        source_root.free()
        push_warning("No AnimationPlayer found in " + path)
        return

    var library := AnimationLibrary.new()
    for clip_name in source_player.get_animation_list():
        var clip := source_player.get_animation(clip_name)
        if clip != null:
            library.add_animation(String(clip_name), clip.duplicate(true))
    if library.get_animation_list().size() > 0:
        if animation_player.has_animation_library(library_name):
            animation_player.remove_animation_library(library_name)
        animation_player.add_animation_library(library_name, library)
        animation_player.root_node = source_player.root_node
    source_root.free()

func _find_animation(words: Array[String]) -> String:
    if animation_player == null:
        return ""
    for clip_name in animation_player.get_animation_list():
        var lower := String(clip_name).to_lower()
        for word in words:
            if lower.contains(word):
                return String(clip_name)
    return ""

func _play_animation(clip_name: String, blend := 0.16) -> void:
    if animation_player == null or clip_name.is_empty() or not animation_player.has_animation(clip_name):
        return
    if active_animation == clip_name and animation_player.is_playing():
        return
    active_animation = clip_name
    animation_player.play(clip_name, blend)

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
    if attack_active:
        attack_action_time -= delta
        if attack_action_time <= 0.0:
            attack_active = false

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0, input_dir.y)
    direction = global_transform.basis * direction
    direction.y = 0
    direction = direction.normalized()
    var sprinting := Input.is_action_pressed("sprint") and direction.length() > 0.1
    var move_speed := RUN_SPEED if sprinting else WALK_SPEED
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = 0.0
    if direction.length() > 0.1:
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 10.0 * delta)
    move_and_slide()

    if not attack_active:
        var moving := Vector2(velocity.x, velocity.z).length() > 0.3
        if moving:
            _play_animation(run_animation if sprinting else walk_animation)
        else:
            _play_animation(idle_animation)

    if Input.is_action_just_pressed("attack"):
        attack()
    if Input.is_action_just_pressed("magic"):
        cast_magic()
    if Input.is_action_just_pressed("interact"):
        status_changed.emit("The ruins whisper of an ancient bloodline.")

func attack() -> void:
    if attack_timer > 0.0:
        return
    attack_timer = 0.72
    attack_active = true
    attack_action_time = 1.15
    status_changed.emit("LONGSWORD STRIKE")
    if not attack_animation.is_empty():
        _play_animation(attack_animation, 0.08)
    if sword != null:
        var tween := create_tween()
        sword.rotation = Vector3.ZERO
        tween.tween_property(sword, "rotation:z", -1.45, 0.18)
        tween.tween_property(sword, "rotation:z", 0.0, 0.3)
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
