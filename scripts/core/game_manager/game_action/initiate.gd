extends Node


@onready var dealing = %Dealing

func _ready() -> void:
	print(dealing.dealing())
