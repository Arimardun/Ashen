extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const TORCH_PATH := "res://assets/props/wall_torch.glb"
const FIREPLACE_PATH := "res://assets/props/stone_fireplace.glb"
const FORT_PATH := "res://assets/environment/modular_fort_01/fort.gltf"
const CASTLE_DIFFUSE := "res://assets/textures/castle_wall/castle_wall_diff.jpg"
const CASTLE_NORMAL := "res://assets/textures/castle_wall/castle_wall_nor_gl.jpg"
const CASTLE_ROUGH := "res://assets/textures/castle_wall/castle_wall_rough.jpg"
const GROUND_DIFFUSE := "res://assets/textures/ground/rock_ground_diff.jpg"
const GROUND_NORMAL := "res://assets/textures/ground/rock_ground_nor_gl.jpg"
const GROUND_ROUGH := "res://assets/textures/ground/rock_ground_rough.jpg"

var player: EclipsePlayer
var health_label: Label
var status_label: Label
var stone_material: StandardMaterial3D
var ground_material: StandardMaterial3D
var bark_material: StandardMaterial3D
var rubble_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
    _build_materials()
    _build_environment()
    _build_arena()
    _spawn_player()
    _spawn_enemies()
    _build_hud()

func _build_materials() -> void:
    stone_material = _mat(Color(0.62, 0.61, 0.59), 0.0, 0.94)
    if ResourceLoader.exists(CASTLE_DIFFUSE):
        stone_material.albedo_texture = load(CASTLE_DIFFUSE)
        stone_material.uv1_scale = Vector3(2.8, 2.8, 2.8)
    if ResourceLoader.exists(CASTLE_NORMAL):
        stone_material.normal_enabled = true
        stone_material.normal_texture = load(CASTLE_NORMAL)
    if ResourceLoader.exists(CASTLE_ROUGH):
        stone_material.roughness_texture = load(CASTLE_ROUGH)
    ground_material = _mat(Color(0.62, 0.60, 0.57), 0.0, 1.0)
    if ResourceLoader.exists(GROUND_DIFFUSE):
        ground_material.albedo_texture = load(GROUND_DIFFUSE)
        ground_material.uv1_scale = Vector3(5.5, 5.5, 5.5)
    if ResourceLoader.exists(GROUND_NORMAL):
        ground_material.normal_enabled = true
        ground_material.normal_texture = load(GROUND_NORMAL)
    if ResourceLoader.exists(GROUND_ROUGH):
        ground_material.roughness_texture = load(GROUND_ROUGH)
    bark_material = _mat(Color(0.17, 0.14, 0.13), 0.0, 1.0)
    for tint in [Color(0.31, 0.30, 0.30), Color(0.23, 0.23, 0.25), Color(0.38, 0.34, 0.31)]:
        rubble_materials.append(_mat(tint, 0.0, 0.96))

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
    env.ambient_light_energy = 0.42
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = 0.95
    env.tonemap_white = 5.0
    env.fog_enabled = true
    env.fog_light_color = Color(0.19, 0.16, 0.19)
    env.fog_density = 0.006
    env.fog_sun_scatter = 0.08
    env.glow_enabled = true
    env.glow_intensity = 0.35
    env.glow_strength = 0.55
    env.glow_bloom = 0.035
    env.glow_hdr_threshold = 1.4
    env.adjustment_enabled = true
    env.adjustment_contrast = 1.10
    env.adjustment_saturation = 0.72
    world.environment = env
    add_child(world)

    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-48, -32, 0)
    moon.light_color = Color(0.55, 0.58, 0.72)
    moon.light_energy = 0.9
    moon.shadow_enabled = true
    moon.directional_shadow_max_distance = 30.0
    add_child(moon)

func _mat(color: Color, metallic := 0.0, roughness := 0.85) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = roughness
    return material

func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, material: Material, yaw := 0.0) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.position = pos
    instance.rotation.y = yaw
    instance.material_override = material
    parent.add_child(instance)
    return instance

