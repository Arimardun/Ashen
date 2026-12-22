extends CharacterBody3D
class_name EclipseWraith

var health := 100
var player: Node3D
var attack_cooldown := 0.0
var dead := false

func _ready() -> void:
    add_to_group("enemies")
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
    add_child(shell)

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
    add_child(eyes)

    var collider := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.9
    collider.shape = shape
    collider.position.y = 0.95
    add_child(collider)
    player = get_tree().get_first_node_in_group("player")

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
