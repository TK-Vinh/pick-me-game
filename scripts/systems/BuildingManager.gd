extends Node

# --- KẾT NỐI NODE ---
# Kéo node GridManager từ cây thư mục vào đây
@export var grid_manager: GridManager 
# Kéo node WorldObject từ cây thư mục vào đây
@export var world_object_container: Node2D 

# --- THƯ VIỆN NHÀ ---
var building_scenes = {
	"Tavern": preload("res://scenes/lobby/Tavern.tscn"),
	# "Barracks": preload("res://scenes/lobby/Barracks.tscn")
}

# Kích thước các loại nhà (Tính theo ô lưới)
var building_sizes = {
	"Tavern": Vector2i(2, 2), # Nhà 2x2
	"Barracks": Vector2i(3, 3)
}

# --- TRẠNG THÁI ---
var current_building: Node2D = null # Nhà đang cầm trên tay
var is_placing_mode: bool = false

func _process(delta):
	# Nếu đang trong chế độ đặt nhà
	if is_placing_mode and current_building != null:
		update_building_position()

func update_building_position():
	# 1. Lấy vị trí chuột
	var mouse_pos = world_object_container.get_global_mouse_position()
	
	# 2. Tính toán vị trí lưới
	var grid_pos = grid_manager.world_to_grid(mouse_pos)
	
	# 3. Snap nhà vào đúng tâm ô lưới
	current_building.position = grid_manager.grid_to_world(grid_pos)
	
	# 4. Kiểm tra xem đặt được không để đổi màu (Xanh/Đỏ)
	var type = current_building.get_meta("type")
	var size = building_sizes.get(type, Vector2i(1, 1))
	
	if grid_manager.is_area_empty(grid_pos, size):
		current_building.modulate = Color(0.5, 1, 0.5, 0.8) # Xanh lá (Hợp lệ)
	else:
		current_building.modulate = Color(1, 0.5, 0.5, 0.8) # Đỏ (Cấm)

func _unhandled_input(event):
	# Click chuột trái để đặt nhà xuống
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if is_placing_mode and current_building:
				try_place_building()

# --- HÀM GỌI TỪ UI ---
# Gọi hàm này khi bấm nút mua nhà trên UI
func start_placing_building(type_name: String):
	if type_name in building_scenes:
		# Tạo instance nhà
		var scene = building_scenes[type_name]
		current_building = scene.instantiate()
		
		# Gán meta data
		current_building.set_meta("type", type_name)
		
		# Thêm vào WorldObject để hiện lên màn hình
		world_object_container.add_child(current_building)
		
		# Bật chế độ di chuyển
		is_placing_mode = true

func try_place_building():
	var grid_pos = grid_manager.world_to_grid(current_building.position)
	var type = current_building.get_meta("type")
	var size = building_sizes.get(type, Vector2i(1, 1))
	
	# Kiểm tra GridManager xem đất có trống không
	if grid_manager.is_area_empty(grid_pos, size):
		# 1. Đánh dấu chiếm đất
		grid_manager.occupy_area(grid_pos, size, current_building)
		
		# 2. Reset màu sắc và kết thúc đặt
		current_building.modulate = Color(1, 1, 1, 1)
		is_placing_mode = false
		current_building = null
		print("Đã xây nhà thành công tại: ", grid_pos)
	else:
		print("Không thể xây ở đây! Đất đã có chủ.")
