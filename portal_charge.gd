@tool
extends CharacterBody2D


const SPEED = 300.0
const IMG_HEIGHT = 200.0

@export var size: float = 10:
	get:
		return size
	set(value):
		size = abs(value)
		if is_node_ready():
			_update_size()

@export var color: Color = Color.WHITE:
	get:
		return color
	set(value):
		color = value
		if is_node_ready():
			_update_color()

@export var speed: float = 0

@export var direction: Vector2 = Vector2(0,0):
	get:
		return direction
	set(value):
		direction = value.normalized()


@onready var collision_box: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var visible_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

var collision_info: KinematicCollision2D = null

func _ready() -> void:
	_update_size()
	_update_color()
	visible_notifier.screen_exited.connect(_on_screen_exited)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return


	velocity = speed*direction
	
	collision_info = move_and_collide(velocity*delta)
	
	if collision_info:
		await get_tree().create_timer(0.04).timeout
		queue_free()

func _update_size():
	collision_box.shape.radius = size/4
	var img_scale = size/IMG_HEIGHT
	sprite.scale = Vector2(img_scale, img_scale)
	visible_notifier.rect = Rect2(-0.5*Vector2(size, size), Vector2(size, size))

func _update_color():
	sprite.self_modulate = color

func _is_valid_wall():
	pass

func _on_screen_exited():
	queue_free()
