extends Control

@onready var email_input = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/EmailInput
@onready var pass_input = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/PasswordInput
@onready var status_label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/StatusLabel

func _ready():
	status_label.text = ""

# --- NÚT ĐĂNG NHẬP ---
func _on_login_button_pressed():
	var email = email_input.text.strip_edges()
	var password = pass_input.text.strip_edges()
	
	if email == "" or password == "":
		status_label.text = "Please enter email and password."
		return

	status_label.text = "Logging in..."
	
	# Gọi Backend
	var success = await NetworkManager.login_email_async(email, password)
	
	if success:
		print("Chuyển sang Lobby...")
		get_tree().change_scene_to_file("res://scenes/lobby/Lobby.tscn")
	else:
		status_label.text = "Login failed! Check credentials."

# --- NÚT CHUYỂN SANG REGISTER ---
func _on_go_to_register_button_pressed():
	# Chuyển sang scene đăng ký
	get_tree().change_scene_to_file("res://scenes/ui/Register.tscn")
