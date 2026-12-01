@tool
extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const IMG_HEIGHT = 400.0

@export_custom(PROPERTY_HINT_LINK, "suffix:px") var size: Vector2 = Vector2(40, 80):
	get:
		return size
	set(value):
		size = value
		if is_node_ready():
			_update_size()

@export_custom(PROPERTY_HINT_LINK, "suffix:px") var gun_size: Vector2 = Vector2(80, 40):
	get:
		return gun_size
	set(value):
		gun_size = value
		if is_node_ready():
			_update_gun_size()

@export_custom(PROPERTY_HINT_LINK, "suffix:") var shoulder: Vector2 = Vector2(1, 0.5):
	get:
		return shoulder
	set(value):
		shoulder = value
		if is_node_ready():
			_update_shoulder()

@export_custom(PROPERTY_HINT_LINK, "suffix:") var hand: Vector2 = Vector2(1, 0.5):
	get:
		return hand
	set(value):
		hand = value
		if is_node_ready():
			_update_hand()

@export var shrink: bool = false:
	get:
		return shrink
	set(value):
		shrink = value
		if is_node_ready():
			if shrink:
				_shrink_collision_box()
			else:
				_expand_collision_box()

@onready var collision_shape: CollisionShape2D = $PlayerCollisionShape2D
@onready var sprite: Sprite2D = $PlayerSprite2D
@onready var foot_marker: Marker2D = $FootMarker2D
@onready var shoulder_marker: Marker2D = $ShoulderMarker2D
@onready var hand_marker: Marker2D = $ShoulderMarker2D/HandMarker2D
@onready var portal_gun = $ShoulderMarker2D/HandMarker2D/PortalGun

var shrunk_collision_box: bool = false


func _ready() -> void:
	_update_size()
	_update_shoulder()
	_update_hand()
	_update_gun_size()
	_update_gun_pos()

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	var mouse_pos = get_global_mouse_position()
	shoulder_marker.look_at(mouse_pos)
	if mouse_pos.x < shoulder_marker.global_position.x:
		_flip_player()
	else:
		_unflip_player()
	_update_gun_pos()

	move_and_slide()
	
	if portal_gun.check_blocked():
		portal_gun.visible = false
	else:
		portal_gun.visible = true
	
	if Input.is_action_just_pressed("left_fire"):
		portal_gun.fire(Color.BLUE)
	elif Input.is_action_just_pressed("right_fire"):
		portal_gun.fire(Color.ORANGE)

func _update_size():
	var img_scale = size.y/IMG_HEIGHT
	sprite.scale = Vector2(img_scale, img_scale)
	foot_marker.position.y = size.y/2
	
	_update_collision_size()
	_update_shoulder()
	_update_gun_pos()

func _update_shoulder():
	shoulder_marker.position = Vector2(-size.x/2+shoulder.x*size.x, -size.y/2+shoulder.y*size.y)
	_update_hand()
	_update_gun_pos()

func _update_hand():
	hand_marker.position = Vector2(hand.x*size.x, hand.y*size.y)
	_update_gun_pos()

func _update_gun_size():
	if is_instance_valid(portal_gun):
		portal_gun.size = gun_size
	_update_gun_pos()

func _update_collision_size():
	if collision_shape.shape is CapsuleShape2D:
		if shrunk_collision_box:
			collision_shape.shape.radius = size.x/2
			collision_shape.shape.height = size.x
			collision_shape.position.y = size.y/2-collision_shape.shape.height/2
		else:
			collision_shape.shape.radius = size.x/2
			collision_shape.shape.height = size.y
			collision_shape.position.y = 0
	elif collision_shape.shape is RectangleShape2D:
		if shrunk_collision_box:
			collision_shape.shape.size = Vector2(size.x, size.x)
			collision_shape.position.y = size.y/2-collision_shape.shape.size.y/2
		else:
			collision_shape.shape.size = size
			collision_shape.position.y = 0

func _flip_player():
	shoulder_marker.scale.y = -1
	sprite.flip_h = true

func _unflip_player():
	shoulder_marker.scale.y = 1
	sprite.flip_h = false

func _update_gun_pos():
	if is_instance_valid(portal_gun):
		portal_gun.position = portal_gun.grip_offset()

func _shrink_collision_box():
	shrunk_collision_box = true
	_update_collision_size()
	
func _expand_collision_box():
	shrunk_collision_box = false
	_update_collision_size()