func _add_solid_box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, yaw := 0.0) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    body.rotation.y = yaw
    var mesh := BoxMesh.new()
    mesh.size = size
    _add_mesh(body, mesh, Vector3.ZERO, material)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    parent.add_child(body)

func _build_terrain() -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var cells := 48
    var extent := 30.0
    for z in range(cells):
        for x in range(cells):
            var x0 := -extent + float(x) / cells * extent * 2.0
            var x1 := -extent + float(x + 1) / cells * extent * 2.0
            var z0 := -extent + float(z) / cells * extent * 2.0
            var z1 := -extent + float(z + 1) / cells * extent * 2.0
            var a := Vector3(x0, _terrain_height(x0, z0), z0)
            var b := Vector3(x1, _terrain_height(x1, z0), z0)
            var c := Vector3(x1, _terrain_height(x1, z1), z1)
            var d := Vector3(x0, _terrain_height(x0, z1), z1)
            st.set_uv(Vector2(float(x) / cells * 8.0, float(z) / cells * 8.0))
            st.add_vertex(a)
            st.set_uv(Vector2(float(x + 1) / cells * 8.0, float(z + 1) / cells * 8.0))
            st.add_vertex(c)
            st.set_uv(Vector2(float(x + 1) / cells * 8.0, float(z) / cells * 8.0))
            st.add_vertex(b)
            st.set_uv(Vector2(float(x) / cells * 8.0, float(z) / cells * 8.0))
            st.add_vertex(a)
            st.set_uv(Vector2(float(x) / cells * 8.0, float(z + 1) / cells * 8.0))
            st.add_vertex(d)
            st.set_uv(Vector2(float(x + 1) / cells * 8.0, float(z + 1) / cells * 8.0))
            st.add_vertex(c)
    st.generate_normals()
    var terrain_mesh := st.commit()
    terrain_mesh.surface_set_material(0, ground_material)
    var terrain_body := StaticBody3D.new()
    var terrain_instance := MeshInstance3D.new()
    terrain_instance.mesh = terrain_mesh
    terrain_body.add_child(terrain_instance)
    var terrain_collision := CollisionShape3D.new()
    terrain_collision.shape = terrain_mesh.create_trimesh_shape()
    terrain_body.add_child(terrain_collision)
    add_child(terrain_body)

func _terrain_height(x: float, z: float) -> float:
    var edge := maxf(absf(x), absf(z))
    var rise := maxf(0.0, edge - 17.0) * 0.045
    return sin(x * 0.31) * cos(z * 0.27) * 0.11 + sin((x + z) * 0.52) * 0.035 + rise

