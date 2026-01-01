extends Node
class_name GridManager

# Kích thước một ô lưới Isometric (32x16 là chuẩn bạn đang dùng)
const TILE_SIZE = Vector2(32, 16)

# Lưu trữ các ô đã bị chiếm dụng
# Key: Vector2i (Tọa độ lưới), Value: Node nhà đang chiếm giữ
var occupied_cells = {}

# --- CHUYỂN ĐỔI TỌA ĐỘ ---

# 1. Từ Pixel (Màn hình) -> Grid (Lưới)
func world_to_grid(world_pos: Vector2) -> Vector2i:
	# Công thức chuẩn cho Isometric Diamond
	var x = (world_pos.x / TILE_SIZE.x) + (world_pos.y / TILE_SIZE.y)
	var y = (world_pos.y / TILE_SIZE.y) - (world_pos.x / TILE_SIZE.x)
	return Vector2i(floor(x), floor(y))

# 2. Từ Grid (Lưới) -> Pixel (Màn hình)
# Trả về tâm của ô lưới đó để đặt nhà cho chuẩn
func grid_to_world(grid_pos: Vector2i) -> Vector2:
	var x = (grid_pos.x - grid_pos.y) * (TILE_SIZE.x * 0.5)
	var y = (grid_pos.x + grid_pos.y) * (TILE_SIZE.y * 0.5)
	return Vector2(x, y)

# --- KIỂM TRA LOGIC ---

# Kiểm tra xem vùng đất (size x size) có trống không?
func is_area_empty(origin_grid: Vector2i, size: Vector2i) -> bool:
	for x in range(size.x):
		for y in range(size.y):
			var check_pos = origin_grid + Vector2i(x, y)
			if occupied_cells.has(check_pos):
				return false # Bị vướng nhà khác rồi
	return true

# Đánh dấu vùng đất đã bị chiếm
func occupy_area(origin_grid: Vector2i, size: Vector2i, building_node):
	for x in range(size.x):
		for y in range(size.y):
			var pos = origin_grid + Vector2i(x, y)
			occupied_cells[pos] = building_node
