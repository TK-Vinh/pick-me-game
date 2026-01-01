extends Control

@onready var email_input = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/EmailInput
@onready var pass_input = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/PasswordInput
@onready var status_label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/StatusLabel

func _ready():
	status_label.text = ""

# --- NÚT ĐĂNG KÝ ---
func _on_register_button_pressed():
	var email = email_input.text.strip_edges()
	var password = pass_input.text.strip_edges()
	
	if password.length() < 8:
		status_label.text = "Password must be at least 8 chars."
		return

	status_label.text = "Creating account..."
	
	# Gọi Backend (Hàm này trong NetworkManager đã tự Login luôn rồi)
	var success = await NetworkManager.register_email_async(email, password)
	
	if success:
		status_label.text = "Success! Entering game..."
		await get_tree().create_timer(1.0).timeout
		# Đăng ký thành công thì vào game luôn
		get_tree().change_scene_to_file("res://scenes/lobby/Lobby.tscn")
	else:
		status_label.text = "Email already exists or invalid."

# --- NÚT QUAY LẠI LOGIN ---
func _on_back_to_login_button_pressed():
	get_tree().change_scene_to_file("res://scenes/ui/Login.tscn")