func _build_arena() -> void:
    _build_terrain()
    _build_castle_perimeter()
    _build_stone_path()
    _build_ruined_masonry()
    _build_dead_vegetation()

    var altar := Node3D.new()
    altar.position = Vector3(0, 0.1, -11)
    altar.add_to_group("altar")
    add_child(altar)
    _add_solid_box(altar, Vector3(2.8, 0.65, 2.8), Vector3(0, 0.35, 0), rubble_materials[1])
    _add_solid_box(altar, Vector3(2.25, 0.42, 2.25), Vector3(0, 0.88, 0), stone_material)
    var crystal := MeshInstance3D.new()
    var crystal_mesh := PrismMesh.new()
    crystal_mesh.size = Vector3(0.85, 2.1, 0.85)
    crystal.mesh = crystal_mesh
    crystal.position.y = 2.15
    crystal.material_override = _mat(Color(0.28, 0.035, 0.09), 0.35, 0.22)
    altar.add_child(crystal)
    var glow := OmniLight3D.new()
    glow.position.y = 2.1
    glow.light_color = Color(0.75, 0.025, 0.08)
    glow.light_energy = 1.5
    glow.omni_range = 6.5
    glow.shadow_enabled = false
    altar.add_child(glow)

    _add_imported_prop(TORCH_PATH, Vector3(-16.8, 2.2, -8.0), 1.0, 90.0)
    _add_imported_prop(TORCH_PATH, Vector3(16.8, 2.2, -8.0), 1.0, -90.0)
    _add_imported_prop(TORCH_PATH, Vector3(-16.8, 2.2, 8.0), 1.0, 90.0)
    _add_imported_prop(TORCH_PATH, Vector3(16.8, 2.2, 8.0), 1.0, -90.0)
    _add_imported_prop(FIREPLACE_PATH, Vector3(-12.5, 0.0, -14.0), 0.85, 0.0)
    _add_imported_prop(FORT_PATH, Vector3(0.0, -0.1, -34.0), 0.42, 180.0)

    for pos in [Vector3(-16.0, 3.0, -8.0), Vector3(16.0, 3.0, -8.0), Vector3(-16.0, 3.0, 8.0), Vector3(16.0, 3.0, 8.0)]:
        var torch_light := OmniLight3D.new()
        torch_light.position = pos
        torch_light.light_color = Color(0.82, 0.34, 0.15)
        torch_light.light_energy = 0.9
        torch_light.omni_range = 6.0
        torch_light.shadow_enabled = false
        add_child(torch_light)

func _build_castle_perimeter() -> void:
    # Heavy curtain walls, a broken rear section, towers, buttresses and crenellations.
    _wall_panel(Vector3(-11.2, 3.0, 18.0), Vector3(17.6, 6.0, 1.5))
    _wall_panel(Vector3(11.2, 3.0, 18.0), Vector3(17.6, 6.0, 1.5))
    _wall_panel(Vector3(0.0, 3.0, -18.0), Vector3(38.0, 6.0, 1.5))
    _wall_panel(Vector3(-18.0, 3.0, 0.0), Vector3(1.5, 6.0, 36.0))
    _wall_panel(Vector3(18.0, 3.0, 0.0), Vector3(1.5, 6.0, 36.0))

    _build_gate_arch(Vector3(0, 0, 18.0))
    for x in [-18.0, 18.0]:
        for z in [-18.0, 18.0]:
            _build_tower(Vector3(x, 0, z))
    for x in [-13.0, -6.0, 6.0, 13.0]:
        _build_buttress(Vector3(x, 0, 17.0))
        _build_buttress(Vector3(x, 0, -17.0))
    for z in [-12.0, -4.0, 4.0, 12.0]:
        _build_buttress(Vector3(-17.0, 0, z), true)
        _build_buttress(Vector3(17.0, 0, z), true)

    # A damaged breach on the far wall exposes broken stone courses and sky.
    for i in range(7):
        var rubble := BoxMesh.new()
        rubble.size = Vector3(1.0 + float(i % 3) * 0.25, 0.45, 0.9)
        var x := -3.5 + float(i) * 1.1
        _add_mesh(self, rubble, Vector3(x, 0.45 + float(i % 2) * 0.3, -18.2), rubble_materials[i % rubble_materials.size()], float(i) * 0.08)

func _wall_panel(center: Vector3, size: Vector3) -> void:
    _add_solid_box(self, size, center, stone_material)
    var horizontal := size.x > size.z
    var length := size.x if horizontal else size.z
    var count := int(length / 6.0)
    for i in range(count + 1):
        var offset := -length * 0.5 + float(i) * 6.0
        var buttress_pos := center + (Vector3(offset, -0.3, 0.0) if horizontal else Vector3(0.0, -0.3, offset))
        var buttress_size := Vector3(0.75, 6.6, 2.1) if horizontal else Vector3(2.1, 6.6, 0.75)
        _add_solid_box(self, buttress_size, buttress_pos, rubble_materials[1])
    for i in range(int(length / 2.0)):
        var offset := -length * 0.5 + 1.0 + float(i) * 2.0
        var merlon_pos := center + (Vector3(offset, size.y * 0.5 + 0.45, 0.0) if horizontal else Vector3(0.0, size.y * 0.5 + 0.45, offset))
        var merlon_size := Vector3(1.0, 0.9, 1.55) if horizontal else Vector3(1.55, 0.9, 1.0)
        _add_solid_box(self, merlon_size, merlon_pos, stone_material)

