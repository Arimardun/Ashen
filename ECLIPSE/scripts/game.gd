extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const TORCH_PATH := "res://assets/props/wall_torch.glb"
const FIREPLACE_PATH := "res://assets/props/stone_fireplace.glb"
const FORT_PATH := "res://assets/environment/modular_fort_01/fort.gltf"

var player: EclipsePlayer
var health_label: Label
var status_label: Label

func _ready() -> void:
    _build_environment()
    _build_arena()
    _spawn_player()
    _spawn_enemies()
    _build_hud()

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.012, 0.018, 0.045)
    sky_material.sky_horizon_color = Color(0.12, 0.065, 0.085)
    sky_material.ground_bottom_color = Color(0.012, 0.012, 0.02)
    sky_material.ground_horizon_color = Color(0.06, 0.035, 0.045)
    sky.sky_material = sky_material
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.25, 0.28, 0.38)
    env.ambient_light_energy = 0.38
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = 1.0
    env.tonemap_white = 5.0
    env.fog_enabled = true
    env.fog_light_color = Color(0.19, 0.16, 0.19)
    env.fog_density = 0.009
    env.fog_sun_scatter = 0.08
    env.glow_enabled = true
    env.glow_intensity = 0.45
    env.glow_strength = 0.65
    env.glow_bloom = 0.06
    env.glow_hdr_threshold = 1.3
    env.adjustment_enabled = true
    env.adjustment_contrast = 1.12
    env.adjustment_saturation = 0.76
    world.environment = env
    add_child(world)

    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-48, -32, 0)
    moon.light_color = Color(0.55, 0.58, 0.72)
    moon.light_energy = 0.85
    moon.shadow_enabled = true
    moon.directional_shadow_max_distance = 42.0
    add_child(moon)

func _mat(color: Color, metallic := 0.0, roughness := 0.85) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = roughness
    return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, solid := true) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    mesh_instance.material_override = _mat(color)
    if solid:
        var body := StaticBody3D.new()
        body.add_child(mesh_instance)
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        collision.position = pos
        body.add_child(collision)
        parent.add_child(body)
    else:
        parent.add_child(mesh_instance)

func _add_imported_prop(path: String, pos: Vector3, scale_value: float, yaw_degrees: float) -> void:
    if not ResourceLoader.exists(path):
        return
    var packed := load(path) as PackedScene
    if packed == null:
        return
    var prop := packed.instantiate() as Node3D
    if prop == null:
        return
    prop.position = pos
    prop.scale = Vector3.ONE * scale_value
    prop.rotation_degrees.y = yaw_degrees
    add_child(prop)

func _build_arena() -> void:
    _box(self, Vector3(42, 1, 42), Vector3(0, -0.55, 0), Color(0.105, 0.105, 0.13))
    for x in [-18.0, 18.0]:
        _box(self, Vector3(1.2, 8, 42), Vector3(x, 3.5, 0), Color(0.13, 0.12, 0.16))
    for z in [-18.0, 18.0]:
        _box(self, Vector3(42, 8, 1.2), Vector3(0, 3.5, z), Color(0.13, 0.12, 0.16))
    for i in range(8):
        var x := -12.0 + float(i % 4) * 8.0
        var z := -11.0 + float(i / 4) * 22.0
        _box(self, Vector3(1.8, 5.5, 1.8), Vector3(x, 2.2, z), Color(0.19, 0.18, 0.21))
        _box(self, Vector3(2.6, 0.45, 2.6), Vector3(x, 5.15, z), Color(0.28, 0.24, 0.22))

    var altar := Node3D.new()
    altar.position = Vector3(0, 0, -11)
    altar.add_to_group("altar")
    add_child(altar)
    _box(altar, Vector3(2.4, 1.1, 2.4), Vector3(0, 0.55, 0), Color(0.22, 0.19, 0.22))
    var crystal := MeshInstance3D.new()
    var crystal_mesh := PrismMesh.new()
    crystal_mesh.size = Vector3(0.85, 2.1, 0.85)
    crystal.mesh = crystal_mesh
    crystal.position.y = 2.0
    crystal.material_override = _mat(Color(0.28, 0.035, 0.09), 0.35, 0.22)
    altar.add_child(crystal)
    var glow := OmniLight3D.new()
    glow.position.y = 2.1
    glow.light_color = Color(0.75, 0.025, 0.08)
    glow.light_energy = 2.0
    glow.omni_range = 8.0
    altar.add_child(glow)

    # Imported, licensed props break up the greybox walls and give the ruins a lived-in scale.
    _add_imported_prop(TORCH_PATH, Vector3(-16.8, 2.0, -8.0), 1.0, 90.0)
    _add_imported_prop(TORCH_PATH, Vector3(16.8, 2.0, -8.0), 1.0, -90.0)
    _add_imported_prop(TORCH_PATH, Vector3(-16.8, 2.0, 8.0), 1.0, 90.0)
    _add_imported_prop(TORCH_PATH, Vector3(16.8, 2.0, 8.0), 1.0, -90.0)
    _add_imported_prop(FIREPLACE_PATH, Vector3(-12.5, 0.0, -14.0), 0.85, 0.0)
    _add_imported_prop(FORT_PATH, Vector3(0.0, -0.1, -32.0), 0.5, 180.0)

    for pos in [Vector3(-16.0, 3.0, -8.0), Vector3(16.0, 3.0, -8.0), Vector3(-16.0, 3.0, 8.0), Vector3(16.0, 3.0, 8.0)]:
        var torch_light := OmniLight3D.new()
        torch_light.position = pos
        torch_light.light_color = Color(0.82, 0.34, 0.15)
        torch_light.light_energy = 1.2
        torch_light.omni_range = 7.0
        add_child(torch_light)

