class_name Sun
extends Node3D
## Mặt trời: quả cầu phát sáng, quầng sáng và nguồn sáng chính.

@export var size := 900.0

@onready var light: DirectionalLight3D = $Light
@onready var ball: MeshInstance3D = $Ball
@onready var corona: MeshInstance3D = $Corona


func _ready() -> void:
	ball.scale = Vector3.ONE * size
	(corona.mesh as QuadMesh).size = Vector2.ONE * size * 8.0


func place(at: Vector3, dir: Vector3) -> void:
	position = at
	light.global_basis = Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