func _build_gate_arch(origin: Vector3) -> void:
    var pillar_material := rubble_materials[1]
    _add_solid_box(self, Vector3(1.15, 3.4, 2.1), origin + Vector3(-3.0, 1.7, 0), pillar_material)
    _add_solid_box(self, Vector3(1.15, 3.4, 2.1), origin + Vector3(3.0, 1.7, 0), pillar_material)
    for i in range(9):
        var angle := PI * float(i) / 8.0
        var block := BoxMesh.new()
        block.size = Vector3(0.92, 0.82, 2.0)
        var p := Vector3(cos(angle) * 3.0, 3.25 + sin(angle) * 3.0, 0.0)
        _add_solid_box(self, block.size, origin + p, stone_material, -angle + PI * 0.5)

func _build_tower(pos: Vector3) -> void:
    var body := StaticBody3D.new()
    body.position = pos + Vector3(0, 4.3, 0)
    var tower := CylinderMesh.new()
    tower.top_radius = 1.8
    tower.bottom_radius = 2.35
    tower.height = 8.6
    tower.radial_segments = 16
    _add_mesh(body, tower, Vector3.ZERO, stone_material)
    var collision := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = 2.15
    shape.height = 8.6
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    var cap := CylinderMesh.new()
    cap.top_radius = 2.05
    cap.bottom_radius = 2.05
    cap.height = 0.55
    cap.radial_segments = 16
    _add_mesh(self, cap, pos + Vector3(0, 8.85, 0), rubble_materials[1])
    for i in range(8):
        var a := TAU * float(i) / 8.0
        _add_solid_box(self, Vector3(0.72, 0.85, 0.72), pos + Vector3(cos(a) * 1.95, 9.35, sin(a) * 1.95), stone_material)

func _build_buttress(pos: Vector3, side := false) -> void:
    var base_size := Vector3(1.5, 4.8, 1.25) if not side else Vector3(1.25, 4.8, 1.5)
    _add_solid_box(self, base_size, pos + Vector3(0, 2.0, 0), rubble_materials[1])
    var cap_size := Vector3(1.9, 0.5, 1.65) if not side else Vector3(1.65, 0.5, 1.9)
    _add_solid_box(self, cap_size, pos + Vector3(0, 4.45, 0), stone_material)

func _build_stone_path() -> void:
    for i in range(18):
        var z := 10.0 - float(i) * 1.15
        var x := sin(float(i) * 0.72) * 0.32
        var slab := BoxMesh.new()
        slab.size = Vector3(2.5 + float(i % 3) * 0.25, 0.16, 0.92)
        _add_solid_box(self, slab.size, Vector3(x, _terrain_height(x, z) + 0.04, z), rubble_materials[i % rubble_materials.size()], float(i % 2) * 0.035)
    for i in range(16):
        var z := 9.0 - float(i) * 1.25
        for side in [-1.0, 1.0]:
            if (i + int(side)) % 3 == 0:
                continue
            var rock := SphereMesh.new()
            rock.radius = 0.3 + float(i % 3) * 0.08
            rock.height = 0.32 + float(i % 2) * 0.12
            _add_mesh(self, rock, Vector3(side * (2.0 + float(i % 2) * 0.45), _terrain_height(side * 2.0, z) + 0.1, z), rubble_materials[(i + 1) % rubble_materials.size()])

