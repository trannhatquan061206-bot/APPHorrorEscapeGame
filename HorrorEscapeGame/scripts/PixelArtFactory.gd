class_name PixelArtFactory

static func create_player_texture() -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var hair := Color(0.12, 0.1, 0.16)
	var skin := Color(0.88, 0.74, 0.65)
	var coat := Color(0.24, 0.30, 0.42)
	var pants := Color(0.14, 0.15, 0.20)
	var eye := Color(0.08, 0.08, 0.12)

	# Head & hair
	for x in range(5, 11):
		for y in range(2, 5):
			img.set_pixel(x, y, hair)
	for x in range(5, 11):
		for y in range(5, 8):
			img.set_pixel(x, y, skin)
	img.set_pixel(6, 6, eye)
	img.set_pixel(9, 6, eye)

	# Coat
	for x in range(4, 12):
		for y in range(8, 13):
			img.set_pixel(x, y, coat)
	# Flashlight in hand
	img.set_pixel(12, 10, Color(0.75, 0.78, 0.82))
	img.set_pixel(13, 10, Color(1.0, 0.92, 0.55))

	# Legs
	for y in range(13, 16):
		img.set_pixel(6, y, pants)
		img.set_pixel(7, y, pants)
		img.set_pixel(8, y, pants)
		img.set_pixel(9, y, pants)

	return ImageTexture.create_from_image(img)

static func create_floor_texture() -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var base := Color(0.18, 0.13, 0.10)
	var plank := Color(0.22, 0.16, 0.12)
	var seam := Color(0.11, 0.08, 0.06)
	img.fill(base)
	for x in range(16):
		for y in range(16):
			if y == 0 or y == 8:
				img.set_pixel(x, y, seam)
			elif (x + y * 3) % 7 == 0:
				img.set_pixel(x, y, plank)
	img.set_pixel(3, 4, seam)
	img.set_pixel(11, 12, seam)
	return ImageTexture.create_from_image(img)

static func create_wall_texture() -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var brick := Color(0.24, 0.24, 0.28)
	var mortar := Color(0.13, 0.13, 0.16)
	var moss := Color(0.15, 0.22, 0.16)
	img.fill(brick)
	for x in range(16):
		img.set_pixel(x, 0, mortar)
		img.set_pixel(x, 8, mortar)
	for y in range(0, 8):
		img.set_pixel(8, y, mortar)
	for y in range(8, 16):
		img.set_pixel(0, y, mortar)
	img.set_pixel(2, 3, moss)
	img.set_pixel(3, 4, moss)
	img.set_pixel(12, 11, moss)
	return ImageTexture.create_from_image(img)

static func create_diary_texture() -> ImageTexture:
	var img := Image.create(14, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cover := Color(0.45, 0.12, 0.14)
	var page := Color(0.86, 0.82, 0.72)
	for x in range(2, 12):
		for y in range(2, 12):
			img.set_pixel(x, y, cover)
	for x in range(4, 11):
		for y in range(3, 11):
			img.set_pixel(x, y, page)
	img.set_pixel(5, 5, Color(0.2, 0.2, 0.2))
	img.set_pixel(6, 5, Color(0.2, 0.2, 0.2))
	img.set_pixel(8, 5, Color(0.2, 0.2, 0.2))
	img.set_pixel(5, 7, Color(0.6, 0.1, 0.1))
	img.set_pixel(6, 7, Color(0.6, 0.1, 0.1))
	img.set_pixel(7, 7, Color(0.6, 0.1, 0.1))
	return ImageTexture.create_from_image(img)

static func create_painting_texture() -> ImageTexture:
	var img := Image.create(20, 16, false, Image.FORMAT_RGBA8)
	var frame := Color(0.42, 0.28, 0.14)
	var canvas := Color(0.16, 0.15, 0.20)
	var ghost := Color(0.75, 0.74, 0.78)
	img.fill(frame)
	for x in range(2, 18):
		for y in range(2, 14):
			img.set_pixel(x, y, canvas)
	# Silhouette figure without eyes
	for x in range(8, 12):
		for y in range(4, 8):
			img.set_pixel(x, y, ghost)
	for x in range(7, 13):
		for y in range(8, 13):
			img.set_pixel(x, y, Color(0.45, 0.10, 0.12))
	img.set_pixel(9, 5, Color(0.05, 0.05, 0.08))
	img.set_pixel(11, 5, Color(0.05, 0.05, 0.08))
	return ImageTexture.create_from_image(img)

static func create_safe_texture() -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var metal := Color(0.28, 0.32, 0.36)
	var border := Color(0.14, 0.16, 0.20)
	var dial := Color(0.72, 0.75, 0.78)
	img.fill(metal)
	for i in range(16):
		img.set_pixel(i, 0, border)
		img.set_pixel(i, 15, border)
		img.set_pixel(0, i, border)
		img.set_pixel(15, i, border)
	for x in range(5, 9):
		for y in range(6, 10):
			img.set_pixel(x, y, dial)
	img.set_pixel(11, 5, Color(0.8, 0.15, 0.15))
	return ImageTexture.create_from_image(img)

static func create_door_texture() -> ImageTexture:
	var img := Image.create(20, 24, false, Image.FORMAT_RGBA8)
	var wood := Color(0.32, 0.18, 0.10)
	var frame := Color(0.18, 0.10, 0.06)
	var lock := Color(0.85, 0.72, 0.25)
	img.fill(wood)
	for x in range(20):
		img.set_pixel(x, 0, frame)
		img.set_pixel(x, 1, frame)
	for y in range(24):
		img.set_pixel(0, y, frame)
		img.set_pixel(1, y, frame)
		img.set_pixel(18, y, frame)
		img.set_pixel(19, y, frame)
	img.set_pixel(15, 12, lock)
	img.set_pixel(16, 12, lock)
	img.set_pixel(15, 13, lock)
	return ImageTexture.create_from_image(img)

static func create_radial_light_texture(size_px: int = 128) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = size_px
	tex.height = size_px
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex
