extends Node

# --- CẤU HÌNH SERVER ---
# Nếu chạy trên máy thật (VPS), hãy đổi 127.0.0.1 thành IP của VPS
const SERVER_KEY = "defaultkey"
const HOST = "127.0.0.1"
const PORT = 7350
const SCHEME = "http" # Dùng "https" nếu server có chứng chỉ SSL

# --- BIẾN TOÀN CỤC ---
var client : NakamaClient
var session : NakamaSession
var socket : NakamaSocket

func _ready():
	# 1. Khởi tạo Client
	# Kiểm tra xem plugin đã được load chưa để tránh crash
	if not Nakama:
		printerr("❌ Lỗi: Chưa bật Plugin Nakama trong Project Settings!")
		return
		
	client = Nakama.create_client(SERVER_KEY, HOST, PORT, SCHEME)
	
	# Thiết lập thời gian chờ (Timeout) là 10 giây
	client.timeout = 10
	print("🌐 NetworkManager đã sẵn sàng.")

# ---------------------------------------------------------
# CHỨC NĂNG 1: ĐĂNG NHẬP (LOGIN)
# ---------------------------------------------------------
func login_email_async(email: String, password: String) -> bool:
	# create = false (Chỉ đăng nhập, không tạo mới)
	var result = await client.authenticate_email_async(email, password, null, false)
	
	if result.is_exception():
		printerr("❌ Đăng nhập thất bại: ", result)
		return false
	
	# Lưu phiên làm việc
	session = result
	print("✅ Đăng nhập thành công! User ID: ", session.user_id)
	
	# Sau khi đăng nhập xong thì kết nối Socket luôn
	await _connect_socket_async()
	return true

# ---------------------------------------------------------
# CHỨC NĂNG 2: ĐĂNG KÝ (REGISTER)
# ---------------------------------------------------------
func register_email_async(email: String, password: String) -> bool:
	# Lấy phần đầu của email làm username tạm (vd: test@gmail -> test)
	var username = email.split("@")[0]
	
	# create = true (Nếu chưa có thì tạo mới)
	var result = await client.authenticate_email_async(email, password, username, true)
	
	if result.is_exception():
		printerr("❌ Đăng ký thất bại: ", result)
		return false
		
	session = result
	print("✅ Đăng ký thành công! User ID: ", session.user_id)
	
	await _connect_socket_async()
	return true

# ---------------------------------------------------------
# CHỨC NĂNG 3: KẾT NỐI SOCKET (REALTIME)
# ---------------------------------------------------------
# Hàm này dùng để duy trì kết nối thời gian thực (Chat, PvP, thông báo)
func _connect_socket_async():
	if socket != null:
		return # Đã kết nối rồi thì thôi
		
	socket = Nakama.create_socket_from(client)
	var result = await socket.connect_async(session)
	
	if result.is_exception():
		printerr("⚠️ Không thể kết nối Socket: ", result)
	else:
		print("⚡ Đã kết nối Socket (Realtime sẵn sàng)")

# ---------------------------------------------------------
# (TÙY CHỌN) LẤY THÔNG TIN USER
# ---------------------------------------------------------
func get_user_id() -> String:
	if session:
		return session.user_id
	return ""

func is_logged_in() -> bool:
	return session != null and not session.is_expired()