func _build_ruined_masonry() -> void:
    for i in range(34):
        var side := -1.0 if i % 2 == 0 else 1.0
        var x := side * (12.0 + float(i % 5) * 0.8)
        var z := -14.0 + float(i) * 0.82
        var h := 0.45 + float(i % 4) * 0.28
        var block := BoxMesh.new()
        block.size = Vector3(0.7 + float(i % 3) * 0.35, h, 0.65 + float(i % 2) * 0.25)
        _add_mesh(self, block, Vector3(x, _terrain_height(x, z) + h * 0.5, z), rubble_materials[i % rubble_materials.size()], float(i) * 0.21)
    for i in range(12):
        var x := -14.0 + float(i) * 2.5
        var z := -16.0 - float(i % 3) * 0.55
        var fallen := BoxMesh.new()
        fallen.size = Vector3(1.6, 0.45, 0.8)
        _add_mesh(self, fallen, Vector3(x, 0.3, z), rubble_materials[(i + 2) % rubble_materials.size()], float(i) * 0.19)

func _build_dead_vegetation() -> void:
    for i in range(20):
        var angle := float(i) * 2.399
        var radius := 11.0 + float(i % 5) * 2.2
        var x := cos(angle) * radius
        var z := sin(angle) * radius
        if absf(x) < 4.0 and z > -10.0 and z < 12.0:
            continue
        _make_dead_shrub(Vector3(x, _terrain_height(x, z), z), 0.75 + float(i % 4) * 0.16)
    for i in range(28):
        var x := -15.0 + float((i * 7) % 30)
        var z := -16.0 + float((i * 11) % 32)
        if absf(x) < 3.0 and z > -12.0 and z < 11.0:
            continue
        var rock := SphereMesh.new()
        rock.radius = 0.28 + float(i % 4) * 0.12
        rock.height = 0.22 + float(i % 3) * 0.12
        _add_mesh(self, rock, Vector3(x, _terrain_height(x, z) + 0.08, z), rubble_materials[i % rubble_materials.size()], float(i) * 0.7)

func _make_dead_shrub(pos: Vector3, scale_value: float) -> void:
    var shrub := Node3D.new()
    shrub.position = pos
    shrub.scale = Vector3.ONE * scale_value
    add_child(shrub)
    var trunk := CylinderMesh.new()
    trunk.top_radius = 0.045
    trunk.bottom_radius = 0.13
    trunk.height = 2.1
    trunk.radial_segments = 6
    _add_mesh(shrub, trunk, Vector3(0, 1.0, 0), bark_material)
    for i in range(5):
        var branch := CylinderMesh.new()
        branch.top_radius = 0.018
        branch.bottom_radius = 0.055
        branch.height = 0.95 + float(i % 2) * 0.35
        branch.radial_segments = 5
        var branch_node := MeshInstance3D.new()
        branch_node.mesh = branch
        branch_node.material_override = bark_material
        branch_node.position = Vector3(sin(float(i) * 2.1) * 0.24, 1.25 + float(i % 3) * 0.23, cos(float(i) * 2.1) * 0.24)
        branch_node.rotation_degrees = Vector3(0, float(i) * 72.0, 28.0 + float(i % 2) * 20.0)
        shrub.add_child(branch_node)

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

func _spawn_player() -> void:
    player = PLAYER_SCRIPT.new()
    player.position = Vector3(0, 0.25, 7)
    player.health_changed.connect(_on_health_changed)
    player.status_changed.connect(_on_status_changed)
    add_child(player)

func _spawn_enemies() -> void:
    for pos in [Vector3(-7, 0.25, -3), Vector3(7, 0.25, -5), Vector3(0, 0.25, -14)]:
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
    _add_hold_button(root, "RUN", Vector2(245, 560), "sprint")
    _add_action_button(root, "ATTACK", Vector2(1080, 555), "attack")
    _add_action_button(root, "VOID", Vector2(960, 610), "magic")
    _add_action_button(root, "USE", Vector2(960, 500), "interact")

func _add_hold_button(root: Control, caption: String, pos: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = Vector2(88, 78)
    button.add_theme_font_size_override("font_size", 27 if caption != "RUN" else 18)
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