func _spawn_player() -> void:
    player = PLAYER_SCRIPT.new()
    player.position = Vector3(0, 0.1, 7)
    player.health_changed.connect(_on_health_changed)
    player.status_changed.connect(_on_status_changed)
    add_child(player)

func _spawn_enemies() -> void:
    for pos in [Vector3(-7, 0.1, -3), Vector3(7, 0.1, -5), Vector3(0, 0.1, -14)]:
        var enemy: EclipseWraith = ENEMY_SCRIPT.new()
        enemy.position = pos
        add_child(enemy)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(root)

    health_label = Label.new()
    health_label.text = "VITALITY  100"
    health_label.position = Vector2(28, 24)
    health_label.add_theme_font_size_override("font_size", 25)
    health_label.add_theme_color_override("font_color", Color(0.9, 0.82, 0.75))
    root.add_child(health_label)

    var title := Label.new()
    title.text = "E C L I P S E"
    title.position = Vector2(0, 24)
    title.anchor_left = 0.5
    title.anchor_right = 0.5
    title.offset_left = -110
    title.offset_right = 110
    title.add_theme_font_size_override("font_size", 27)
    title.add_theme_color_override("font_color", Color(0.78, 0.72, 0.63))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(title)

    status_label = Label.new()
    status_label.text = "THE RUINS ARE SILENT"
    status_label.position = Vector2(0, 76)
    status_label.anchor_left = 0.5
    status_label.anchor_right = 0.5
    status_label.offset_left = -220
    status_label.offset_right = 220
    status_label.add_theme_font_size_override("font_size", 18)
    status_label.add_theme_color_override("font_color", Color(0.82, 0.65, 0.62))
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(status_label)

    _add_hold_button(root, "▲", Vector2(105, 500), "move_forward")
    _add_hold_button(root, "▼", Vector2(105, 620), "move_back")
    _add_hold_button(root, "◀", Vector2(45, 560), "move_left")
    _add_hold_button(root, "▶", Vector2(165, 560), "move_right")
    _add_action_button(root, "ATTACK", Vector2(1080, 555), "attack")
    _add_action_button(root, "VOID", Vector2(960, 610), "magic")
    _add_action_button(root, "USE", Vector2(960, 500), "interact")

func _add_hold_button(root: Control, caption: String, pos: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = Vector2(88, 78)
    button.add_theme_font_size_override("font_size", 27)
    button.modulate = Color(0.8, 0.82, 0.9, 0.82)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    root.add_child(button)

func _add_action_button(root: Control, caption: String, pos: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = Vector2(112, 72)
    button.add_theme_font_size_override("font_size", 19)
    button.modulate = Color(0.82, 0.72, 0.72, 0.88)
    button.pressed.connect(_trigger_action.bind(action))
    root.add_child(button)

func _trigger_action(action: String) -> void:
    if not is_instance_valid(player):
        return
    match action:
        "attack":
            player.attack()
        "magic":
            player.cast_magic()
        "interact":
            player.status_changed.emit("The ruins whisper of an ancient bloodline.")

func _on_health_changed(value: int) -> void:
    if is_instance_valid(health_label):
        health_label.text = "VITALITY  %03d" % value

func _on_status_changed(message: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = message
