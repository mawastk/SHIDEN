extends Node

# メイン：Shiden

class_name Shiden

# セグメント
var segment = []

# 面
var surface = []

# クアッド
var quad = []

# 頂点
var vertex = []
var index = []
var count = 0

# テンプレート
var template = {}

# サイズ
var tile_size = Vector2(1, 1)

# ベイク
func _bake(xml : String, path : String, template_arg : Dictionary):
	
	# 初期化
	vertex = []
	index = []
	quad = []
	surface = []
	
	count = 0
	
	segment = []
	
	var parse = ShidenParser.new()
	
	parse._parse_segment(xml)
	
	segment = parse.segment
	
	template = template_arg
	
	# サイズ修正
	for i in range(segment.size()):
		
		segment[i].Size.x *= 2
		segment[i].Size.y *= 2
		segment[i].Size.z *= 2
	
	# 面を作成
	for i in range(segment.size()):
		
		var item = segment[i]
		
		_surface(item)
	
	# クアッドを作成
	for i in range(surface.size()):
		
		var item = surface[i]
		
		for s in range(item.size()):
		
			_quad(item[s])
	
	# 頂点を作成
	for i in range(quad.size()):
		
		var item = quad[i]
		
		for q in range(item.size()):
		
			_vertex(item[q])
	
	# メッシュファイル作成
	
	# バイナリファイル
	var mesh = StreamPeerBuffer.new()
	
	mesh.put_32(vertex.size())
	
	for i in range(vertex.size()):
		
		var item = vertex[i]
		
		mesh.put_float(item[0])
		mesh.put_float(item[1])
		mesh.put_float(item[2])
		
		mesh.put_float(item[3].x)
		mesh.put_float(item[3].y)
		
		var color = Color(item[4])
		
		mesh.put_u8(color.r * 127)
		mesh.put_u8(color.g * 127)
		mesh.put_u8(color.b * 127)
		mesh.put_u8(item[5] * 255)
	
	# インデックスを結合
	var connected_index = []
	
	for i in range(index.size()):
		
		var item = index[i]
		
		for a in range(item.size()):
			
			connected_index.append(item[a])
	
	mesh.put_32(connected_index.size() / 3)
	
	for i in range(connected_index.size()):
		
		mesh.put_32(connected_index[i])
	
	var raw = mesh.data_array
	var compressed = raw.compress(File.COMPRESSION_DEFLATE)
	
	return compressed

# 頂点の作成
func _vertex(item : Dictionary):
	
	var tile = item.tile
	var color = item.color
	var shadow = item.shadow
	
	var flip = item.flip
	
	var vertex4 = []
	
	# 正面と裏面
	if item.start.z == item.end.z:
		
		vertex4.append([
				[item.start.x, item.start.y, item.start.z, _get_tile(tile, "BottomLeft"), color, shadow],
				[item.end.x, item.end.y, item.start.z, _get_tile(tile, "TopRight"), color, shadow],
				[item.start.x, item.end.y, item.start.z, _get_tile(tile, "TopLeft"), color, shadow],
				[item.end.x, item.start.y, item.start.z, _get_tile(tile, "BottomRight"), color, shadow],
			]
		)
		
		if flip == false:
			index.append([count, count + 1, count + 2, count, count + 3, count + 1])
		else:
			index.append([count, count + 2, count + 1, count, count + 1, count + 3])
		
		count += 4
	
	# 右と左
	elif item.start.x == item.end.x:
		
		vertex4.append(
			[
				[item.start.x, item.start.y, item.start.z, _get_tile(tile, "BottomLeft"), color, shadow],
				[item.start.x, item.end.y, item.end.z, _get_tile(tile, "TopRight"), color, shadow],
				[item.start.x, item.end.y, item.start.z, _get_tile(tile, "TopLeft"), color, shadow],
				[item.start.x, item.start.y, item.end.z, _get_tile(tile, "BottomRight"), color, shadow],
			]
		)
		
		if flip == false:
			index.append([count, count + 1, count + 2, count, count + 3, count + 1])
		else:
			index.append([count, count + 2, count + 1, count, count + 1, count + 3])
		
		count += 4
		
	# 上と下
	elif item.start.y == item.end.y:
		
		vertex4.append(
			[
				[item.start.x, item.start.y, item.start.z, _get_tile(tile, "BottomLeft"), color, shadow],
				[item.end.x, item.start.y, item.end.z, _get_tile(tile, "TopRight"), color, shadow],
				[item.start.x, item.start.y, item.end.z, _get_tile(tile, "TopLeft"), color, shadow],
				[item.end.x, item.start.y, item.start.z, _get_tile(tile, "BottomRight"), color, shadow],
			]
		)
		
		if flip == false:
			index.append([count, count + 1, count + 2, count, count + 3, count + 1])
		else:
			index.append([count, count + 2, count + 1, count, count + 1, count + 3])
		
		count += 4
	
	for i in range(vertex4.size()):
		
		for k in range(vertex4[i].size()):
		
			vertex.append(vertex4[i][k])

