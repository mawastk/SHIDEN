extends Node

# セグメントの解析：Shiden

class_name ShidenParser

var xml = XMLParser.new()

# 保持
var segment = []

# セグメントをロード
func _parse_segment(segment_arg : String):
	
	var end = false
	segment = []
	
	xml.open_buffer(segment_arg.to_utf8())
	
	while end == false:
		
		if xml.read() != OK:
			return
			
		var type = xml.get_node_type()
		var name = xml.get_node_name()
		
		match type:
			
			xml.NODE_ELEMENT:
				
				var count = xml.get_attribute_count()
				
				var temp = {
					element = name
				}
				
				var data = {}
				
				for i in range(count):
					var arg_name = xml.get_attribute_name(i)
					var arg_value = xml.get_named_attribute_value_safe(arg_name)
					temp[arg_name] = arg_value
				
				if temp.element == "box": # ボックス
					
					data = {
						Name = "box",
						Template = "basic",
						Position = {x = 0.0, y = 0.0, z = 0.0},
						Size = {x = 1.0, y = 1.0, z = 1.0},
					}
					
					data.Position = {
						x = float(temp.pos.split(" ")[0]),
						y = float(temp.pos.split(" ")[1]),
						z = float(temp.pos.split(" ")[2])
					}
					
					if temp.has("size"):
						data.Size = {
							x = float(temp.size.split(" ")[0]),
							y = float(temp.size.split(" ")[1]),
							z = float(temp.size.split(" ")[2])
						}
					
					if temp.has("tile"):
						data.Tile = int(temp.tile)
					
					if temp.has("template"):
						data.Template = temp.template
					
					if temp.has("color"):
						
						var fixed = temp.color.split(" ")
						
						if fixed.size() == 1:
							
							data.Color = {r = float(fixed[0]), g = float(fixed[0]), b = float(fixed[0])}
							
						else:
							
							data.Color = {r = float(fixed[0]), g = float(fixed[1]), b = float(fixed[2])}
							
					if temp.has("tileSize"):
						
						var fixed = temp.tileSize.split(" ")
						
						if fixed.size() == 1:
							
							data.TileSize = {x = float(fixed[0]), y = float(fixed[0]), z = float(fixed[0])}
							
						else:
							
							data.TileSize = {x = float(fixed[0]), y = float(fixed[1]), z = float(fixed[2])}
					
					segment.append(data)
				
			xml.NODE_ELEMENT_END:
				end = true

# デバッグプリント
func _to_string():
	return JSON.print(segment, "\t")
