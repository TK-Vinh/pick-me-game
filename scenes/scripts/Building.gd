extends StaticBody2D

# --- KHAI BÁO TÍN HIỆU (SIGNALS) ---
# Bắn tín hiệu ra ngoài để Game Manager hoặc UI biết nhà nào vừa được bấm
signal building_clicked(building_node)

# --- CẤU HÌNH (EXPORT VARIABLES) ---
@export_group("Building Stats")
@export var building_name: String = "Barracks"
@export var current_level: int = 1
@export var max_health: int = 100
var current_health: int

@export_group("Visual References")
@export var sprite: Sprite2D # Kéo thả node Sprite2D vào đây trong Inspector
@export var selection_marker: Node2D # Kéo thả node vòng tròn sáng (nếu có) vào đây

# Trạng thái
var is_selected: bool = false

func _ready():
	current_health = max_health
	# Ẩn vòng tròn chọn lúc đầu (nếu có)
	if selection_marker:
		selection_marker.visible = false

# --- XỬ LÝ CLICK CHUỘT (QUAN TRỌNG) ---
# Hàm này tự động chạy khi chuột tương tác với CollisionShape của nhà
func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_on_interact()

func _on_interact():
	print("Đã click vào: ", building_name)
	
	# Chọn bản thân nó
	select_building()
	
	# Bắn tín hiệu ra ngoài (để UI lắng nghe và hiện menu nâng cấp)
	building_clicked.emit(self)

# --- CÁC HÀM LOGIC ---

func select_building():
	is_selected = true
	# Hiệu ứng thị giác: Làm sáng tòa nhà lên một chút
	if sprite:
		sprite.modulate = Color(1.2, 1.2, 1.2) # Sáng hơn 20%
	
	# Hiện vòng tròn dưới chân
	if selection_marker:
		selection_marker.visible = true

func deselect_building():
	is_selected = false
	# Trả về màu gốc
	if sprite:
		sprite.modulate = Color(1, 1, 1)
	
	# Ẩn vòng tròn
	if selection_marker:
		selection_marker.visible = false

func upgrade_building():
	current_level += 1
	max_health += 50
	current_health = max_health
	print(building_name, " đã lên cấp ", current_level)
	
	# Thay đổi hình ảnh nếu cần (ví dụ nhà cấp 2 trông xịn hơn)
	# update_sprite_based_on_level()
