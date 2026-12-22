extends CharacterBody3D
class_name EclipseWraith

const INQUISITOR_PATH := "res://assets/characters/hooded_inquisitor.glb"

var health := 100
var player: Node3D
var attack_cooldown := 0.0
var dead := false
var animation_player: AnimationPlayer
var visual_root: Node3D
var idle_animation := ""
var attack_animation := ""

func _ready() -> void:
    add_to_group("enemies")
    visual_root = Node3D.new()
    visual_root.name = "VisualRoot"
    add_child(visual_root)

    var loaded_model := false
    if ResourceLoader.exists(INQUISITOR_PATH):
        var model_scene := load(INQUISITOR_PATH) as PackedScene
        if model_scene != null:
            var model := model_scene.instantiate() as Node3D
            if model != null:
                model.name = "InquisitorModel"
                visual_root.add_child(model)
                animation_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
                if animation_player != null:
                    for animation_name in animation_player.get_animation_list():
                        var lower_name := String(animation_name).to_lower()
                        if idle_animation.is_empty() and lower_name.contains("idle"):
                            idle_animation = String(animation_name)
                        if attack_animation.is_empty() and (lower_name.contains("attack") or lower_name.contains("slash") or lower_name.contains("neck")):
                            attack_animation = String(animation_name)
                    if not idle_animation.is_empty():
                        animation_player.play(idle_animation)
                loaded_model = true

    if not loaded_model:
        _build_fallback_wraith()

    var collider := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.9
    collider.shape = shape
    collider.position.y = 0.95
    add_child(collider)
    player = get_tree().get_first_node_in_group("player")

func _build_fallback_wraith() -> void:
    var shell := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.48
    mesh.height = 1.9
    shell.mesh = mesh
    shell.position.y = 0.95
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.07, 0.045, 0.085)
    material.emission_enabled = true
    material.emission = Color(0.18, 0.012, 0.045)
    shell.material_override = material
    visual_root.add_child(shell)

    var eyes := MeshInstance3D.new()
    var eye_mesh := BoxMesh.new()
    eye_mesh.size = Vector3(0.28, 0.055, 0.035)
    eyes.mesh = eye_mesh
    eyes.position = Vector3(0, 1.45, -0.44)
    var eye_mat := StandardMaterial3D.new()
    eye_mat.albedo_color = Color(0.9, 0.015, 0.035)
    eye_mat.emission_enabled = true
    eye_mat.emission = Color(0.9, 0.01, 0.025)
    eyes.material_override = eye_mat
    visual_root.add_child(eyes)

func _physics_process(delta: float) -> void:
    if dead:
        return
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player")
        return
    var offset := player.global_position - global_position
    if offset.length() > 1.7:
        var direction := offset.normalized()
        velocity.x = direction.x * 1.8
        velocity.z = direction.z * 1.8
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
        if attack_cooldown == 0.0:
            attack_cooldown = 1.7
            if animation_player != null and not attack_animation.is_empty():
                animation_player.play(attack_animation)
            player.take_damage(8)
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = 0.0
    move_and_slide()

func take_damage(amount: int) -> void:
    if dead:
        return
    health -= amount
    if health <= 0:
        dead = true
        var tween := create_tween()
        tween.tween_property(self, "scale", Vector3.ZERO, 0.3)
        tween.tween_callback(queue_free)
