class_name CopyTransform extends Node3D

@export var TRANSFORM_COPY_NODE: Node3D


func _process(delta: float) -> void:
	if TRANSFORM_COPY_NODE:
		set_global_transform(TRANSFORM_COPY_NODE.get_global_transform())
