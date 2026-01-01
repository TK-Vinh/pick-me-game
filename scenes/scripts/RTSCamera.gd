extends Camera2D

# Cấu hình Zoom
var zoom_target = Vector2(1, 1)
var zoom_speed = 5.0

func _input(event):
	# Kéo chuột phải để di chuyển Map
	if event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			position -= event.relative / zoom # Di chuyển ngược chiều chuột

	# Lăn chuột để Zoom
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_target += Vector2(0.1, 0.1)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_target -= Vector2(0.1, 0.1)
			
		# Giới hạn Zoom (Min 0.5, Max 2.0)
		zoom_target = zoom_target.clamp(Vector2(0.5, 0.5), Vector2(2.0, 2.0))

func _process(delta):
	# Làm mượt hiệu ứng Zoom
	zoom = zoom.lerp(zoom_target, zoom_speed * delta)
