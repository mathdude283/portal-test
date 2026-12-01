@tool
extends StaticBody2D

@export var obstacle_points: PackedVector2Array:
	get:
		return obstacle_points
	set(value):
		obstacle_points = value
		if is_node_ready():
			_set_polygon()

@export var color: Color = Color.WHITE:
	get:
		return color
	set(value):
		color = value
		if is_node_ready():
			_set_color()

@onready var collision_polygon: CollisionPolygon2D = $CollisionPolygon2D
@onready var visual_polygon: Polygon2D = $Polygon2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_set_polygon()
	_set_color()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _set_polygon():
	collision_polygon.polygon = obstacle_points
	visual_polygon.polygon = obstacle_points

func _set_color():
	visual_polygon.color = color
