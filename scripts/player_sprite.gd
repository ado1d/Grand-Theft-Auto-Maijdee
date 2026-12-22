extends Sprite3D

func _ready() -> void:
	if texture != null:
		return
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.8, 0.85, 0.9))
	var placeholder := ImageTexture.create_from_image(image)
	texture = placeholder