# クアッドの作成
func _quad(item : Dictionary):
	
	var data = []
	
	var start = item.start
	var width = item.width
	var height = item.height
	var size = item.size
	
	var tile_id = item.tile
	
	var col = item.color
	var shad = item.shadow
	
	var flp = item.flip
	
	# 分割数
	var count_x = ceil(size.x)
	var count_y = ceil(size.y)
	
	# 分割
	for y in range(count_y):
		
		for x in range(count_x):
			
			# クアッドのサイズ
			var quad_size = Vector2(
				min(1.0, size.x - x),
				min(1.0, size.y - y)
			)
			
			# 開始地点
			var quad_start = (
				start
				+ width * x
				+ height * y
			)
			
			# 終了地点
			var quad_end = (
				quad_start
				+ width * quad_size.x
				+ height * quad_size.y
			)
			
			data.append({
				start = quad_start,
				end = quad_end,
				size = quad_size,
				tile = tile_id,
				color = col,
				shadow = shad,
				flip = flp
			})
			
	quad.append(data)

# 面の作成
func _surface(item : Dictionary):
	
	var data = []
	
	var pos = item.Position
	var size = item.Size
	
	var half = Vector3(size.x, size.y, size.z) / 2.0
	
	var tile3 = []
	var col3 = []
	
	# テクスチャ
	if template[item.Template].texture.size() == 1:
		
		tile3 = [
			template[item.Template].texture[0],
			template[item.Template].texture[0],
			template[item.Template].texture[0]
		]
	
	else:
	
		tile3 = [
			template[item.Template].texture[0],
			template[item.Template].texture[1],
			template[item.Template].texture[2]
		]
		
	# カラー
	if template[item.Template].modulate.size() == 3:
		
		var modulate = template[item.Template].modulate
		
		col3 = [
			Color(modulate[0], modulate[1], modulate[2]),
			Color(modulate[0], modulate[1], modulate[2]),
			Color(modulate[0], modulate[1], modulate[2])
		]
	
	else:
	
		var modulate = template[item.Template].modulate
		
		col3 = [
			Color(modulate[0], modulate[1], modulate[2]),
			Color(modulate[3], modulate[4], modulate[5]),
			Color(modulate[6], modulate[7], modulate[8])
		]
	
	# 手前
	data.append({
		start = Vector3(pos.x - half.x, pos.y - half.y, pos.z + half.z),
		width = Vector3(1, 0, 0),
		height = Vector3(0, 1, 0),
		size = Vector2(size.x, size.y),
		tile = tile3[2],
		color = col3[2],
		shadow = 1,
		flip = false
	})

	# 裏面
	data.append({
		start = Vector3(pos.x - half.x, pos.y - half.y, pos.z - half.z),
		width = Vector3(1, 0, 0),
		height = Vector3(0, 1, 0),
		size = Vector2(size.x, size.y),
		tile = tile3[2],
		color = col3[2],
		shadow = 1,
		flip = true
	})

	# 右
	data.append({
		start = Vector3(pos.x + half.x, pos.y - half.y, pos.z + half.z),
		width = Vector3(0, 0, -1),
		height = Vector3(0, 1, 0),
		size = Vector2(size.z, size.y),
		tile = tile3[0],
		color = col3[0],
		shadow = 1,
		flip = false
	})

	# 左
	data.append({
		start = Vector3(pos.x - half.x, pos.y - half.y, pos.z + half.z),
		width = Vector3(0, 0, -1),
		height = Vector3(0, 1, 0),
		size = Vector2(size.z, size.y),
		tile = tile3[0],
		color = col3[0],
		shadow = 1,
		flip = true
	})

	# 上
	data.append({
		start = Vector3(pos.x - half.x, pos.y + half.y, pos.z + half.z),
		width = Vector3(1, 0, 0),
		height = Vector3(0, 0, -1),
		size = Vector2(size.x, size.z),
		tile = tile3[1],
		color = col3[1],
		shadow = 1,
		flip = false
	})

	# 下
	data.append({
		start = Vector3(pos.x - half.x, pos.y - half.y, pos.z + half.z),
		width = Vector3(1, 0, 0),
		height = Vector3(0, 0, -1),
		size = Vector2(size.x, size.z),
		tile = tile3[1],
		color = col3[1],
		shadow = 1,
		flip = true
	})
	
	surface.append(data)

# タイルUVの取得
func _get_tile(tile : int, type : String):
	
	var cut = 0.03125
	
	var x = tile % 8
	var y = int(tile / 8.0)
	
	var start = Vector2(x + cut, y + cut)
	var end = Vector2(x + 1 - cut, y + 1 - cut)
	
	start *= 0.125
	end *= 0.125
	
	if type == "TopLeft":
		
		return Vector2(start.x, end.y)
		
	elif type == "TopRight":
		
		return Vector2(end.x, end.y)
		
	elif type == "BottomLeft":
		
		return Vector2(start.x, start.y)
		
	elif type == "BottomRight":
		
		return Vector2(end.x, start.y)
