extends Node

func _on_body_entered(body):
	if body is Crate:
		get_tree().reload_current_scene()
