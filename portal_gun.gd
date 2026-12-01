@tool
extends Node2D

const IMG_HEIGHT = 200.0
const portal_charge = preload("res://portal_charge.tscn")

@export_custom(PROPERTY_HINT_LINK, "suffix:px") var size: Vector2 = Vector2(80, 40):
	get:
		return size
	set(value):
		size = value
		if is_node_ready():
			_update_size()

@export_custom(PROPERTY_HINT_LINK, "suffix:") var beam_start: Vector2 = Vector2(0, 0.5):
	get:
		return beam_start
	set(value):
		beam_start = value
		if is_node_ready():
			_update_beam_start()

@export_custom(PROPERTY_HINT_LINK, "suffix:") var grip: Vector2 = Vector2(0, 0.5):
	get:
		return grip
	set(value):
		grip = value
		if is_node_ready():
			_update_grip()

@export var projectile_height_size_ratio: float = 0.5
@export var projectile_speed: float = 100.0

@onready var sprite: Sprite2D = $PortalGunSprite2D
@onready var beam_start_marker: Marker2D = $BeamStartMarker2D
@onready var grip_marker: Marker2D = $GripMarker2D
@onready var muzzle_marker: Marker2D = $MuzzleMarker2D
@onready var ray_cast: RayCast2D = $RayCast2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_update_size()
	_update_beam_start()
	_update_grip()
	

func _update_size():
	var img_scale = size.y/IMG_HEIGHT
	sprite.scale = Vector2(img_scale, img_scale)
	_update_beam_start()
	_update_grip()

func _update_beam_start():
	beam_start_marker.position = Vector2(-size.x/2+beam_start.x*size.x, -size.y/2+beam_start.y*size.y)
	muzzle_marker.position = Vector2(size.x/2, beam_start_marker.position.y)

func _update_grip():
	grip_marker.position = Vector2(-size.x/2+grip.x*size.x, -size.y/2+grip.y*size.y)

func grip_offset():
	return -grip_marker.position

func check_blocked():
	ray_cast.position = beam_start_marker.position
	ray_cast.target_position = muzzle_marker.position - beam_start_marker.position
	ray_cast.force_raycast_update()
	var collision_point = null
	if ray_cast.is_colliding():
		collision_point = ray_cast.get_collision_point()
	return collision_point

func fire(color: Color):
	var charge = portal_charge.instantiate()
	charge.color = color
	charge.size = size.y*projectile_height_size_ratio
	charge.speed = projectile_speed
	charge.direction = global_transform.x
	var coll_point = check_blocked()
	if coll_point:
		charge.position = coll_point
	else:
		charge.position = muzzle_marker.global_position
	get_tree().current_scene.add_child(charge)
